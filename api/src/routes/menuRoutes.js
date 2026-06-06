const express = require('express');
const menuController = require('../controllers/menuController');

const router = express.Router();

// POST /api/menus
// Create a new menu item
router.post('/', menuController.createMenu);

// GET /api/menus
// Get all menu items (with optional filtering by parentId, isActive)
router.get('/', menuController.fetchMenus);

// GET /api/menus/:id
// Get a single menu item by id
router.get('/:id', menuController.fetchMenu);

// PATCH /api/menus/:id
// Update a menu item
router.patch('/:id', menuController.updateMenu);

// DELETE /api/menus/:id
// Delete a menu item
router.delete('/:id', menuController.deleteMenu);

// Export the router so it can be mounted in app.js
module.exports = router;
