import type { Request, Response } from "express";
import { and, desc, eq } from "drizzle-orm";

import { db } from "../../config/db";

import {
  paymentsTable,
  serviceOrdersTable,
  usersTable,
  vehiclesTable,
} from "../../config/schema";

import { paymentHistoryIdSchema } from "../../validations/payments/payment-history.validation";

class PaymentHistoryController {
  // ADMIN - GET ALL PAYMENTS
  getAllPayments = async (req: Request, res: Response) => {
    try {
      const payments = await db
        .select({
          id: paymentsTable.id,
          serviceOrderId: paymentsTable.serviceOrderId,
          method: paymentsTable.method,
          amount: paymentsTable.amount,
          status: paymentsTable.status,
          externalId: paymentsTable.externalId,
          paymentSessionId: paymentsTable.paymentSessionId,
          paymentUrl: paymentsTable.paymentUrl,
          paidAt: paymentsTable.paidAt,
          createdAt: paymentsTable.createdAt,

          customerId: serviceOrdersTable.userId,
          serviceStatus: serviceOrdersTable.status,

          invoiceNumber: serviceOrdersTable.invoiceNumber,
          invoiceIssuedAt: serviceOrdersTable.invoiceIssuedAt,

          customer: {
            id: usersTable.id,
            name: usersTable.name,
            email: usersTable.email,
            phone: usersTable.phone,
          },

          vehicle: {
            id: vehiclesTable.id,
            userId: vehiclesTable.userId,
            brand: vehiclesTable.brand,
            model: vehiclesTable.model,
            plateNumber: vehiclesTable.plateNumber,
            year: vehiclesTable.year,
            isActive: vehiclesTable.isActive,
            createdAt: vehiclesTable.createdAt,
          },
        })
        .from(paymentsTable)
        .innerJoin(
          serviceOrdersTable,
          eq(paymentsTable.serviceOrderId, serviceOrdersTable.id),
        )
        .innerJoin(usersTable, eq(serviceOrdersTable.userId, usersTable.id))
        .innerJoin(
          vehiclesTable,
          eq(serviceOrdersTable.vehicleId, vehiclesTable.id),
        )
        .orderBy(desc(paymentsTable.createdAt));

      return res.status(200).json({
        success: true,
        message: "Payments retrieved successfully",
        data: payments,
      });
    } catch (error) {
      console.error("Get all payments error:", error);

      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  // CUSTOMER - GET OWN PAYMENT HISTORY
  getMyPayments = async (req: Request, res: Response) => {
    try {
      if (!req.user) {
        return res.status(401).json({
          success: false,
          message: "Authentication required",
        });
      }

      const payments = await db
        .select({
          id: paymentsTable.id,
          serviceOrderId: paymentsTable.serviceOrderId,
          method: paymentsTable.method,
          amount: paymentsTable.amount,
          status: paymentsTable.status,
          paymentUrl: paymentsTable.paymentUrl,
          paidAt: paymentsTable.paidAt,
          createdAt: paymentsTable.createdAt,
        })
        .from(paymentsTable)
        .innerJoin(
          serviceOrdersTable,
          eq(paymentsTable.serviceOrderId, serviceOrdersTable.id),
        )
        .where(eq(serviceOrdersTable.userId, req.user.id))
        .orderBy(desc(paymentsTable.createdAt));

      return res.status(200).json({
        success: true,
        message: "Payment history retrieved successfully",
        data: payments,
      });
    } catch (error) {
      console.error("Get my payments error:", error);

      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  // CUSTOMER - GET OWN PAYMENT DETAIL
  getMyPaymentById = async (req: Request, res: Response) => {
    try {
      if (!req.user) {
        return res.status(401).json({
          success: false,
          message: "Authentication required",
        });
      }

      const validation = paymentHistoryIdSchema.safeParse(req.params);

      if (!validation.success) {
        return res.status(400).json({
          success: false,
          message: "Invalid payment ID",
        });
      }

      const paymentId = validation.data.id;
      const userId = req.user.id;

      // Retrieve payment and validate ownership
      // in a single database query.
      const [payment] = await db
        .select({
          id: paymentsTable.id,
          serviceOrderId: paymentsTable.serviceOrderId,
          method: paymentsTable.method,
          amount: paymentsTable.amount,
          status: paymentsTable.status,
          paymentSessionId: paymentsTable.paymentSessionId,
          paymentUrl: paymentsTable.paymentUrl,
          paidAt: paymentsTable.paidAt,
          createdAt: paymentsTable.createdAt,
        })
        .from(paymentsTable)
        .innerJoin(
          serviceOrdersTable,
          eq(paymentsTable.serviceOrderId, serviceOrdersTable.id),
        )
        .where(
          and(
            eq(paymentsTable.id, paymentId),
            eq(serviceOrdersTable.userId, userId),
          ),
        )
        .limit(1);

      if (!payment) {
        return res.status(404).json({
          success: false,
          message: "Payment not found",
        });
      }

      return res.status(200).json({
        success: true,
        message: "Payment retrieved successfully",
        data: payment,
      });
    } catch (error) {
      console.error("Get payment detail error:", error);

      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };
}

export default new PaymentHistoryController();
