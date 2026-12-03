import { Request, Response } from "express";
import { and, eq, isNull } from "drizzle-orm";
import { randomUUID } from "node:crypto";

import { db } from "../../config/db";
import { paymentsTable, serviceOrdersTable } from "../../config/schema";

import { xenditConfig } from "../../config/xendit";

import { createXenditPaymentSchema } from "../../validations/payments/xendit.validation";

type XenditSession = {
  payment_session_id: string;
  reference_id: string;
  status: string;
  payment_link_url: string;
};

class XenditPaymentController {
  // CUSTOMER - CREATE XENDIT PAYMENT
  createPayment = async (req: Request, res: Response) => {
    if (!req.user) {
      return res.status(401).json({
        success: false,
        message: "Authentication required",
      });
    }

    const validation = createXenditPaymentSchema.safeParse(req.body);

    if (!validation.success) {
      return res.status(400).json({
        success: false,
        message: "Invalid payment data",
      });
    }

    if (
      !xenditConfig.secretKey ||
      !xenditConfig.successUrl ||
      !xenditConfig.cancelUrl
    ) {
      return res.status(500).json({
        success: false,
        message: "Xendit configuration is incomplete",
      });
    }

    const { serviceOrderId } = validation.data;

    try {
      // ========================================
      // VALIDATE ORDER AND CREATE PAYMENT
      // ========================================

      const result = await db.transaction(async (tx) => {
        const [order] = await tx
          .select()
          .from(serviceOrdersTable)
          .where(eq(serviceOrdersTable.id, serviceOrderId))
          .for("update");

        if (!order || order.userId !== req.user!.id) {
          return {
            code: 404,
            message: "Service order not found",
          };
        }

        if (order.status !== "completed") {
          return {
            code: 400,
            message: "Service order must be completed",
          };
        }

        const amount = Number(order.finalTotal);

        if (
          order.finalTotal === null ||
          !Number.isSafeInteger(amount) ||
          amount <= 0
        ) {
          return {
            code: 400,
            message: "Invalid final total",
          };
        }

        const existingPayments = await tx
          .select()
          .from(paymentsTable)
          .where(eq(paymentsTable.serviceOrderId, serviceOrderId));

        // Prevent duplicate completed payments
        const paidPayment = existingPayments.find(
          (payment) => payment.status === "paid",
        );

        if (paidPayment) {
          return {
            code: 409,
            message: "Service order already paid",
          };
        }

        // Check existing pending payment
        const pendingPayment = existingPayments.find(
          (payment) => payment.status === "pending",
        );

        if (pendingPayment) {
          // Reuse existing Xendit checkout
          if (
            pendingPayment.method === "xendit" &&
            pendingPayment.paymentSessionId &&
            pendingPayment.paymentUrl
          ) {
            return {
              code: 200,
              message: "Existing Xendit checkout retrieved",
              existingPayment: pendingPayment,
            };
          }

          // Do not create another payment when the
          // previous checkout outcome is uncertain.
          return {
            code: 409,
            message:
              "A payment is already pending. " +
              "Please check the payment status or contact the workshop.",
          };
        }

        // Create a unique reference for new checkout
        const referenceId = `mt-${serviceOrderId}-${randomUUID()}`;

        const [payment] = await tx
          .insert(paymentsTable)
          .values({
            serviceOrderId,
            method: "xendit",
            amount: order.finalTotal,
            status: "pending",
            externalId: referenceId,
          })
          .returning();

        return {
          code: 201,
          payment,
          amount,
          referenceId,
        };
      });

      // ========================================
      // RETURN EXISTING CHECKOUT
      // ========================================

      if ("existingPayment" in result && result.existingPayment) {
        return res.status(200).json({
          success: true,
          message: result.message,
          data: result.existingPayment,
        });
      }

      if (!("payment" in result) || !result.payment) {
        return res.status(result.code).json({
          success: false,
          message: result.message,
        });
      }

      const { payment, amount, referenceId } = result;

      const basicAuth = Buffer.from(`${xenditConfig.secretKey}:`).toString(
        "base64",
      );

      // ========================================
      // REQUEST XENDIT CHECKOUT
      // ========================================

      let response: globalThis.Response;

      try {
        response = await fetch(`${xenditConfig.baseUrl}/sessions`, {
          method: "POST",

          headers: {
            Authorization: `Basic ${basicAuth}`,
            "Content-Type": "application/json",
          },

          body: JSON.stringify({
            reference_id: referenceId,
            session_type: "PAY",
            mode: "PAYMENT_LINK",
            amount,
            currency: "IDR",
            country: "ID",
            capture_method: "AUTOMATIC",

            description: `MotoTrack Service Order #${serviceOrderId}`,

            success_return_url: xenditConfig.successUrl,

            cancel_return_url: xenditConfig.cancelUrl,
          }),

          signal: AbortSignal.timeout(15000),
        });
      } catch (error) {
        console.error("Xendit connection failed:", error);

        // A timeout does not prove that Xendit failed
        // to create the session. Keep payment pending.
        return res.status(502).json({
          success: false,
          message:
            "Unable to confirm Xendit checkout creation. " +
            "Please check the payment status before retrying.",
          paymentId: payment.id,
        });
      }

      // ========================================
      // HANDLE XENDIT API ERROR
      // ========================================

      if (!response.ok) {
        const errorBody = await response.text();

        let errorCode: string | undefined;

        try {
          const parsed = JSON.parse(errorBody);

          if (typeof parsed.error_code === "string") {
            errorCode = parsed.error_code;
          }
        } catch {
          errorCode = undefined;
        }

        console.error("Xendit API error:", response.status, errorCode);

        // Only mark payment failed when Xendit
        // explicitly rejects the checkout request.
        const validationErrors = [
          "API_VALIDATION_ERROR",
          "INVALID_AMOUNT",
          "INVALID_PAYMENT_CHANNEL",
          "INVALID_PRIMARY_PAYMENT_CHANNEL",
          "INVALID_CURRENCY",
          "INVALID_COUNTRY",
          "INVALID_CUSTOMER_ID",
          "INVALID_URL",
          "MISSING_CUSTOMER",
          "DISALLOWED_CAPTURE_METHOD",
          "INVALID_EXPIRY_DATE",
          "SESSION_TYPE_NOT_SUPPORTED",
          "MODE_NOT_SUPPORTED",
        ];

        const isDefinitiveFailure =
          (response.status === 400 &&
            errorCode !== undefined &&
            validationErrors.includes(errorCode)) ||
          (response.status === 401 && errorCode === "INVALID_API_KEY");

        if (isDefinitiveFailure) {
          const [failedPayment] = await db
            .update(paymentsTable)
            .set({
              status: "failed",
            })
            .where(
              and(
                eq(paymentsTable.id, payment.id),
                eq(paymentsTable.status, "pending"),
                isNull(paymentsTable.paymentSessionId),
              ),
            )
            .returning();

          if (failedPayment) {
            return res.status(502).json({
              success: false,
              message:
                "Failed to create Xendit checkout. " +
                "Please try again later.",
              paymentId: payment.id,
            });
          }
        }

        // Unknown errors, duplicate responses, and
        // server failures require reconciliation.
        return res.status(502).json({
          success: false,
          message:
            "Unable to confirm Xendit checkout creation. " +
            "Please check the payment status.",
          paymentId: payment.id,
        });
      }

      // ========================================
      // VALIDATE XENDIT RESPONSE
      // ========================================

      const session = (await response.json()) as XenditSession;

      if (
        !session.payment_session_id ||
        !session.payment_link_url ||
        session.reference_id !== referenceId
      ) {
        return res.status(502).json({
          success: false,
          message: "Invalid Xendit session response",
          paymentId: payment.id,
        });
      }

      // ========================================
      // SAVE PAYMENT SESSION
      // ========================================

      const [updatedPayment] = await db
        .update(paymentsTable)
        .set({
          paymentSessionId: session.payment_session_id,
          paymentUrl: session.payment_link_url,
        })
        .where(
          and(
            eq(paymentsTable.id, payment.id),
            eq(paymentsTable.status, "pending"),
          ),
        )
        .returning();

      if (!updatedPayment) {
        return res.status(409).json({
          success: false,
          message: "Payment status has changed",
        });
      }

      return res.status(201).json({
        success: true,
        message: "Xendit checkout created successfully",
        data: updatedPayment,
      });
    } catch (error) {
      console.error("Create Xendit payment error:", error);

      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };
}

export default new XenditPaymentController();
