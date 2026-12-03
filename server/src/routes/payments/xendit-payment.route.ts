import { Router } from "express";

import xenditPaymentController from "../../controllers/payments/xendit-payment.controller";

import { authMiddleware } from "../../middleware/auth.middleware";
import { isCustomer } from "../../middleware/role.middleware";

const router = Router();

/**
 * @openapi
 * /api/payments/xendit:
 *   post:
 *     tags:
 *       - Xendit Payments
 *     summary: Create or retrieve Xendit payment checkout
 *     description: Creates a checkout for a completed service order or returns an existing pending checkout when available.
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required:
 *               - serviceOrderId
 *             properties:
 *               serviceOrderId:
 *                 type: integer
 *                 example: 5
 *     responses:
 *       200:
 *         description: Existing pending checkout retrieved successfully
 *       201:
 *         description: Checkout created successfully
 *       400:
 *         description: Invalid payment data or service order status
 *       401:
 *         description: Unauthorized
 *       403:
 *         description: Customer access required
 *       404:
 *         description: Service order not found
 *       409:
 *         description: Service order already paid or another payment is pending
 *       500:
 *         description: Internal server error
 *       502:
 *         description: Xendit checkout creation failed or could not be confirmed
 */
router.post(
  "/xendit",
  authMiddleware,
  isCustomer,
  xenditPaymentController.createPayment,
);

export default router;
