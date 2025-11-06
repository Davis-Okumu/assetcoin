// src/middlewares/error.middleware.js

/**
 * Global Error Handling Middleware
 * 
 * Ensures the backend always responds with:
 * {
 *   success: false,
 *   message: "...",
 *   details?: {...}
 * }
 * 
 * This helps the mobile app display clean UI messages based on response.
 */

export function errorHandler(err, req, res, next) {
  console.error(" ❌ Error:", err);

  // If error has a specific status (custom errors), use it
  const statusCode = err.statusCode || 500;

  // Default structured response format
  let response = {
    success: false,
    message: err.message || "An unexpected server error occurred.",
  };

  // Additional validation error details (useful for Signup / Asset Upload Pages)
  if (err.errors && Array.isArray(err.errors)) {
    response.details = err.errors.map(e => ({
      field: e.path,
      issue: e.msg || e.message,
    }));
  }

  // Sequelize / Database validation errors
  if (err.name === "SequelizeValidationError") {
    response.message = "Invalid input data.";
    response.details = err.errors.map(e => ({
      field: e.path,
      issue: e.message
    }));
  }

  // Authentication errors (Login Page / Session Check)
  if (err.name === "AuthError") {
    return res.status(401).json({
      success: false,
      message: err.message || "Authentication required.",
    });
  }

  // Authorization errors (Trying to access restricted areas)
  if (err.name === "PermissionDenied") {
    return res.status(403).json({
      success: false,
      message: err.message || "You do not have permission for this action.",
    });
  }

  // Resource not found errors (Profile, Wallet, Asset not found scenarios)
  if (err.name === "NotFoundError") {
    return res.status(404).json({
      success: false,
      message: err.message || "Resource not found.",
    });
  }

  // Business Logic Conflicts (Trading before approval / Duplicate asset submission)
  if (err.name === "BusinessRuleViolation") {
    return res.status(409).json({
      success: false,
      message: err.message,
    });
  }

  // Default fallback
  return res.status(statusCode).json(response);
}
