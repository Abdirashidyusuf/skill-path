const express = require('express');
const skillPathController = require('../controllers/skillPathController');

const router = express.Router();

// POST /api/skill-paths
// Create a new skill path
router.post('/', skillPathController.createSkillPath);

// GET /api/skill-paths
// Get all skill paths
router.get('/', skillPathController.fetchSkillPaths);

// GET /api/skill-paths/:id/details
// Get skill path details with modules, resources, and user progress
// Query params: ?userId=xxx (optional, for user-specific progress and bookmarks)
router.get('/:id/details', skillPathController.fetchSkillPathDetails);

// GET /api/skill-paths/:id
// Get a single skill path by id
router.get('/:id', skillPathController.fetchSkillPath);

// GET /api/skill-paths/:id/details
// Get skill path details with modules, resources, and user progress
// Query params: ?userId=xxx (optional, for user-specific progress and bookmarks)
router.get('/:id/details', skillPathController.fetchSkillPathDetails);

// PATCH /api/skill-paths/:id
// Update a skill path
router.patch('/:id', skillPathController.updateSkillPath);

// DELETE /api/skill-paths/:id
// Delete a skill path
router.delete('/:id', skillPathController.deleteSkillPath);

// Export the router so it can be mounted in app.js
module.exports = router;


