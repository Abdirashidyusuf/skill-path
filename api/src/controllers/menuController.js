const crudOperations = require('../utils/crudOperations');
const Menu = require('../models/menuSchema');

// Controller: create a new menu item
const createMenu = async (req, res, next) => {
  try {
    const menu = await crudOperations.create(Menu, req.body);
    res.status(201).json({ data: menu });
  } catch (error) {
    next(error);
  }
};

// Controller: get all menu items
const fetchMenus = async (req, res, next) => {
  try {
    const filter = {};
    if (req.query.parentId !== undefined) {
      filter.parentId = req.query.parentId === 'null' ? null : req.query.parentId;
    }
    if (req.query.isActive !== undefined) {
      filter.isActive = req.query.isActive === 'true';
    }

    const skip = parseInt(req.query.skip || '0', 10);
    const limit = parseInt(req.query.limit || '100', 10);
    const sort = { displayOrder: 1, createdAt: 1 };

    const menus = await crudOperations.list(Menu, filter, {
      skip,
      limit,
      sort,
      populate: 'parentId'
    });
    res.json({ data: menus });
  } catch (error) {
    next(error);
  }
};

// Controller: get one menu item by id
const fetchMenu = async (req, res, next) => {
  try {
    const menu = await crudOperations.getById(Menu, req.params.id, {
      populate: 'parentId'
    });
    res.json({ data: menu });
  } catch (error) {
    next(error);
  }
};

// Controller: update a menu item
const updateMenu = async (req, res, next) => {
  try {
    const menu = await crudOperations.updateById(Menu, req.params.id, req.body);
    res.json({ data: menu });
  } catch (error) {
    next(error);
  }
};

// Controller: delete a menu item
const deleteMenu = async (req, res, next) => {
  try {
    await crudOperations.deleteById(Menu, req.params.id);
    res.status(204).send();
  } catch (error) {
    next(error);
  }
};

module.exports = {
  createMenu,
  fetchMenus,
  fetchMenu,
  updateMenu,
  deleteMenu
};
