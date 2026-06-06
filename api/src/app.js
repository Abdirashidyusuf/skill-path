const express = require('express');
const cors = require('cors');
const userRoutes = require('./routes/userRoutes');
const skillPathRoutes = require('./routes/skillPathRoutes');
const moduleRoutes = require('./routes/moduleRoutes');
const resourceRoutes = require('./routes/resourceRoutes');
const userResourceStatusRoutes = require('./routes/userResourceStatusRoutes');
const userSkillEnrollmentRoutes = require('./routes/userSkillEnrollmentRoutes');
const activityLogRoutes = require('./routes/activityLogRoutes');
const menuRoutes = require('./routes/menuRoutes');
const dashboardRoutes = require('./routes/dashboardRoutes');

// Create a new Express application
const app = express();

// Enable CORS so the frontend can call this API from another origin
app.use(cors());

// Parse incoming JSON bodies
app.use(express.json());

// Mount all user-related routes under /api/users
app.use('/api/users', userRoutes);

// Mount all skill-path-related routes under /api/skill-paths
app.use('/api/skill-paths', skillPathRoutes);

// Mount module-related routes under /api/modules
app.use('/api/modules', moduleRoutes);

// Mount resource-related routes under /api/resources
app.use('/api/resources', resourceRoutes);

// Mount user-resource-status-related routes under /api/user-resource-statuses
app.use('/api/user-resource-statuses', userResourceStatusRoutes);

// Mount user-skill-enrollment-related routes under /api/user-skill-enrollments
app.use('/api/user-skill-enrollments', userSkillEnrollmentRoutes);

// Mount activity-log-related routes under /api/activity-logs
app.use('/api/activity-logs', activityLogRoutes);

// Mount menu-related routes under /api/menus
app.use('/api/menus', menuRoutes);

// Mount dashboard-related routes under /api/dashboard
app.use('/api/dashboard', dashboardRoutes);

// A simple health check / welcome route
app.get('/', (req, res) => {
  res.json({ message: 'IT Skill Tracker API running' });
});

// Global error handler
// Any error passed with next(err) will end up here
app.use((err, req, res, _next) => {
  const status = err.statusCode || 500;
  res.status(status).json({
    error: err.message || 'Internal server error'
  });
});

module.exports = app;
