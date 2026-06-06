const { body, validationResult, param } = require('express-validator');

// Middleware: check if validation errors exist and return them if yes
const handleValidationErrors = (req, res, next) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    // 422 means "Unprocessable Entity" (invalid input)
    return res.status(422).json({ errors: errors.array() });
  }
  next();
};

// Rules for creating a new user (register)
const createUserRules = [
  body('fullName').trim().notEmpty().withMessage('Full name is required'),
  body('email').isEmail().withMessage('A valid email is required'),
  body('password')
    .isLength({ min: 8 })
    .withMessage('Password must be at least 8 characters long'),
  body('role')
    .optional()
    .isIn(['student', 'admin'])
    .withMessage('Role must be student or admin')
];

// Rules for logging in a user
const loginRules = [
  body('email').isEmail().withMessage('A valid email is required'),
  body('password').notEmpty().withMessage('Password is required')
];

// Rules for validating :id route parameter
const userIdRule = [
  param('id').isMongoId().withMessage('Valid user id is required')
];

// Rules for updating a user (all fields are optional here)
const updateUserRules = [
  body('fullName').optional().trim().notEmpty(),
  body('email').optional().isEmail().withMessage('Email must be valid'),
  body('password')
    .optional()
    .isLength({ min: 8 })
    .withMessage('Password must be at least 8 characters long'),
  body('role')
    .optional()
    .isIn(['student', 'admin'])
    .withMessage('Role must be student or admin')
];

// Export all validation middlewares to be used in routes
module.exports = {
  handleValidationErrors,
  createUserRules,
  loginRules,
  updateUserRules,
  userIdRule
};
