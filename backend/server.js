// server.js
import "dotenv/config";
import cluster from "node:cluster";
import os from "node:os";
import  app  from "./src/app.js";
import logger from "./src/config/logger.js";
import sequelize from "./src/config/db.js";

const PORT = process.env.PORT || 4000;
const numCPUs = os.cpus().length;

if (cluster.isPrimary) {
  // Primary process
  logger.info(`Primary process ${process.pid} is running`);
  console.log(`Primary process ${process.pid} is running`);

  // Fork workers for each CPU core
  for (let i = 0; i < numCPUs; i++) {
    cluster.fork();
  }

  // Restart workers on exit
  cluster.on("exit", (worker, code, signal) => {
    logger.warn(`Worker ${worker.process.pid} died (code: ${code}, signal: ${signal}). Forking a new one...`);
    cluster.fork();
  });
} else {
  // Worker processes
  const startServer = async () => {
    try {
      // -------------------------
      // 1. Connect to the database
      // -------------------------
      await sequelize.authenticate();
      logger.info("✅ Database connection established.");
      console.log("✅ Database connection established.");

      // -------------------------
      // 2. Sync Models (optional - disable in production)
      // -------------------------
      await sequelize.sync({ alter: true });
      logger.info("🔄 Database synced.");
      console.log("🔄 Database synced.");

      // -------------------------
      // 3. Start Express server
      // -------------------------
      const server = app.listen(PORT, () => {
        logger.info(`🚀 Worker ${process.pid} running on http://localhost:${PORT}`);
        console.log(`🚀 Worker ${process.pid} running on http://localhost:${PORT}`);
      });

      // -------------------------
      // 4. Graceful shutdown
      // -------------------------
      const shutdown = async (signal) => {
        logger.info(`${signal} received. Shutting down gracefully...`);
        console.log(`${signal} received. Shutting down gracefully...`);

        server.close(async () => {
          logger.info("HTTP server closed.");
          try {
            await sequelize.close();
            logger.info("Database connection closed.");
            process.exit(0);
          } catch (err) {
            logger.error("Error during shutdown:", err);
            process.exit(1);
          }
        });
      };

      process.on("SIGINT", () => shutdown("SIGINT"));
      process.on("SIGTERM", () => shutdown("SIGTERM"));

    } catch (err) {
      // -------------------------
      // 5. Handle startup errors
      // -------------------------
      logger.error("❌ Failed to start server:", err);
      console.error("❌ Failed to start server:", err);
      process.exit(1);
    }
  };

  // -------------------------
  // Global error handling
  // -------------------------
  process.on("unhandledRejection", (reason, promise) => {
    logger.error("Unhandled Rejection at:", promise, "reason:", reason);
    console.error("Unhandled Rejection:", reason);
  });

  process.on("uncaughtException", (err) => {
    logger.error("Uncaught Exception:", err);
    console.error("Uncaught Exception:", err);
    process.exit(1);
  });

  // -------------------------
  // Start the server
  // -------------------------
  startServer();
}
