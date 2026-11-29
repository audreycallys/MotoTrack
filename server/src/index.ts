import express from "express";
import dotenv from "dotenv";
import cors from "cors";

import authRoutes from "./routes/auth/auth.route";
import vehicleRoutes from "./routes/vehicles/vehicle.route";
import serviceRoutes from "./routes/services/service.route";
import serviceOrderRoutes from "./routes/service-orders/service-order.route";
import adminServiceOrderRoutes from "./routes/service-orders/admin-service-order.route";

import { swaggerSpec } from "./config/swagger";

import xenditPaymentRoutes from "./routes/payments/xendit-payment.route";
import xenditWebhookRoutes from "./routes/payments/xendit-webhook.route";
import invoiceRoutes from "./routes/payments/invoice.route";
import paymentRoutes from "./routes/payments/payment.route";
import paymentHistoryRoutes from "./routes/payments/payment-history.route";

import profileRoutes from "./routes/profile/profile.route";
import reminderRoutes from "./routes/reminders/reminder.route";

dotenv.config();

const app = express();
const PORT = process.env.PORT || 5000;

// ========================================
// MIDDLEWARE
// ========================================

app.use(
  cors({
    origin: /^http:\/\/localhost(:\d+)?$/,
    methods: ["GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"],
    allowedHeaders: ["Content-Type", "Authorization"],
    exposedHeaders: ["Content-Disposition"],
  }),
);

app.use(express.json());

// ========================================
// HOME
// ========================================

app.get("/", (_req, res) => {
  res.send("Hello! This is MotoTrack Developer!");
});

// ========================================
// API ROUTES
// ========================================

// Authentication
app.use("/api/auth", authRoutes);

// Vehicles
app.use("/api/vehicles", vehicleRoutes);

// Services
app.use("/api/services", serviceRoutes);

// Service Orders
app.use("/api/service-orders", serviceOrderRoutes);
app.use("/api/admin/service-orders", adminServiceOrderRoutes);

// Payments - Cash
app.use("/api/admin/payments", paymentRoutes);

// Payments - Xendit
app.use("/api/payments", xenditPaymentRoutes);

// Xendit Webhook
app.use("/api/webhooks", xenditWebhookRoutes);

// Payment History
app.use("/api", paymentHistoryRoutes);

// Invoice and Handover
app.use("/api", invoiceRoutes);

// Profile
app.use("/api/profile", profileRoutes);

// Maintenance Reminders
app.use("/api/reminders", reminderRoutes);

// ========================================
// XENDIT PAYMENT RETURN PAGES
// ========================================

// Payment success return page
app.get("/payment/success", (_req, res) => {
  res.status(200).type("html").send(`
    <!DOCTYPE html>
    <html lang="id">
      <head>
        <meta charset="UTF-8" />
        <meta
          name="viewport"
          content="width=device-width, initial-scale=1"
        />
        <title>MotoTrack - Checkout Selesai</title>
      </head>

      <body style="
        font-family: Arial, sans-serif;
        text-align: center;
        padding: 60px 20px;
        background: #f8fafc;
        color: #0f172a;
      ">
        <h2>Checkout MotoTrack Selesai</h2>

        <p>
          Silakan kembali ke MotoTrack untuk
          memeriksa status pembayaran.
        </p>

        <p>
          Status pembayaran akan dikonfirmasi
          melalui Xendit.
        </p>
      </body>
    </html>
  `);
});

// Payment cancel return page
app.get("/payment/cancel", (_req, res) => {
  res.status(200).type("html").send(`
    <!DOCTYPE html>
    <html lang="id">
      <head>
        <meta charset="UTF-8" />
        <meta
          name="viewport"
          content="width=device-width, initial-scale=1"
        />
        <title>MotoTrack - Checkout Dibatalkan</title>
      </head>

      <body style="
        font-family: Arial, sans-serif;
        text-align: center;
        padding: 60px 20px;
        background: #f8fafc;
        color: #0f172a;
      ">
        <h2>Checkout Dibatalkan</h2>

        <p>
          Pembayaran belum dikonfirmasi.
        </p>

        <p>
          Silakan kembali ke MotoTrack
          untuk memeriksa status transaksi.
        </p>
      </body>
    </html>
  `);
});

// ========================================
// SWAGGER DOCUMENTATION
// ========================================

// OpenAPI Specification
app.get("/api-docs.json", (_req, res) => {
  res.json(swaggerSpec);
});

// Swagger UI using CDN assets
app.get(["/api-docs", "/api-docs/"], (_req, res) => {
  res.status(200).type("html").send(`
    <!DOCTYPE html>
    <html lang="en">
      <head>
        <meta charset="UTF-8" />

        <meta
          name="viewport"
          content="width=device-width, initial-scale=1"
        />

        <title>MotoTrack API Documentation</title>

        <link
          rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/swagger-ui-dist@5/swagger-ui.css"
        />

        <style>
          body {
            margin: 0;
            background: #fafafa;
          }

          .topbar {
            display: none;
          }
        </style>
      </head>

      <body>
        <div id="swagger-ui"></div>

        <script src="https://cdn.jsdelivr.net/npm/swagger-ui-dist@5/swagger-ui-bundle.js"></script>

        <script>
          window.onload = function () {
            window.ui = SwaggerUIBundle({
              url: "/api-docs.json",
              dom_id: "#swagger-ui",
              deepLinking: true,
              presets: [
                SwaggerUIBundle.presets.apis
              ],
              layout: "BaseLayout"
            });
          };
        </script>
      </body>
    </html>
  `);
});

// ========================================
// SERVER
// ========================================

// Run HTTP server locally only.
// Vercel uses the exported Express app.

if (!process.env.VERCEL) {
  app.listen(PORT, () => {
    console.log(`Server running on http://localhost:${PORT}`);

    console.log(`Swagger: http://localhost:${PORT}/api-docs`);
  });
}

export default app;
