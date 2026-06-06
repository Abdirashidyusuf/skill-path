# Database Models Documentation

This document provides a comprehensive overview of all database models (tables) used in the SkillPath application.

## Table of Contents

1. [User](#user)
2. [SkillPath](#skillpath)
3. [Module](#module)
4. [Resource](#resource)
5. [UserSkillEnrollment](#userskillenrollment)
6. [UserResourceStatus](#userresourcestatus)
7. [ActivityLog](#activitylog)
8. [Menu](#menu)
9. [Relationships Diagram](#relationships-diagram)
10. [Indexes Summary](#indexes-summary)

---

## User

**Collection Name:** `users`  
**Model Name:** `User`

Stores user account information and authentication data.

### Fields

| Field | Type | Required | Default | Description |
|-------|------|----------|---------|-------------|
| `_id` | ObjectId | Auto | - | Primary key |
| `fullName` | String | ✅ Yes | - | User's full name (trimmed) |
| `email` | String | ✅ Yes | - | User's email (unique, lowercase) |
| `passwordHash` | String | ✅ Yes | - | Bcrypt hashed password |
| `role` | String | No | `'student'` | User role: `'student'` or `'admin'` |
| `createdAt` | Date | Auto | - | Timestamp of creation |
| `updatedAt` | Date | Auto | - | Timestamp of last update |

### Constraints

- `email` must be unique
- `email` is automatically converted to lowercase
- `role` must be one of: `'student'`, `'admin'`

### Relationships

- Referenced by: `UserSkillEnrollment`, `UserResourceStatus`, `ActivityLog`

### Example Document

```json
{
  "_id": "507f1f77bcf86cd799439011",
  "fullName": "John Doe",
  "email": "john.doe@example.com",
  "passwordHash": "$2a$10$...",
  "role": "student",
  "createdAt": "2024-01-15T10:30:00.000Z",
  "updatedAt": "2024-01-15T10:30:00.000Z"
}
```

---

## SkillPath

**Collection Name:** `skillpaths`  
**Model Name:** `SkillPath`

Represents a learning path or skill category (e.g., "Frontend Development", "Backend", "UX Design").

### Fields

| Field | Type | Required | Default | Description |
|-------|------|----------|---------|-------------|
| `_id` | ObjectId | Auto | - | Primary key |
| `name` | String | ✅ Yes | - | Display name (e.g., "Frontend Developer") |
| `slug` | String | ✅ Yes | - | URL-friendly identifier (unique) |
| `description` | String | No | - | Optional description text |
| `iconName` | String | No | - | Icon name for UI (e.g., "Code", "Book") |
| `isActive` | Boolean | No | `true` | Soft delete flag |
| `createdAt` | Date | Auto | - | Timestamp of creation |
| `updatedAt` | Date | Auto | - | Timestamp of last update |

### Constraints

- `slug` must be unique
- `slug` should be URL-friendly (e.g., "frontend-developer")

### Relationships

- Has many: `Module`
- Referenced by: `UserSkillEnrollment`

### Example Document

```json
{
  "_id": "507f1f77bcf86cd799439012",
  "name": "Frontend Development",
  "slug": "frontend-development",
  "description": "Learn modern frontend technologies",
  "iconName": "code",
  "isActive": true,
  "createdAt": "2024-01-15T10:30:00.000Z",
  "updatedAt": "2024-01-15T10:30:00.000Z"
}
```

---

## Module

**Collection Name:** `modules`  
**Model Name:** `Module`

Represents a module within a skill path (e.g., "HTML Basics", "CSS Fundamentals").

### Fields

| Field | Type | Required | Default | Description |
|-------|------|----------|---------|-------------|
| `_id` | ObjectId | Auto | - | Primary key |
| `skillPathId` | ObjectId | ✅ Yes | - | Reference to `SkillPath` |
| `title` | String | ✅ Yes | - | Module title |
| `description` | String | No | - | Optional description |
| `displayOrder` | Number | No | `1` | Order for display/sorting |
| `createdAt` | Date | Auto | - | Timestamp of creation |
| `updatedAt` | Date | Auto | - | Timestamp of last update |

### Constraints

- `skillPathId` must reference a valid `SkillPath`

### Relationships

- Belongs to: `SkillPath` (via `skillPathId`)
- Has many: `Resource`

### Indexes

- Compound index on `{ skillPathId: 1, displayOrder: 1 }` for efficient sorting

### Example Document

```json
{
  "_id": "507f1f77bcf86cd799439013",
  "skillPathId": "507f1f77bcf86cd799439012",
  "title": "HTML Basics",
  "description": "Introduction to HTML",
  "displayOrder": 1,
  "createdAt": "2024-01-15T10:30:00.000Z",
  "updatedAt": "2024-01-15T10:30:00.000Z"
}
```

---

## Resource

**Collection Name:** `resources`  
**Model Name:** `Resource`

Represents a learning resource within a module (e.g., video, article, documentation).

### Fields

| Field | Type | Required | Default | Description |
|-------|------|----------|---------|-------------|
| `_id` | ObjectId | Auto | - | Primary key |
| `moduleId` | ObjectId | ✅ Yes | - | Reference to `Module` |
| `title` | String | ✅ Yes | - | Resource title |
| `description` | String | No | - | Optional description |
| `resourceType` | String | ✅ Yes | - | Type: `'documentation'`, `'video'`, `'article'`, `'other'` |
| `url` | String | ✅ Yes | - | Resource URL |
| `displayOrder` | Number | No | `1` | Order for display/sorting |
| `estimatedMinutes` | Number | No | - | Estimated time to complete (minutes) |
| `createdAt` | Date | Auto | - | Timestamp of creation |
| `updatedAt` | Date | Auto | - | Timestamp of last update |

### Constraints

- `resourceType` must be one of: `'documentation'`, `'video'`, `'article'`, `'other'`
- `moduleId` must reference a valid `Module`

### Relationships

- Belongs to: `Module` (via `moduleId`)
- Referenced by: `UserResourceStatus`

### Indexes

- Compound index on `{ moduleId: 1, displayOrder: 1 }` for efficient sorting

### Example Document

```json
{
  "_id": "507f1f77bcf86cd799439014",
  "moduleId": "507f1f77bcf86cd799439013",
  "title": "HTML5 Introduction Video",
  "description": "Learn the basics of HTML5",
  "resourceType": "video",
  "url": "https://example.com/video/html5-intro",
  "displayOrder": 1,
  "estimatedMinutes": 15,
  "createdAt": "2024-01-15T10:30:00.000Z",
  "updatedAt": "2024-01-15T10:30:00.000Z"
}
```

---

## UserSkillEnrollment

**Collection Name:** `userskillenrollments`  
**Model Name:** `UserSkillEnrollment`

Tracks a user's enrollment and progress in a skill path.

### Fields

| Field | Type | Required | Default | Description |
|-------|------|----------|---------|-------------|
| `_id` | ObjectId | Auto | - | Primary key |
| `userId` | ObjectId | ✅ Yes | - | Reference to `User` |
| `skillPathId` | ObjectId | ✅ Yes | - | Reference to `SkillPath` |
| `status` | String | No | `'active'` | Status: `'active'`, `'completed'`, `'abandoned'` |
| `progressPercent` | Number | No | `0` | Progress percentage (0-100) |
| `startedAt` | Date | No | `Date.now()` | When enrollment started |
| `completedAt` | Date | No | - | When enrollment completed (if applicable) |
| `createdAt` | Date | Auto | - | Timestamp of creation |
| `updatedAt` | Date | Auto | - | Timestamp of last update |

### Constraints

- `status` must be one of: `'active'`, `'completed'`, `'abandoned'`
- `progressPercent` should be between 0-100
- Unique compound index on `{ userId: 1, skillPathId: 1 }` (one enrollment per user per skill path)

### Relationships

- Belongs to: `User` (via `userId`)
- Belongs to: `SkillPath` (via `skillPathId`)

### Indexes

- Unique compound index on `{ userId: 1, skillPathId: 1 }`

### Example Document

```json
{
  "_id": "507f1f77bcf86cd799439015",
  "userId": "507f1f77bcf86cd799439011",
  "skillPathId": "507f1f77bcf86cd799439012",
  "status": "active",
  "progressPercent": 65,
  "startedAt": "2024-01-15T10:30:00.000Z",
  "completedAt": null,
  "createdAt": "2024-01-15T10:30:00.000Z",
  "updatedAt": "2024-01-15T11:00:00.000Z"
}
```

---

## UserResourceStatus

**Collection Name:** `userresourcestatuses`  
**Model Name:** `UserResourceStatus`

Tracks a user's completion status for individual resources.

### Fields

| Field | Type | Required | Default | Description |
|-------|------|----------|---------|-------------|
| `_id` | ObjectId | Auto | - | Primary key |
| `userId` | ObjectId | ✅ Yes | - | Reference to `User` |
| `resourceId` | ObjectId | ✅ Yes | - | Reference to `Resource` |
| `status` | String | No | `'completed'` | Status: `'not_started'`, `'in_progress'`, `'completed'` |
| `completedAt` | Date | No | - | When resource was completed |
| `lastUpdated` | Date | No | `Date.now()` | Last update timestamp |
| `createdAt` | Date | Auto | - | Timestamp of creation |
| `updatedAt` | Date | Auto | - | Timestamp of last update |

### Constraints

- `status` must be one of: `'not_started'`, `'in_progress'`, `'completed'`
- Unique compound index on `{ userId: 1, resourceId: 1 }` (one status per user per resource)

### Relationships

- Belongs to: `User` (via `userId`)
- Belongs to: `Resource` (via `resourceId`)

### Indexes

- Unique compound index on `{ userId: 1, resourceId: 1 }`

### Example Document

```json
{
  "_id": "507f1f77bcf86cd799439016",
  "userId": "507f1f77bcf86cd799439011",
  "resourceId": "507f1f77bcf86cd799439014",
  "status": "completed",
  "completedAt": "2024-01-15T11:00:00.000Z",
  "lastUpdated": "2024-01-15T11:00:00.000Z",
  "createdAt": "2024-01-15T11:00:00.000Z",
  "updatedAt": "2024-01-15T11:00:00.000Z"
}
```

---

## ActivityLog

**Collection Name:** `activitylogs`  
**Model Name:** `ActivityLog`

Logs user activities and events for analytics and tracking.

### Fields

| Field | Type | Required | Default | Description |
|-------|------|----------|---------|-------------|
| `_id` | ObjectId | Auto | - | Primary key |
| `userId` | ObjectId | ✅ Yes | - | Reference to `User` |
| `eventType` | String | ✅ Yes | - | Event type (e.g., "login", "resource_completed") |
| `details` | Object | No | - | Flexible JSON object for event-specific data |
| `createdAt` | Date | Auto | - | Timestamp of creation |
| `updatedAt` | Date | No | - | Not used (only createdAt) |

### Constraints

- `eventType` is required (e.g., "login", "resource_completed", "enrollment_started")

### Relationships

- Belongs to: `User` (via `userId`)

### Indexes

- Index on `{ userId: 1, createdAt: -1 }` for user activity queries
- Index on `{ eventType: 1, createdAt: -1 }` for event type queries

### Example Document

```json
{
  "_id": "507f1f77bcf86cd799439017",
  "userId": "507f1f77bcf86cd799439011",
  "eventType": "resource_completed",
  "details": {
    "resourceId": "507f1f77bcf86cd799439014",
    "moduleId": "507f1f77bcf86cd799439013",
    "skillPathId": "507f1f77bcf86cd799439012"
  },
  "createdAt": "2024-01-15T11:00:00.000Z"
}
```

---

## Menu

**Collection Name:** `menus`  
**Model Name:** `Menu`

Stores navigation menu items for the application (typically used in admin panels).

### Fields

| Field | Type | Required | Default | Description |
|-------|------|----------|---------|-------------|
| `_id` | ObjectId | Auto | - | Primary key |
| `title` | String | ✅ Yes | - | Menu item title (e.g., "Dashboard", "Skills") |
| `path` | String | ✅ Yes | - | Route path (e.g., "/dashboard", "/skills") |
| `icon` | String | No | - | Optional icon name for UI |
| `parentId` | ObjectId | No | `null` | Reference to parent `Menu` (for sub-menus) |
| `displayOrder` | Number | No | `1` | Order for display/sorting |
| `isActive` | Boolean | No | `true` | Whether menu item is active |
| `createdAt` | Date | Auto | - | Timestamp of creation |
| `updatedAt` | Date | Auto | - | Timestamp of last update |

### Constraints

- `parentId` can reference another `Menu` for hierarchical menus

### Relationships

- Self-referential: Can have parent menu (via `parentId`)

### Indexes

- Compound index on `{ parentId: 1, displayOrder: 1 }` for efficient sorting

### Example Document

```json
{
  "_id": "507f1f77bcf86cd799439018",
  "title": "Skills",
  "path": "/skills",
  "icon": "book",
  "parentId": null,
  "displayOrder": 2,
  "isActive": true,
  "createdAt": "2024-01-15T10:30:00.000Z",
  "updatedAt": "2024-01-15T10:30:00.000Z"
}
```

---

## Relationships Diagram

```
User
 ├── UserSkillEnrollment (userId)
 ├── UserResourceStatus (userId)
 └── ActivityLog (userId)

SkillPath
 ├── Module (skillPathId)
 └── UserSkillEnrollment (skillPathId)

Module
 └── Resource (moduleId)

Resource
 └── UserResourceStatus (resourceId)

Menu
 └── Menu (parentId) [self-referential]
```

### Relationship Summary

- **User** → **UserSkillEnrollment** (one-to-many)
- **User** → **UserResourceStatus** (one-to-many)
- **User** → **ActivityLog** (one-to-many)
- **SkillPath** → **Module** (one-to-many)
- **SkillPath** → **UserSkillEnrollment** (one-to-many)
- **Module** → **Resource** (one-to-many)
- **Resource** → **UserResourceStatus** (one-to-many)
- **Menu** → **Menu** (self-referential, one-to-many for sub-menus)

---

## Indexes Summary

### Unique Indexes

1. **User**
   - `email` (unique)

2. **SkillPath**
   - `slug` (unique)

3. **UserSkillEnrollment**
   - `{ userId: 1, skillPathId: 1 }` (unique compound)

4. **UserResourceStatus**
   - `{ userId: 1, resourceId: 1 }` (unique compound)

### Performance Indexes

1. **Module**
   - `{ skillPathId: 1, displayOrder: 1 }` (compound)

2. **Resource**
   - `{ moduleId: 1, displayOrder: 1 }` (compound)

3. **ActivityLog**
   - `{ userId: 1, createdAt: -1 }` (compound, descending)
   - `{ eventType: 1, createdAt: -1 }` (compound, descending)

4. **Menu**
   - `{ parentId: 1, displayOrder: 1 }` (compound)

---

## Data Flow Example

### User Enrolls in Skill Path

1. User creates account → **User** document created
2. User enrolls in skill path → **UserSkillEnrollment** document created
3. User starts module → **ActivityLog** entry created
4. User completes resource → **UserResourceStatus** document created/updated
5. Progress calculated → **UserSkillEnrollment.progressPercent** updated

### Query Examples

**Get all modules for a skill path:**
```javascript
Module.find({ skillPathId: skillPathId }).sort({ displayOrder: 1 })
```

**Get user's active enrollments:**
```javascript
UserSkillEnrollment.find({ userId: userId, status: 'active' })
  .populate('skillPathId')
```

**Get user's completed resources:**
```javascript
UserResourceStatus.find({ userId: userId, status: 'completed' })
  .populate('resourceId')
```

**Get user activity logs:**
```javascript
ActivityLog.find({ userId: userId })
  .sort({ createdAt: -1 })
  .limit(50)
```

---

## Notes

- All models use Mongoose with automatic `timestamps: true` (except ActivityLog which only tracks `createdAt`)
- All ObjectId references use Mongoose population for efficient queries
- Progress calculations should be done at the application level based on resource completion
- Soft deletes are implemented using `isActive` flags where applicable
- Unique constraints prevent duplicate enrollments and resource statuses

---

**Last Updated:** 2024-01-15  
**Database:** MongoDB  
**ORM:** Mongoose

