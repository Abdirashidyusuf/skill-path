# Postman Collection for Skill Paths

## Quick Start

### Option 1: Import Collection (Recommended)
1. Open Postman
2. Click **Import** button (top left)
3. Select the file: `postman_skill_paths_collection.json`
4. All 6 requests will be imported automatically
5. Run them one by one or use Collection Runner

### Option 2: Manual Setup

For each skill path, create a new POST request:

**Method:** `POST`  
**URL:** `http://localhost:5000/api/skill-paths`  
**Headers:**
- Key: `Content-Type`
- Value: `application/json`

**Body (raw JSON):**

#### 1. Backend
```json
{
  "name": "Backend",
  "slug": "backend",
  "description": "Manage server-side logic and data",
  "iconName": "backend",
  "isActive": true
}
```

#### 2. Database Administrator
```json
{
  "name": "Database Administrator",
  "slug": "database-administrator",
  "description": "Administer and optimize databases",
  "iconName": "database_administrator",
  "isActive": true
}
```

#### 3. Frontend
```json
{
  "name": "Frontend",
  "slug": "frontend",
  "description": "Craft interactive user interfaces",
  "iconName": "frontend",
  "isActive": true
}
```

#### 4. Full Stack
```json
{
  "name": "Full Stack",
  "slug": "full-stack",
  "description": "Master both frontend and backend",
  "iconName": "fullstack",
  "isActive": true
}
```

#### 5. Multimedia
```json
{
  "name": "Multimedia",
  "slug": "multimedia",
  "description": "Create and edit digital content",
  "iconName": "multimedia",
  "isActive": true
}
```

#### 6. Networking
```json
{
  "name": "Networking",
  "slug": "networking",
  "description": "Design and manage network systems",
  "iconName": "networking",
  "isActive": true
}
```

## Using Collection Runner (Bulk Insert)

1. Import the collection
2. Click on the collection name
3. Click **Run** button
4. Select all 6 requests
5. Click **Run Skill Paths - Insert 6 Skills**
6. All requests will execute sequentially

## Expected Response

Success response (201 Created):
```json
{
  "data": {
    "_id": "...",
    "name": "Backend",
    "slug": "backend",
    "description": "Manage server-side logic and data",
    "iconName": "backend",
    "isActive": true,
    "createdAt": "...",
    "updatedAt": "..."
  }
}
```

## Prerequisites

- ✅ MongoDB database is running
- ✅ Backend server is running on port 5000
- ✅ API endpoint is accessible at `http://localhost:5000/api/skill-paths`

## Troubleshooting

**Error: Connection refused**
- Make sure the backend server is running
- Check if port 5000 is correct

**Error: Duplicate slug**
- A skill path with that slug already exists
- Either delete the existing one or use a different slug

**Error: Validation failed**
- Check that all required fields (name, slug) are present
- Ensure JSON format is correct







