const crudOperations = require('../utils/crudOperations');
const ActivityLog = require('../models/activityLogSchema');

// Controller: create a new activity log
const createActivityLog = async (req, res, next) => {
  try {
    const activityLog = await crudOperations.create(ActivityLog, req.body);
    res.status(201).json({ data: activityLog });
  } catch (error) {
    next(error);
  }
};

// Controller: get all activity logs
const fetchActivityLogs = async (req, res, next) => {
  try {
    const filter = {};
    if (req.query.userId) filter.userId = req.query.userId;
    if (req.query.eventType) filter.eventType = req.query.eventType;

    // Date range filtering
    if (req.query.startDate || req.query.endDate) {
      filter.createdAt = {};
      if (req.query.startDate) {
        filter.createdAt.$gte = new Date(req.query.startDate);
      }
      if (req.query.endDate) {
        filter.createdAt.$lte = new Date(req.query.endDate);
      }
    }

    const skip = parseInt(req.query.skip || '0', 10);
    const limit = parseInt(req.query.limit || '100', 10);
    const sort = { createdAt: -1 };

    const activityLogs = await crudOperations.list(ActivityLog, filter, {
      skip,
      limit,
      sort,
      populate: 'userId'
    });
    res.json({ data: activityLogs });
  } catch (error) {
    next(error);
  }
};

// Controller: get one activity log by id
const fetchActivityLog = async (req, res, next) => {
  try {
    const activityLog = await crudOperations.getById(
      ActivityLog,
      req.params.id,
      {
        populate: 'userId'
      }
    );
    res.json({ data: activityLog });
  } catch (error) {
    next(error);
  }
};

// Controller: update an activity log
const updateActivityLog = async (req, res, next) => {
  try {
    const activityLog = await crudOperations.updateById(
      ActivityLog,
      req.params.id,
      req.body
    );
    res.json({ data: activityLog });
  } catch (error) {
    next(error);
  }
};

// Controller: delete an activity log
const deleteActivityLog = async (req, res, next) => {
  try {
    await crudOperations.deleteById(ActivityLog, req.params.id);
    res.status(204).send();
  } catch (error) {
    next(error);
  }
};

module.exports = {
  createActivityLog,
  fetchActivityLogs,
  fetchActivityLog,
  updateActivityLog,
  deleteActivityLog
};
