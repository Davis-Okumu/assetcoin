// src/middlewares/role.middleware.js

/**
 * Role-based access control middleware
 * Ensures that only specified user roles can access certain routes.
 *
 * Usage example:
 * router.get("/admin/dashboard", AuthMiddleware.authenticateUser, RoleMiddleware.restrictTo("admin"), adminController.dashboard)
 */
const RoleMiddleware = {
  /**
   * restrictTo(...)
   * @param  {...string} allowedRoles - list of roles permitted to access the route
   */
  restrictTo: (...allowedRoles) => {
    return (req, res, next) => {
      try {
        // User role must be set in req.user (comes from auth.middleware.js)
        if (!req.user || !req.user.role) {
          return res.status(401).json({
            success: false,
            message: "Not authenticated. Login required.",
          });
        }

        // Check if user's role is allowed
        if (!allowedRoles.includes(req.user.role)) {
          return res.status(403).json({
            success: false,
            message: "You do not have permission to perform this action.",
          });
        }

        next();
      } catch (error) {
        console.error("Role check failed:", error);
        return res.status(500).json({
          success: false,
          message: "Authorization check failed. Please try again later.",
        });
      }
    };
  },
};

export default RoleMiddleware;
