# MongoDB Insert Scripts for Skill Path Application

## Prerequisites
1. You have 6 skill paths already inserted (IDs provided)
2. You need to create a test user first to get a userId
3. After inserting modules, you'll get module _id values to use for resources

---

## Step 1: Insert Modules

**Collection: `modules`**

```json
[
  {
    "skillPathId": ObjectId("6934142908d1d81a67edd989"),
    "title": "Introduction to Backend Development",
    "description": "Learn the fundamentals of server-side programming",
    "displayOrder": 1
  },
  {
    "skillPathId": ObjectId("6934142908d1d81a67edd989"),
    "title": "RESTful API Design",
    "description": "Design and implement REST APIs",
    "displayOrder": 2
  },
  {
    "skillPathId": ObjectId("6934142908d1d81a67edd989"),
    "title": "Database Integration",
    "description": "Connect and interact with databases",
    "displayOrder": 3
  },
  {
    "skillPathId": ObjectId("6934143108d1d81a67edd98c"),
    "title": "Database Fundamentals",
    "description": "Understanding database concepts and SQL",
    "displayOrder": 1
  },
  {
    "skillPathId": ObjectId("6934143108d1d81a67edd98c"),
    "title": "Database Optimization",
    "description": "Performance tuning and optimization techniques",
    "displayOrder": 2
  },
  {
    "skillPathId": ObjectId("6934143d08d1d81a67edd98f"),
    "title": "HTML & CSS Basics",
    "description": "Building the foundation of web pages",
    "displayOrder": 1
  },
  {
    "skillPathId": ObjectId("6934143d08d1d81a67edd98f"),
    "title": "JavaScript Fundamentals",
    "description": "Learn core JavaScript concepts",
    "displayOrder": 2
  },
  {
    "skillPathId": ObjectId("6934143d08d1d81a67edd98f"),
    "title": "React Framework",
    "description": "Build modern user interfaces with React",
    "displayOrder": 3
  },
  {
    "skillPathId": ObjectId("6934144608d1d81a67edd992"),
    "title": "Full Stack Architecture",
    "description": "Understanding full stack application structure",
    "displayOrder": 1
  },
  {
    "skillPathId": ObjectId("6934144608d1d81a67edd992"),
    "title": "MERN Stack Development",
    "description": "Build applications with MongoDB, Express, React, Node.js",
    "displayOrder": 2
  },
  {
    "skillPathId": ObjectId("6934144f08d1d81a67edd995"),
    "title": "Graphic Design Basics",
    "description": "Introduction to visual design principles",
    "displayOrder": 1
  },
  {
    "skillPathId": ObjectId("6934144f08d1d81a67edd995"),
    "title": "Video Editing",
    "description": "Create and edit professional videos",
    "displayOrder": 2
  },
  {
    "skillPathId": ObjectId("6934145808d1d81a67edd998"),
    "title": "Network Fundamentals",
    "description": "Understanding network protocols and architecture",
    "displayOrder": 1
  },
  {
    "skillPathId": ObjectId("6934145808d1d81a67edd998"),
    "title": "Network Security",
    "description": "Implementing secure network configurations",
    "displayOrder": 2
  }
]
```

**After inserting, note the _id values of modules (e.g., let's call them MODULE_ID_1, MODULE_ID_2, etc.)**

---

## Step 2: Insert Menus

**Collection: `menus`**

```json
[
  {
    "title": "Dashboard",
    "path": "/dashboard",
    "icon": "dashboard",
    "parentId": null,
    "displayOrder": 1,
    "isActive": true
  },
  {
    "title": "Skills",
    "path": "/skills",
    "icon": "skills",
    "parentId": null,
    "displayOrder": 2,
    "isActive": true
  },
  {
    "title": "My Progress",
    "path": "/progress",
    "icon": "progress",
    "parentId": null,
    "displayOrder": 3,
    "isActive": true
  },
  {
    "title": "Profile",
    "path": "/profile",
    "icon": "profile",
    "parentId": null,
    "displayOrder": 4,
    "isActive": true
  },
  {
    "title": "Settings",
    "path": "/settings",
    "icon": "settings",
    "parentId": null,
    "displayOrder": 5,
    "isActive": true
  }
]
```

---

## Step 3: Create a Test User (if you don't have one)

**Collection: `users`**

```json
{
  "fullName": "John Doe",
  "email": "john.doe@example.com",
  "passwordHash": "$2a$10$rOzJqKqKqKqKqKqKqKqKqOqKqKqKqKqKqKqKqKqKqKqKqKqKqKqKq",
  "role": "student"
}
```

**Note: The passwordHash above is a placeholder. Use bcrypt to hash a real password, or register a user through your API to get a real userId.**

**After creating user, note the _id (let's call it USER_ID_1)**

---

## Step 4: Insert Resources

**Collection: `resources`**

**IMPORTANT: Replace MODULE_ID_1, MODULE_ID_2, etc. with actual _id values from your modules collection**

```json
[
  {
    "moduleId": ObjectId("MODULE_ID_1"),
    "title": "Backend Development Overview",
    "description": "Introduction to backend development concepts",
    "resourceType": "video",
    "url": "https://example.com/videos/backend-overview",
    "displayOrder": 1,
    "estimatedMinutes": 15
  },
  {
    "moduleId": ObjectId("MODULE_ID_1"),
    "title": "Backend Development Guide",
    "description": "Complete guide to backend development",
    "resourceType": "documentation",
    "url": "https://example.com/docs/backend-guide",
    "displayOrder": 2,
    "estimatedMinutes": 30
  },
  {
    "moduleId": ObjectId("MODULE_ID_2"),
    "title": "REST API Best Practices",
    "description": "Learn REST API design patterns",
    "resourceType": "article",
    "url": "https://example.com/articles/rest-api-best-practices",
    "displayOrder": 1,
    "estimatedMinutes": 20
  },
  {
    "moduleId": ObjectId("MODULE_ID_3"),
    "title": "Database Connection Tutorial",
    "description": "How to connect to databases",
    "resourceType": "video",
    "url": "https://example.com/videos/database-connection",
    "displayOrder": 1,
    "estimatedMinutes": 25
  },
  {
    "moduleId": ObjectId("MODULE_ID_4"),
    "title": "SQL Fundamentals",
    "description": "Learn SQL basics",
    "resourceType": "documentation",
    "url": "https://example.com/docs/sql-fundamentals",
    "displayOrder": 1,
    "estimatedMinutes": 45
  },
  {
    "moduleId": ObjectId("MODULE_ID_5"),
    "title": "Database Indexing Guide",
    "description": "Understanding database indexes",
    "resourceType": "article",
    "url": "https://example.com/articles/database-indexing",
    "displayOrder": 1,
    "estimatedMinutes": 30
  },
  {
    "moduleId": ObjectId("MODULE_ID_6"),
    "title": "HTML5 Tutorial",
    "description": "Modern HTML5 features",
    "resourceType": "video",
    "url": "https://example.com/videos/html5-tutorial",
    "displayOrder": 1,
    "estimatedMinutes": 40
  },
  {
    "moduleId": ObjectId("MODULE_ID_7"),
    "title": "JavaScript ES6+ Features",
    "description": "Modern JavaScript features",
    "resourceType": "documentation",
    "url": "https://example.com/docs/javascript-es6",
    "displayOrder": 1,
    "estimatedMinutes": 60
  },
  {
    "moduleId": ObjectId("MODULE_ID_8"),
    "title": "React Hooks Explained",
    "description": "Understanding React Hooks",
    "resourceType": "video",
    "url": "https://example.com/videos/react-hooks",
    "displayOrder": 1,
    "estimatedMinutes": 35
  }
]
```

**After inserting, note the _id values of resources (RESOURCE_ID_1, RESOURCE_ID_2, etc.)**

---

## Step 5: Insert User Skill Enrollments

**Collection: `userskillenrollments`**

**IMPORTANT: Replace USER_ID_1 with actual user _id, and use skill path IDs from your data**

```json
[
  {
    "userId": ObjectId("USER_ID_1"),
    "skillPathId": ObjectId("6934142908d1d81a67edd989"),
    "status": "active",
    "progressPercent": 25,
    "startedAt": new Date("2025-01-01T00:00:00Z")
  },
  {
    "userId": ObjectId("USER_ID_1"),
    "skillPathId": ObjectId("6934143d08d1d81a67edd98f"),
    "status": "active",
    "progressPercent": 50,
    "startedAt": new Date("2025-01-15T00:00:00Z")
  },
  {
    "userId": ObjectId("USER_ID_1"),
    "skillPathId": ObjectId("6934144608d1d81a67edd992"),
    "status": "completed",
    "progressPercent": 100,
    "startedAt": new Date("2024-12-01T00:00:00Z"),
    "completedAt": new Date("2024-12-31T00:00:00Z")
  }
]
```

---

## Step 6: Insert User Resource Statuses

**Collection: `userresourcestatuses`**

**IMPORTANT: Replace USER_ID_1 and RESOURCE_ID_1, RESOURCE_ID_2, etc. with actual _id values**

```json
[
  {
    "userId": ObjectId("USER_ID_1"),
    "resourceId": ObjectId("RESOURCE_ID_1"),
    "status": "completed",
    "completedAt": new Date("2025-01-05T00:00:00Z"),
    "lastUpdated": new Date("2025-01-05T00:00:00Z")
  },
  {
    "userId": ObjectId("USER_ID_1"),
    "resourceId": ObjectId("RESOURCE_ID_2"),
    "status": "in_progress",
    "lastUpdated": new Date("2025-01-10T00:00:00Z")
  },
  {
    "userId": ObjectId("USER_ID_1"),
    "resourceId": ObjectId("RESOURCE_ID_3"),
    "status": "not_started",
    "lastUpdated": new Date("2025-01-01T00:00:00Z")
  },
  {
    "userId": ObjectId("USER_ID_1"),
    "resourceId": ObjectId("RESOURCE_ID_4"),
    "status": "completed",
    "completedAt": new Date("2025-01-08T00:00:00Z"),
    "lastUpdated": new Date("2025-01-08T00:00:00Z")
  }
]
```

---

## Step 7: Insert Activity Logs

**Collection: `activitylogs`**

**IMPORTANT: Replace USER_ID_1 with actual user _id**

```json
[
  {
    "userId": ObjectId("USER_ID_1"),
    "eventType": "login",
    "details": {
      "ipAddress": "192.168.1.1",
      "userAgent": "Mozilla/5.0"
    }
  },
  {
    "userId": ObjectId("USER_ID_1"),
    "eventType": "resource_completed",
    "details": {
      "resourceId": "RESOURCE_ID_1",
      "resourceTitle": "Backend Development Overview"
    }
  },
  {
    "userId": ObjectId("USER_ID_1"),
    "eventType": "enrollment_started",
    "details": {
      "skillPathId": "6934142908d1d81a67edd989",
      "skillPathName": "Backend"
    }
  },
  {
    "userId": ObjectId("USER_ID_1"),
    "eventType": "progress_updated",
    "details": {
      "skillPathId": "6934142908d1d81a67edd989",
      "oldProgress": 20,
      "newProgress": 25
    }
  },
  {
    "userId": ObjectId("USER_ID_1"),
    "eventType": "login",
    "details": {
      "ipAddress": "192.168.1.2",
      "userAgent": "Mozilla/5.0"
    }
  }
]
```

---

## Quick Reference: ObjectId Format

In MongoDB Compass, when inserting documents:
- Use `ObjectId("6934142908d1d81a67edd989")` format
- Or just paste the string `"6934142908d1d81a67edd989"` and MongoDB will convert it

## Tips for MongoDB Compass

1. **Insert Documents**: Click "INSERT DOCUMENT" button
2. **Paste JSON**: Copy the JSON array and paste it
3. **Format**: Make sure dates use `new Date("2025-01-01T00:00:00Z")` format
4. **ObjectId**: Use `ObjectId("...")` or just the string value
5. **Replace Placeholders**: Always replace MODULE_ID_X, USER_ID_1, RESOURCE_ID_X with actual _id values from your database













