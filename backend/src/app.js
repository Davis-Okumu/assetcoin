// src/app.js
import express from "express";
import helmet from "helmet";
import morgan from "morgan";
import cors from "cors";
import fs from "fs";
import path from "path";
import cookieParser from "cookie-parser";
import fileUpload from "express-fileupload";
import rateLimit from "express-rate-limit";
import { fileURLToPath } from "url";

import config from "./config/env.js";

// Middleware
import authMiddleware from "./middlewares/auth.middleware.js";
import { errorHandler } from "./middlewares/error.middleware.js";

// Routes
import authRoutes from "./routes/auth.routes.js";
import userRoutes from "./routes/user.routes.js";
import assetRoutes from "./routes/asset.routes.js";
import tokenRoutes from "./routes/token.routes.js";
import transactionRoutes from "./routes/transaction.routes.js";
import blockchainRoutes from "./routes/block.routes.js"; // ledger-like blockchain system
import notificationRoutes from "./routes/notification.routes.js";

// -------------------------
// Setup file paths
// -------------------------
const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

// -------------------------
// Initialize App
// -------------------------
const app = express();

// -------------------------
// Security Hardening
// -------------------------
app.use(helmet());
app.use(
  cors({
    origin: config.CLIENT_URL, // e.g. "http://localhost:3000"
    credentials: true,
  })
);

// -------------------------
// Core Parser Middleware
// -------------------------
app.use(express.json({ limit: "20mb" }));
app.use(express.urlencoded({ extended: true, limit: "20mb" }));
app.use(cookieParser());
app.use(fileUpload({ useTempFiles: true }));
app.use(morgan("dev"));

// -------------------------
// Rate Limiting
// -------------------------
app.use(
  rateLimit({
    windowMs: 15 * 60 * 1000,
    max: 500,
    standardHeaders: true,
  })
);

// -------------------------
// Uploads Directory Setup
// -------------------------
if (!fs.existsSync(config.UPLOAD_DIR)) {
  fs.mkdirSync(config.UPLOAD_DIR, { recursive: true });
}
app.use("/uploads", express.static(path.resolve(__dirname, config.UPLOAD_DIR)));

// -------------------------
// Public Routes (No auth required)
// -------------------------
app.use("/api/auth", authRoutes);

// -------------------------
// Protected Routes (Require Login)
// -------------------------
app.use("/api/users", authMiddleware.authenticateUser, userRoutes);
app.use("/api/assets", authMiddleware.authenticateUser, assetRoutes);
app.use("/api/tokens", authMiddleware.authenticateUser, tokenRoutes);
app.use("/api/transactions", authMiddleware.authenticateUser, transactionRoutes);
app.use("/api/blockchain", authMiddleware.authenticateUser, blockchainRoutes);
app.use("/api/notifications", authMiddleware.authenticateUser, notificationRoutes);

// -------------------------
// Health Check
// -------------------------
app.get("/health", (req, res) => {
  res.json({ status: "ok", timestamp: Date.now() });
});

// -------------------------
// 404 Catch-All
// -------------------------
app.use((req, res) => {
  res.status(404).json({ error: "Route not found" });
});

// -------------------------
// Central Error Handler
// -------------------------
app.use(errorHandler);

export default app;