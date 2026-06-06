const express = require('express');
const userController = require('../controllers/userController');
const {
  createUserRules,
  loginRules,
  updateUserRules,
  userIdRule,
  handleValidationErrors
} = require('../middlewares/userValidation');

const router = express.Router();

// POST /api/users/register
// Register a new user
router.post(
  '/register',
  createUserRules,
  handleValidationErrors,
  userController.registerUser
);

// POST /api/users/login
// Login an existing user
router.post(
  '/login',
  loginRules,
  handleValidationErrors,
  userController.loginUser
);

// GET /api/users
// Get all users
router.get('/', userController.fetchUsers);

// GET /api/users/:id/profile-stats
// Get user profile statistics
router.get(
  '/:id/profile-stats',
  userIdRule,
  handleValidationErrors,
  userController.getUserProfileStats
);

// GET /api/users/:id
// Get a single user by id
router.get(
  '/:id',
  userIdRule,
  handleValidationErrors,
  userController.fetchUser
);

// PATCH /api/users/:id
// Update user information
router.patch(
  '/:id',
  [...userIdRule, ...updateUserRules],
  handleValidationErrors,
  userController.updateUser
);

// DELETE /api/users/:id
// Delete a user
router.delete(
  '/:id',
  userIdRule,
  handleValidationErrors,
  userController.deleteUser
);

// Export the router to be mounted in app.js
module.exports = router;

