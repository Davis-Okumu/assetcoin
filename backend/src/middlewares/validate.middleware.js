// src/middlewares/validate.middleware.js

/**
 * Generic request validation middleware
 * Supports Yup, Joi, Zod, or any schema that exposes `validate` or `parse` method.
 *
 * Usage example:
 * router.post("/signup", validate(signUpSchema), authController.register);
 */

const validate = (schema) => {
  return async (req, res, next) => {
    try {
      // Support multiple schema types:
      if (schema.validate) {
        // Yup or Joi (async validation)
        await schema.validate(req.body, { abortEarly: false });
      } else if (schema.parse) {
        // Zod (throws automatically on failure)
        schema.parse(req.body);
      } else {
        throw new Error("Invalid validation schema passed to validate middleware");
      }

      return next();
    } catch (error) {
      // Aggregate validation errors
      const errors = [];

      if (error.inner) {
        // Yup error format (multiple errors)
        error.inner.forEach((e) => {
          errors.push({ field: e.path, message: e.message });
        });
      } else if (error.details) {
        // Joi error format
        error.details.forEach((e) => {
          errors.push({ field: e.path.join("."), message: e.message });
        });
      } else if (error.issues) {
        // Zod error format
        error.issues.forEach((e) => {
          errors.push({ field: e.path.join("."), message: e.message });
        });
      } else {
        // Generic error fallback
        errors.push({ field: null, message: error.message });
      }

      return res.status(400).json({
        success: false,
        message: "Validation failed",
        errors,
      });
    }
  };
};

export default validate;
