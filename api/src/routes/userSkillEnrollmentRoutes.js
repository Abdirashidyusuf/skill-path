const express = require('express');
const userSkillEnrollmentController = require('../controllers/userSkillEnrollmentController');

const router = express.Router();

// POST /api/user-skill-enrollments
// Create a new user skill enrollment
router.post('/', userSkillEnrollmentController.createUserSkillEnrollment);

// GET /api/user-skill-enrollments
// Get all user skill enrollments (with optional filtering by userId, skillPathId, status)
router.get('/', userSkillEnrollmentController.fetchUserSkillEnrollments);

// GET /api/user-skill-enrollments/:id
// Get a single user skill enrollment by id
router.get('/:id', userSkillEnrollmentController.fetchUserSkillEnrollment);

// PATCH /api/user-skill-enrollments/:id
// Update a user skill enrollment
router.patch('/:id', userSkillEnrollmentController.updateUserSkillEnrollment);

// DELETE /api/user-skill-enrollments/:id
// Delete a user skill enrollment
router.delete('/:id', userSkillEnrollmentController.deleteUserSkillEnrollment);

// Export the router so it can be mounted in app.js
module.exports = router;
