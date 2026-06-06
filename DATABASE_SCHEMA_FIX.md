# Database Schema Fix Guide

## Problem Summary

The Flutter app shows "No modules available" even though data exists in the database. This is because:

1. **Module documents are missing the `skillPathId` field** - This field is required to link modules to skill paths
2. **Module documents have incorrect structure** - They contain Resource fields (`resourceType`, `url`, `estimatedMinutes`) instead of Module fields
3. **SkillPath document structure mismatch** - Uses `title` instead of `name` and `slug`

## Correct Database Schema

### SkillPath Document Structure

```json
{
  "_id": "6934143d08d1d81a67edd98f",
  "name": "HTML",  // NOT "title"
  "slug": "html",  // URL-friendly identifier (required)
  "description": "Learn the structure of web pages using HTML elements and semantics",
  "iconName": "html",  // Optional
  "isActive": true,  // Optional, defaults to true
  "createdAt": "2024-01-01T00:00:00.000Z",
  "updatedAt": "2024-01-01T00:00:00.000Z"
}
```

### Module Document Structure

```json
{
  "_id": "6951383000c65bb522855428",
  "skillPathId": "6934143d08d1d81a67edd98f",  // REQUIRED: ObjectId reference to SkillPath
  "title": "HTML Documentation (W3schools)",
  "description": "Official HTML documentation covering structure, elements, and best practices",
  "displayOrder": 1,  // Optional, defaults to 1
  "createdAt": "2024-01-01T00:00:00.000Z",
  "updatedAt": "2024-01-01T00:00:00.000Z"
}
```

**Important**: Modules should NOT have:
- `resourceType` (this is a Resource field)
- `url` (this is a Resource field)
- `estimatedMinutes` (this is a Resource field)
- `moduleId` (use `_id` instead)

### Resource Document Structure

```json
{
  "_id": "6951383000c65bb522855429",
  "moduleId": "6951383000c65bb522855428",  // ObjectId reference to Module
  "title": "HTML Documentation (W3schools)",
  "description": "Official HTML documentation covering structure, elements, and best practices",
  "resourceType": "documentation",  // 'documentation', 'video', 'article', 'other'
  "url": "https://www.w3schools.com/html/default.asp",
  "displayOrder": 1,
  "estimatedMinutes": 120,
  "status": "not_started",  // 'not_started', 'in_progress', 'completed'
  "isBookmarked": false,
  "createdAt": "2024-01-01T00:00:00.000Z",
  "updatedAt": "2024-01-01T00:00:00.000Z"
}
```

## How to Fix Your Database

### Option 1: Update Existing Documents (Recommended)

1. **Fix SkillPath document:**
   ```javascript
   db.skillpaths.updateOne(
     { _id: ObjectId("6934143d08d1d81a67edd98f") },
     { 
       $set: { 
         name: "HTML",  // Change from "title" to "name"
         slug: "html"   // Add slug field
       }
     }
   )
   ```

2. **Fix Module documents - Add skillPathId:**
   ```javascript
   // For each module, add the skillPathId field
   db.modules.updateOne(
     { _id: ObjectId("6951383000c65bb522855428") },
     { 
       $set: { 
         skillPathId: ObjectId("6934143d08d1d81a67edd98f")
       }
     }
   )
   ```

3. **Move Resource fields to Resource documents:**
   - If your current "modules" are actually resources, create Resource documents
   - Remove `resourceType`, `url`, `estimatedMinutes` from Module documents

### Option 2: Recreate Documents with Correct Schema

1. Delete existing incorrect documents
2. Use the API endpoints to create new documents with correct structure:

**Create SkillPath:**
```bash
POST /api/skill-paths
{
  "name": "HTML",
  "slug": "html",
  "description": "Learn the structure of web pages using HTML elements and semantics"
}
```

**Create Module:**
```bash
POST /api/modules
{
  "skillPathId": "6934143d08d1d81a67edd98f",
  "title": "HTML Documentation (W3schools)",
  "description": "Official HTML documentation covering structure, elements, and best practices",
  "displayOrder": 1
}
```

**Create Resource:**
```bash
POST /api/resources
{
  "moduleId": "6951383000c65bb522855428",
  "title": "HTML Documentation (W3schools)",
  "description": "Official HTML documentation covering structure, elements, and best practices",
  "resourceType": "documentation",
  "url": "https://www.w3schools.com/html/default.asp",
  "displayOrder": 1,
  "estimatedMinutes": 120
}
```

## Verification Steps

1. **Check SkillPath exists:**
   ```bash
   GET /api/skill-paths
   ```
   Should return your skill path with `name` and `slug` fields.

2. **Check Modules are linked:**
   ```bash
   GET /api/modules?skillPathId=6934143d08d1d81a67edd98f
   ```
   Should return modules with `skillPathId` field matching the skill path ID.

3. **Check Flutter app:**
   - Open the skill detail view
   - Check console logs for debug messages
   - Modules should now appear in the UI

## Flutter Code Changes Made

1. **Module Model (`module.dart`):**
   - Now handles `skillPathId` as string or object
   - Handles `id`, `_id`, or `moduleId` field variations
   - Better error handling

2. **Module Data Source (`module_remote_data_source.dart`):**
   - Added comprehensive logging
   - Better error messages for debugging

3. **Skill Detail View (`skill_detail_view.dart`):**
   - Added detailed debug logging
   - Better error messages

## Debugging Tips

1. **Check Flutter console logs:**
   - Look for messages starting with 🔍, 📦, ✅, ❌, ⚠️
   - These indicate API calls, responses, and errors

2. **Check API response:**
   - Use browser DevTools or Postman to test:
   - `GET /api/modules?skillPathId=YOUR_SKILL_PATH_ID`
   - Verify the response contains modules with `skillPathId` field

3. **Verify ObjectId format:**
   - MongoDB ObjectIds are 24-character hex strings
   - Ensure skillPathId in modules matches the SkillPath `_id` exactly

## Common Issues

1. **"No modules available" even after fix:**
   - Check if `skillPathId` in modules matches SkillPath `_id` exactly
   - Verify API is returning data (check network tab)
   - Check Flutter console for error messages

2. **Modules appear but resources don't:**
   - Verify Resource documents have `moduleId` field
   - Ensure `moduleId` in resources matches Module `_id`

3. **SkillPath name not showing:**
   - Verify SkillPath has `name` field (not `title`)
   - Check if SkillPath is being populated in API response

