const bcrypt = require('bcryptjs');
const crudOperations = require('../utils/crudOperations');
const User = require('../models/userModel');
const UserResourceStatus = require('../models/userResourceStatusSchema');
const UserSkillEnrollment = require('../models/userSkillEnrollmentSchema');

// Number of rounds used by bcrypt to hash the password
const SALT_ROUNDS = 10;

// Helper: remove passwordHash before sending user data back to client
const omitPassword = (userDoc) => {
  if (!userDoc) return null;
  const userObject = userDoc.toObject ? userDoc.toObject() : { ...userDoc };
  delete userObject.passwordHash;
  return userObject;
};

// Controller: handle HTTP request/response for user registration
const registerUser = async (req, res, next) => {
  try {
    const { fullName, email, password, role } = req.body;

    // Check if email is already used
    const existingUser = await User.findOne({ email });
    if (existingUser) {
      const error = new Error('Email already registered');
      error.statusCode = 409;
      throw error;
    }

    // Hash the plain text password
    const passwordHash = await bcrypt.hash(password, SALT_ROUNDS);

    // Create user with hashed password
    const user = await crudOperations.create(User, {
      fullName,
      email,
      passwordHash,
      role
    });

    // Remove passwordHash before sending response
    const sanitizedUser = omitPassword(user);
    res.status(201).json({ data: sanitizedUser });
  } catch (error) {
    next(error);
  }
};

// Controller: user login, returns user data if email/password are correct
const loginUser = async (req, res, next) => {
  try {
    const { email, password } = req.body;

    // Find user by email
    const user = await User.findOne({ email });
    if (!user) {
      const error = new Error('Invalid credentials');
      error.statusCode = 401;
      throw error;
    }

    // Compare the given password with the stored hash
    const isValid = await bcrypt.compare(password, user.passwordHash);
    if (!isValid) {
      const error = new Error('Invalid credentials');
      error.statusCode = 401;
      throw error;
    }

    // Remove passwordHash before sending response
    const sanitizedUser = omitPassword(user);
    res.json({ data: sanitizedUser });
  } catch (error) {
    next(error);
  }
};

// Controller: get all users
const fetchUsers = async (req, res, next) => {
  try {
    const skip = parseInt(req.query.skip || '0', 10);
    const limit = parseInt(req.query.limit || '100', 10);
    const sort = { createdAt: -1 };

    const users = await crudOperations.list(User, {}, { skip, limit, sort });
    
    // Remove passwordHash from all users
    const sanitizedUsers = users.map(omitPassword);
    res.json({ data: sanitizedUsers });
  } catch (error) {
    next(error);
  }
};

// Controller: get one user by id
const fetchUser = async (req, res, next) => {
  try {
    const user = await crudOperations.getById(User, req.params.id);
    
    // Remove passwordHash before sending response
    const sanitizedUser = omitPassword(user);
    res.json({ data: sanitizedUser });
  } catch (error) {
    next(error);
  }
};

// Controller: update user by id
const updateUser = async (req, res, next) => {
  try {
    const updates = { ...req.body };

    // If a new password is sent, hash it first
    if (updates.password) {
      updates.passwordHash = await bcrypt.hash(updates.password, SALT_ROUNDS);
      delete updates.password;
    }

    const user = await crudOperations.updateById(User, req.params.id, updates);
    
    // Remove passwordHash before sending response
    const sanitizedUser = omitPassword(user);
    res.json({ data: sanitizedUser });
  } catch (error) {
    next(error);
  }
};

// Controller: delete user by id
const deleteUser = async (req, res, next) => {
  try {
    await crudOperations.deleteById(User, req.params.id);
    // 204 means "No Content" but request was successful
    res.status(204).send();
  } catch (error) {
    next(error);
  }
};

// Controller: get user profile statistics
const getUserProfileStats = async (req, res, next) => {
  try {
    const userId = req.params.id;

    // Verify user exists
    const user = await User.findById(userId);
    if (!user) {
      const error = new Error('User not found');
      error.statusCode = 404;
      throw error;
    }

    // Count skills mastered (completed resources)
    const skillsMastered = await UserResourceStatus.countDocuments({
      userId: userId,
      status: 'completed'
    });

    // Count active courses (active enrollments)
    const activeCourses = await UserSkillEnrollment.countDocuments({
      userId: userId,
      status: 'active'
    });

    // Calculate weeks streak (weeks since first enrollment)
    const firstEnrollment = await UserSkillEnrollment.findOne({
      userId: userId
    }).sort({ startedAt: 1 });

    let weeksStreak = 0;
    if (firstEnrollment && firstEnrollment.startedAt) {
      const weeksSinceStart = Math.floor(
        (Date.now() - new Date(firstEnrollment.startedAt).getTime()) / 
        (1000 * 60 * 60 * 24 * 7)
      );
      weeksStreak = Math.max(0, weeksSinceStart);
    }

    // Calculate level based on completed resources (1 level per 5 completed resources)
    const level = Math.floor(skillsMastered / 5) + 1;

    // Count new achievements (completed courses in last 7 days)
    const sevenDaysAgo = new Date(Date.now() - 7 * 24 * 60 * 60 * 1000);
    const recentCompletedCourses = await UserSkillEnrollment.countDocuments({
      userId: userId,
      status: 'completed',
      completedAt: { $gte: sevenDaysAgo }
    });

    // Total achievements (completed courses)
    const totalAchievements = await UserSkillEnrollment.countDocuments({
      userId: userId,
      status: 'completed'
    });

    res.json({
      data: {
        userId: userId,
        level,
        skillsMastered,
        activeCourses,
        weeksStreak,
        newAchievements: recentCompletedCourses,
        totalAchievements
      }
    });
  } catch (error) {
    next(error);
  }
};

// Export all controller functions for the routes file
module.exports = {
  registerUser,
  loginUser,
  fetchUsers,
  fetchUser,
  updateUser,
  deleteUser,
  getUserProfileStats
};

