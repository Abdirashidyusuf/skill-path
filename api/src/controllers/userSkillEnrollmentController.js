const crudOperations = require('../utils/crudOperations');
const UserSkillEnrollment = require('../models/userSkillEnrollmentSchema');

// Controller: create a new user skill enrollment
const createUserSkillEnrollment = async (req, res, next) => {
  try {
    // Check if enrollment already exists for this user and skill path
    const existing = await UserSkillEnrollment.findOne({
      userId: req.body.userId,
      skillPathId: req.body.skillPathId
    });

    if (existing) {
      const error = new Error('User is already enrolled in this skill path');
      error.statusCode = 409;
      throw error;
    }

    // Set startedAt if not provided
    const enrollmentData = { ...req.body };
    if (!enrollmentData.startedAt) {
      enrollmentData.startedAt = new Date();
    }

    // Set completedAt if status is completed
    if (enrollmentData.status === 'completed' && !enrollmentData.completedAt) {
      enrollmentData.completedAt = new Date();
    }

    // Ensure progressPercent is between 0-100
    if (enrollmentData.progressPercent !== undefined) {
      enrollmentData.progressPercent = Math.max(0, Math.min(100, enrollmentData.progressPercent));
    }

    const enrollment = await crudOperations.create(
      UserSkillEnrollment,
      enrollmentData
    );
    res.status(201).json({ data: enrollment });
  } catch (error) {
    next(error);
  }
};

// Controller: get all user skill enrollments
const fetchUserSkillEnrollments = async (req, res, next) => {
  try {
    const filter = {};
    if (req.query.userId) filter.userId = req.query.userId;
    if (req.query.skillPathId) filter.skillPathId = req.query.skillPathId;
    if (req.query.status) filter.status = req.query.status;

    const skip = parseInt(req.query.skip || '0', 10);
    const limit = parseInt(req.query.limit || '100', 10);
    const sort = { createdAt: -1 };

    const enrollments = await crudOperations.list(
      UserSkillEnrollment,
      filter,
      {
        skip,
        limit,
        sort,
        populate: ['userId', 'skillPathId']
      }
    );
    res.json({ data: enrollments });
  } catch (error) {
    next(error);
  }
};

// Controller: get one user skill enrollment by id
const fetchUserSkillEnrollment = async (req, res, next) => {
  try {
    const enrollment = await crudOperations.getById(
      UserSkillEnrollment,
      req.params.id,
      {
        populate: ['userId', 'skillPathId']
      }
    );
    res.json({ data: enrollment });
  } catch (error) {
    next(error);
  }
};

// Controller: update a user skill enrollment
const updateUserSkillEnrollment = async (req, res, next) => {
  try {
    const updates = { ...req.body };

    // Ensure progressPercent is between 0-100
    if (updates.progressPercent !== undefined) {
      updates.progressPercent = Math.max(0, Math.min(100, updates.progressPercent));
    }

    // Set completedAt if status is being changed to completed
    if (updates.status === 'completed' && !updates.completedAt) {
      updates.completedAt = new Date();
    }

    // Clear completedAt if status is changed from completed
    if (updates.status && updates.status !== 'completed') {
      updates.completedAt = null;
    }

    // Auto-update progressPercent to 100 if status is completed
    if (updates.status === 'completed' && updates.progressPercent === undefined) {
      updates.progressPercent = 100;
    }

    const enrollment = await crudOperations.updateById(
      UserSkillEnrollment,
      req.params.id,
      updates
    );
    res.json({ data: enrollment });
  } catch (error) {
    next(error);
  }
};

// Controller: delete a user skill enrollment
const deleteUserSkillEnrollment = async (req, res, next) => {
  try {
    await crudOperations.deleteById(UserSkillEnrollment, req.params.id);
    res.status(204).send();
  } catch (error) {
    next(error);
  }
};

module.exports = {
  createUserSkillEnrollment,
  fetchUserSkillEnrollments,
  fetchUserSkillEnrollment,
  updateUserSkillEnrollment,
  deleteUserSkillEnrollment
};
