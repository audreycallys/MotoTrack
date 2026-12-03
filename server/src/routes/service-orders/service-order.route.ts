import { Router } from "express";
import serviceOrderController from "../../controllers/service-orders/service-order.controller";
import { authMiddleware } from "../../middleware/auth.middleware";
import { isCustomer } from "../../middleware/role.middleware";

const router = Router();

/**
 * @openapi
 * /api/service-orders:
 *   post:
 *     tags:
 *       - Service Orders
 *     summary: Submit a new service order
 *     description: Customer submits a service request for their active vehicle.
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required:
 *               - vehicleId
 *               - complaint
 *               - mileage
 *             properties:
 *               vehicleId:
 *                 type: integer
 *                 example: 1
 *               complaint:
 *                 type: string
 *                 example: Oli mesin perlu diganti dan rem depan berbunyi
 *               mileage:
 *                 type: integer
 *                 example: 12500
 *     responses:
 *       201:
 *         description: Service order submitted successfully
 *       400:
 *         description: Validation failed
 *       401:
 *         description: Unauthorized
 *       403:
 *         description: Customer access required
 *       404:
 *         description: Vehicle not found or not owned by customer
 *       500:
 *         description: Internal server error
 */
router.post(
  "/",
  authMiddleware,
  isCustomer,
  serviceOrderController.createServiceOrder,
);

/**
 * @openapi
 * /api/service-orders:
 *   get:
 *     tags:
 *       - Service Orders
 *     summary: Get my service orders
 *     description: Returns service orders belonging to the logged-in customer.
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200:
 *         description: Service orders retrieved successfully
 *       401:
 *         description: Unauthorized
 *       403:
 *         description: Customer access required
 *       500:
 *         description: Internal server error
 */
router.get(
  "/",
  authMiddleware,
  isCustomer,
  serviceOrderController.getServiceOrders,
);

/**
 * @openapi
 * /api/service-orders/{id}:
 *   get:
 *     tags:
 *       - Service Orders
 *     summary: Get my service order by ID
 *     description: Returns a service order and its service items belonging to the logged-in customer.
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: integer
 *         description: Service order ID
 *     responses:
 *       200:
 *         description: Service order retrieved successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 success:
 *                   type: boolean
 *                   example: true
 *                 message:
 *                   type: string
 *                   example: Service order retrieved successfully
 *                 data:
 *                   type: object
 *                   additionalProperties: true
 *                   properties:
 *                     id:
 *                       type: integer
 *                       example: 2
 *                     vehicleId:
 *                       type: integer
 *                       example: 1
 *                     complaint:
 *                       type: string
 *                       example: Oli mesin perlu diganti
 *                     mileage:
 *                       type: integer
 *                       example: 12500
 *                     status:
 *                       type: string
 *                       example: awaiting_approval
 *                     estimateStatus:
 *                       type: string
 *                       example: pending
 *                     estimatedTotal:
 *                       type: string
 *                       nullable: true
 *                       example: "90000.00"
 *                     finalTotal:
 *                       type: string
 *                       nullable: true
 *                     items:
 *                       type: array
 *                       items:
 *                         type: object
 *                         properties:
 *                           id:
 *                             type: integer
 *                           serviceOrderId:
 *                             type: integer
 *                           serviceId:
 *                             type: integer
 *                             nullable: true
 *                           itemType:
 *                             type: string
 *                           name:
 *                             type: string
 *                           quantity:
 *                             type: integer
 *                           unitPrice:
 *                             type: string
 *                           subtotal:
 *                             type: string
 *       400:
 *         description: Invalid service order ID
 *       401:
 *         description: Unauthorized
 *       403:
 *         description: Customer access required
 *       404:
 *         description: Service order not found
 *       500:
 *         description: Internal server error
 */
router.get(
  "/:id",
  authMiddleware,
  isCustomer,
  serviceOrderController.getServiceOrderById,
);

/**
 * @openapi
 * /api/service-orders/{id}/estimate-decision:
 *   patch:
 *     tags:
 *       - Service Orders
 *     summary: Approve or reject service estimate
 *     description: Customer decides on a pending estimate for their own service order.
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: integer
 *         description: Service order ID
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required:
 *               - decision
 *             properties:
 *               decision:
 *                 type: string
 *                 enum:
 *                   - approved
 *                   - rejected
 *                 example: approved
 *     responses:
 *       200:
 *         description: Estimate decision saved successfully
 *       400:
 *         description: Validation failed or estimate not awaiting approval
 *       401:
 *         description: Authentication required
 *       403:
 *         description: Customer access required
 *       404:
 *         description: Service order not found
 *       409:
 *         description: Service order status has changed
 *       500:
 *         description: Internal server error
 */
router.patch(
  "/:id/estimate-decision",
  authMiddleware,
  isCustomer,
  serviceOrderController.decideEstimate,
);

/**
 * @openapi
 * /api/service-orders/{id}/updates:
 *   get:
 *     tags:
 *       - Service Orders
 *     summary: Get my service progress history
 *     description: Returns progress updates for a service order owned by the authenticated customer.
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: integer
 *         description: Service order ID
 *     responses:
 *       200:
 *         description: Service updates retrieved successfully
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 success:
 *                   type: boolean
 *                   example: true
 *                 message:
 *                   type: string
 *                   example: Service updates retrieved successfully
 *                 data:
 *                   type: array
 *                   items:
 *                     type: object
 *                     properties:
 *                       id:
 *                         type: integer
 *                       serviceOrderId:
 *                         type: integer
 *                       status:
 *                         type: string
 *                         example: in_progress
 *                       notes:
 *                         type: string
 *                         nullable: true
 *                       imageUrl:
 *                         type: string
 *                         nullable: true
 *                       createdAt:
 *                         type: string
 *                         format: date-time
 *       400:
 *         description: Invalid service order ID
 *       401:
 *         description: Authentication required
 *       403:
 *         description: Customer access required
 *       404:
 *         description: Service order not found
 *       500:
 *         description: Internal server error
 */
router.get(
  "/:id/updates",
  authMiddleware,
  isCustomer,
  serviceOrderController.getServiceUpdates,
);

export default router;
