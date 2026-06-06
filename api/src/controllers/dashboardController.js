const User = require('../models/userModel');
const UserSkillEnrollment = require('../models/userSkillEnrollmentSchema');
const SkillPath = require('../models/skillPathModel');

// Get dashboard statistics
const getDashboardStats = async (req, res, next) => {
  try {
    // Total learners (all users with role 'student')
    const totalLearners = await User.countDocuments({ role: 'student' });

    // Active now (users who have activity in last 24 hours)
    // We'll consider users with recent enrollment updates as "active"
    const oneDayAgo = new Date(Date.now() - 24 * 60 * 60 * 1000);
    const activeEnrollments = await UserSkillEnrollment.find({
      updatedAt: { $gte: oneDayAgo },
      status: 'active'
    }).distinct('userId');
    const activeNow = activeEnrollments.length;

    res.json({
      data: {
        totalLearners,
        activeNow
      }
    });
  } catch (error) {
    next(error);
  }
};

// Get learner progress list with filtering
const getLearnerProgress = async (req, res, next) => {
  try {
    const { filter = 'all' } = req.query; // all, active, at_risk, completed

    // Get all enrollments with populated user and skillPath
    let query = UserSkillEnrollment.find({})
      .populate('userId', 'fullName email')
      .populate('skillPathId', 'name')
      .sort({ updatedAt: -1 });

    // Apply filters
    if (filter === 'active') {
      query = query.where('status').equals('active');
    } else if (filter === 'completed') {
      query = query.where('status').equals('completed');
    } else if (filter === 'at_risk') {
      // At risk: active but low progress (< 30%) and no recent activity (7+ days)
      const sevenDaysAgo = new Date(Date.now() - 7 * 24 * 60 * 60 * 1000);
      query = query.where('status').equals('active')
        .where('progressPercent').lt(30)
        .where('updatedAt').lt(sevenDaysAgo);
    }
    // 'all' shows everything

    const enrollments = await query.lean();

    // Transform to learner progress format
    const learnerProgress = enrollments.map(enrollment => {
      const user = enrollment.userId;
      const skillPath = enrollment.skillPathId;

      // Determine status badge
      let status = 'ACTIVE';
      let statusColor = 'green';
      
      if (enrollment.status === 'completed') {
        status = 'COMPLETED';
        statusColor = 'green';
      } else if (enrollment.status === 'abandoned') {
        status = 'ABANDONED';
        statusColor = 'red';
      } else {
        // Check if at risk
        const sevenDaysAgo = new Date(Date.now() - 7 * 24 * 60 * 60 * 1000);
        if (enrollment.progressPercent < 30 && enrollment.updatedAt < sevenDaysAgo) {
          status = 'AT RISK';
          statusColor = 'red';
        } else if (enrollment.updatedAt < new Date(Date.now() - 3 * 24 * 60 * 60 * 1000)) {
          status = 'IDLE';
          statusColor = 'yellow';
        } else {
          status = 'ACTIVE';
          statusColor = 'green';
        }
      }

      return {
        id: enrollment._id.toString(),
        userId: user._id.toString(),
        userName: user.fullName,
        userEmail: user.email,
        courseName: skillPath ? skillPath.name : 'Unknown Course',
        status: status,
        statusColor: statusColor,
        progressPercent: enrollment.progressPercent || 0,
        skillPathId: enrollment.skillPathId._id.toString(),
        updatedAt: enrollment.updatedAt
      };
    });

    res.json({ data: learnerProgress });
  } catch (error) {
    console.error('Error fetching learner progress:', error);
    next(error);
  }
};

module.exports = {
  getDashboardStats,
  getLearnerProgress
};

