# Adithya Security — Agent Mobile API Specification


API contract for the Agent mobile application (Flutter). All endpoints are under the `/api/v1/agent` prefix.


---


## Base URL


```
{APP_URL}/api/v1/agent
```


**Examples:**
- Local (XAMPP): `http://192.168.x.x/Adithya-Security-Services/public/api/v1/agent`
- Android emulator → host machine: `http://10.0.2.2/Adithya-Security-Services/public/api/v1/agent`
- Production: `https://prodemo.in/adithya/api/v1/agent`


**Headers (all requests):**
```
Content-Type: application/json
Accept: application/json
```


**Headers (protected routes):**
```
Authorization: Bearer {token}
```


---


## Endpoint Summary


| # | Method | Endpoint | Auth | Description |
|---|--------|----------|------|-------------|
| 1 | `POST` | `/login` | No | Agent login → returns token |
| 2 | `GET` | `/app-update` | No | App version / force-update config |
| 3 | `POST` | `/logout` | Yes | Revoke current token |
| 4 | `GET` | `/dashboard` | Yes | Agent dashboard stats for today |
| 5 | `GET` | `/employees` | Yes | List assigned active employees |
| 6 | `GET` | `/employees/{id}` | Yes | Employee detail + last 30 days attendance |
| 7 | `POST` | `/employees/{id}/attendance` | Yes | Mark Present/Absent (with shift) |
| 8 | `PUT` | `/employees/{id}/attendance/{date}` | Yes | Update attendance for a date |
| 9 | `GET` | `/tickets` | Yes | List own support tickets |
| 10 | `POST` | `/tickets` | Yes | Create a support ticket |
| 11 | `GET` | `/tickets/{id}` | Yes | Ticket detail + message thread |
| 12 | `POST` | `/tickets/{id}/messages` | Yes | Reply on an open ticket |


> **Removed (do not call):** overtime / extra-hours endpoints. Salary is **shift-based** only (`day` / `night` / `both`).


---


## 1. Login


**`POST /api/v1/agent/login`**


### Request Body


```json
{
  "mobile": "9876543210",
  "password": "secret123"
}
```


| Field | Type | Required | Notes |
|-------|------|----------|-------|
| `mobile` | string | Yes | Agent mobile number (unique) |
| `password` | string | Yes | Plain text password |


### Success Response `200`


```json
{
  "success": true,
  "message": "Login successful.",
  "token": "1|xxxxxxxxxxxxxxxx",
  "agent": {
    "id": 1,
    "name": "Ravi Kumar",
    "mobile": "9876543210",
    "email": "ravi@example.com"
  }
}
```


### Error Responses


| Status | Condition |
|--------|-----------|
| `401` | Invalid mobile number or password |
| `403` | Agent account is deactivated |
| `422` | Validation failed (missing fields) |


**Notes:**
- Previous tokens are revoked on login (single active session per agent).
- Store `token` securely (e.g. `flutter_secure_storage`).
- Send token as `Authorization: Bearer {token}` on all protected routes.


---


## 2. App Update Check


**`GET /api/v1/agent/app-update`**


Public endpoint (no auth). Returns the current force-update / store-link config managed from Admin → App Update.


### Query Parameters


| Param | Type | Required | Notes |
|-------|------|----------|-------|
| `platform` | string | No | `android` or `ios` — filters `applies_to_platform` and preferred `store_url` |


### Example


```
GET /api/v1/agent/app-update?platform=android
```


### Success Response `200`


```json
{
  "success": true,
  "data": {
    "image": "/storage/app-updates/banner.jpg",
    "title": "New version available",
    "description": "Please update for the latest attendance and shift features.",
    "version": "1.2.0",
    "force_update": false,
    "update_to": "both",
    "applies_to_platform": true,
    "store_url": "https://play.google.com/store/apps/details?id=com.example",
    "android_link": "https://play.google.com/store/apps/details?id=com.example",
    "ios_link": "https://apps.apple.com/app/id000000",
    "submit_text": "Update Now",
    "ignore_text": "Later"
  }
}
```


| Field | Type | Notes |
|-------|------|-------|
| `image` | string \| null | Relative path; prefix with server base URL (same as `photo_url`) |
| `title` | string | Dialog title |
| `description` | string | Dialog body text |
| `version` | string | Latest version from admin — compare with the app build version |
| `force_update` | boolean | If `true`, hide/disable ignore and block the app until update |
| `update_to` | string | `android`, `ios`, or `both` |
| `applies_to_platform` | boolean | Whether this update applies to the requested `platform` |
| `store_url` | string \| null | Preferred store link for the requested platform (Android link if no platform; else iOS if Android empty) |
| `android_link` | string \| null | Android store / market URI |
| `ios_link` | string \| null | iOS App Store URL |
| `submit_text` | string | Primary button label (e.g. Update Now) |
| `ignore_text` | string | Secondary button label (e.g. Later) |


**Client tip:** Call on app launch. Show the dialog when the app version is below `data.version` and `applies_to_platform` is true. If `force_update` is also true, use a non-dismissible dialog and open `store_url` on submit.


---


## 3. Logout


**`POST /api/v1/agent/logout`**


### Headers


```
Authorization: Bearer {token}
```


### Success Response `200`


```json
{
  "success": true,
  "message": "Logged out successfully."
}
```


---


## 4. Dashboard


**`GET /api/v1/agent/dashboard`**


Returns today's operational snapshot for the authenticated agent (scoped to their assigned employees only).


### Success Response `200`


```json
{
  "success": true,
  "data": {
    "date": "2026-08-04",
    "agent": {
      "id": 1,
      "name": "Agent One",
      "mobile": "9000000001",
      "email": "agent1@example.com"
    },
    "stats": {
      "total_employees": 10,
      "present_today": 7,
      "absent_today": 1,
      "not_marked_today": 2,
      "attendance_coverage_percent": 80.0
    },
    "company_summary": [
      {
        "company_id": 7,
        "company_name": "Acme Security",
        "total_employees": 4,
        "present": 3,
        "absent": 0,
        "not_marked": 1
      }
    ],
    "employees_today": [
      {
        "id": 12,
        "name": "Suresh",
        "company_id": 7,
        "company_name": "Acme Security",
        "photo_url": "/storage/employees/photos/xxx.jpg",
        "today_status": "present",
        "shift": "day"
      },
      {
        "id": 13,
        "name": "Ramesh",
        "company_id": 8,
        "company_name": "North Gate Co",
        "photo_url": null,
        "today_status": null,
        "shift": null
      }
    ]
  }
}
```


| Field | Type | Notes |
|-------|------|-------|
| `date` | string | Today's date (`Y-m-d`) |
| `stats.total_employees` | integer | Active employees assigned to this agent |
| `stats.present_today` | integer | Marked Present today |
| `stats.absent_today` | integer | Marked Absent today |
| `stats.not_marked_today` | integer | Not yet marked today |
| `stats.attendance_coverage_percent` | float | `(present + absent) / total * 100` |
| `company_summary` | array | Attendance breakdown by company |
| `company_summary[].company_id` | integer | Company ID |
| `company_summary[].company_name` | string | Company display name |
| `company_summary[].total_employees` | integer | Employees for this company |
| `company_summary[].present` | integer | Present today |
| `company_summary[].absent` | integer | Absent today |
| `company_summary[].not_marked` | integer | Not marked today |
| `employees_today` | array | All assigned employees with today's status |
| `employees_today[].company_id` | integer | Company ID |
| `employees_today[].company_name` | string | Company display name |
| `employees_today[].today_status` | string \| null | `present`, `absent`, or `null` if not marked |
| `employees_today[].shift` | string \| null | `day`, `night`, `both` when present; `null` when absent or not marked |


### Error Responses


| Status | Condition |
|--------|-----------|
| `401` | Missing/invalid token |
| `403` | Agent inactive |


---


## 5. List Assigned Employees


**`GET /api/v1/agent/employees`**


Returns only **active** employees assigned to the authenticated agent.


### Success Response `200`


```json
{
  "success": true,
  "data": [
    {
      "id": 12,
      "name": "Suresh",
      "mobile": "9000000001",
      "company_id": 7,
      "company_name": "Acme Security",
      "daily_salary": 500.0,
      "photo_url": "/storage/employees/photos/xxx.jpg",
      "attendance": [
        { "date": "2026-08-04", "status": "present", "shift": "day" }
      ]
    }
  ]
}
```


| Field | Type | Notes |
|-------|------|-------|
| `id` | integer | Employee ID (use in URL paths) |
| `name` | string | Full name |
| `mobile` | string | Contact number |
| `company_id` | integer | Company ID |
| `company_name` | string | Company display name |
| `daily_salary` | float | Pay **per shift** in INR (`both` = 2×) |
| `photo_url` | string \| null | Relative path; prefix with server base URL |
| `attendance` | array | Today's attendance only (empty if not marked) |
| `attendance[].date` | string | `Y-m-d` format |
| `attendance[].status` | string | `present` or `absent` |
| `attendance[].shift` | string \| null | `day`, `night`, or `both` when present; `null` when absent |


---


## 6. Employee Detail


**`GET /api/v1/agent/employees/{id}`**


### Success Response `200`


```json
{
  "success": true,
  "data": {
    "id": 12,
    "name": "Suresh",
    "mobile": "9000000001",
    "company_id": 7,
    "company_name": "Acme Security",
    "daily_salary": 500.0,
    "photo_url": "/storage/employees/photos/xxx.jpg",
    "address": "Bangalore",
    "attendance": [
      { "date": "2026-07-29", "status": "present", "shift": "day" },
      { "date": "2026-07-28", "status": "absent", "shift": null }
    ]
  }
}
```


| Field | Type | Notes |
|-------|------|-------|
| `company_id` | integer | Company ID |
| `company_name` | string | Company display name |
| `attendance` | array | Last 30 days, newest first |
| `attendance[].date` | string | `Y-m-d` format |
| `attendance[].status` | string | `present` or `absent` |
| `attendance[].shift` | string \| null | `day`, `night`, or `both` when present; `null` when absent |


### Error Response `404`


```json
{
  "success": false,
  "message": "Employee not found."
}
```


Returned when employee is not assigned to this agent, is inactive, or does not exist.


---


## 7. Mark Attendance


**`POST /api/v1/agent/employees/{id}/attendance`**


Creates or updates attendance for the given date (upsert).


### Request Body


```json
{
  "date": "2026-07-29",
  "status": "present",
  "shift": "day"
}
```


| Field | Type | Required | Rules |
|-------|------|----------|-------|
| `date` | string | Yes | Format: `Y-m-d` (e.g. `2026-07-29`) |
| `status` | string | Yes | `present` or `absent` |
| `shift` | string | When `status` is `present` | `day`, `night`, or `both`; omit or set `null` when absent |


### Success Response `200`


```json
{
  "success": true,
  "message": "Attendance marked successfully.",
  "data": {
    "date": "2026-07-29",
    "status": "present",
    "shift": "day"
  }
}
```


### Error Responses


| Status | Message / Condition |
|--------|-------------------|
| `404` | Employee not found (not assigned or inactive) — see detailed body below |
| `422` | `shift` is required when status is `present` |
| `422` | Cannot mark attendance for a future date |
| `422` | Attendance can only be marked for today and up to {N} past day(s) |
| `422` | The salary period for this date is already finalized |
| `500` | Failed to mark attendance |


**404 detail examples:**


```json
{
  "success": false,
  "message": "Employee not found. This employee is not assigned to your account.",
  "errors": {
    "employee_id": 13,
    "employee_agent_id": 2,
    "authenticated_agent_id": 1,
    "reason": "not_assigned"
  }
}
```


```json
{
  "success": false,
  "message": "Employee not found. This employee account is inactive.",
  "errors": {
    "employee_id": 13,
    "reason": "inactive"
  }
}
```


---


## 8. Update Attendance


**`PUT /api/v1/agent/employees/{id}/attendance/{date}`**


### Path Parameters


| Parameter | Format | Example |
|-----------|--------|---------|
| `id` | integer | `12` |
| `date` | `Y-m-d` | `2026-07-28` |


### Request Body


```json
{
  "status": "present",
  "shift": "both"
}
```


| Field | Type | Required | Rules |
|-------|------|----------|-------|
| `status` | string | Yes | `present` or `absent` |
| `shift` | string | When `status` is `present` | `day`, `night`, or `both`; cleared automatically when changed to absent |


### Success Response `200`


```json
{
  "success": true,
  "message": "Attendance updated.",
  "data": {
    "date": "2026-07-28",
    "status": "present",
    "shift": "both"
  }
}
```


### Error Responses


| Status | Condition |
|--------|-----------|
| `404` | Employee not found / inactive / not assigned, or no attendance record for this date |
| `422` | `shift` is required when status is `present` |
| `422` | Date outside allowed backdate window |
| `422` | Salary period finalized |


---


## 9. List Support Tickets


**`GET /api/v1/agent/tickets`**


Returns tickets created by the authenticated agent (newest activity first).


### Success Response `200`


```json
{
  "success": true,
  "data": [
    {
      "id": 3,
      "subject": "Attendance not syncing",
      "status": "open",
      "closed_at": null,
      "created_at": "2026-08-04T10:00:00+05:30",
      "updated_at": "2026-08-04T11:20:00+05:30",
      "latest_message": {
        "body": "Please check Gate A records…",
        "sender_type": "admin",
        "created_at": "2026-08-04T11:20:00+05:30"
      }
    }
  ]
}
```


| Field | Type | Notes |
|-------|------|-------|
| `status` | string | `open` or `closed` |
| `latest_message` | object \| null | Truncated preview of the newest message |
| `latest_message.sender_type` | string | `agent` or `admin` |


---


## 10. Create Support Ticket


**`POST /api/v1/agent/tickets`**


### Request Body


```json
{
  "subject": "Attendance not syncing",
  "message": "Gate A records are not updating after marking Present."
}
```


| Field | Type | Required | Rules |
|-------|------|----------|-------|
| `subject` | string | Yes | Max 200 characters |
| `message` | string | Yes | Max 5000 characters (first message in the thread) |


### Success Response `201`


```json
{
  "success": true,
  "message": "Support ticket created.",
  "data": {
    "id": 3,
    "subject": "Attendance not syncing",
    "status": "open",
    "closed_at": null,
    "created_at": "2026-08-04T10:00:00+05:30",
    "updated_at": "2026-08-04T10:00:00+05:30",
    "messages": [
      {
        "id": 1,
        "body": "Gate A records are not updating after marking Present.",
        "sender_type": "agent",
        "sender_name": "Agent One",
        "created_at": "2026-08-04T10:00:00+05:30"
      }
    ]
  }
}
```


---


## 11. Get Support Ticket Detail


**`GET /api/v1/agent/tickets/{id}`**


Returns full ticket + message thread. Only the owning agent can access it.


### Success Response `200`


```json
{
  "success": true,
  "data": {
    "id": 3,
    "subject": "Attendance not syncing",
    "status": "open",
    "closed_at": null,
    "created_at": "2026-08-04T10:00:00+05:30",
    "updated_at": "2026-08-04T11:20:00+05:30",
    "messages": [
      {
        "id": 1,
        "body": "Gate A records are not updating.",
        "sender_type": "agent",
        "sender_name": "Agent One",
        "created_at": "2026-08-04T10:00:00+05:30"
      },
      {
        "id": 2,
        "body": "We are checking — please retry in 10 minutes.",
        "sender_type": "admin",
        "sender_name": "Admin",
        "created_at": "2026-08-04T11:20:00+05:30"
      }
    ]
  }
}
```


### Error Response `404`


```json
{
  "success": false,
  "message": "Ticket not found. This ticket does not belong to your account.",
  "errors": {
    "ticket_id": 1,
    "ticket_agent_id": 2,
    "authenticated_agent_id": 1,
    "reason": "not_assigned"
  }
}
```


Also returned as plain `"Ticket not found."` when the ticket id does not exist.


---


## 12. Reply to Support Ticket


**`POST /api/v1/agent/tickets/{id}/messages`**


### Request Body


```json
{
  "message": "Still not working after retry."
}
```


| Field | Type | Required | Rules |
|-------|------|----------|-------|
| `message` | string | Yes | Max 5000 characters |


### Success Response `200`


```json
{
  "success": true,
  "message": "Reply sent.",
  "data": {
    "ticket": { "...full ticket detail..." },
    "message": {
      "id": 3,
      "body": "Still not working after retry.",
      "sender_type": "agent",
      "sender_name": "Agent One",
      "created_at": "2026-08-04T12:00:00+05:30"
    }
  }
}
```


### Error Responses


| Status | Condition |
|--------|-----------|
| `404` | Ticket not found / not owned by this agent |
| `422` | Ticket is closed — replies blocked |
| `422` | Validation failed |


---


## Error Handling


### HTTP Status Codes


| Status | Meaning | Mobile App Action |
|--------|---------|-------------------|
| `200` / `201` | Success | Process response |
| `401` | Unauthenticated / invalid credentials | Clear token, redirect to login |
| `403` | Agent account inactive | Show "contact admin" message, block app |
| `404` | Resource not found / not owned by agent | Show not-found message (check `errors.reason` when present) |
| `422` | Validation or business rule failure | Display `message` from response |
| `500` | Server error | Show generic error, allow retry |


### Response Shapes


**Business rule failure:**
```json
{
  "success": false,
  "message": "Cannot mark attendance for a future date."
}
```


**Laravel validation failure:**
```json
{
  "message": "The date field is required.",
  "errors": {
    "date": ["The date field is required."]
  }
}
```


---


## Business Rules


Enforced server-side; the mobile app should mirror these in the UI where possible.


| # | Rule |
|---|------|
| 1 | Agent can only access employees **assigned to them** |
| 2 | Only **active** employees are returned |
| 3 | **No future dates** for attendance |
| 4 | **Backdate limit** applies (admin setting `attendance_backdate_limit_days`, default: **2 days**) |
| 5 | **Deactivated agent** receives `403` on all protected routes |
| 6 | No create/update when the **salary period is finalized** |
| 7 | One attendance record per employee per day (upsert on duplicate date) |
| 8 | **`shift` is required** when marking **`present`**: `day`, `night`, or `both` (absent → `shift = null`) |
| 9 | Salary is **shift-based**: `day`/`night` = `1 × daily_salary`; `both` = `2 × daily_salary` |
| 10 | **No overtime / extra hours** — those APIs no longer exist |
| 11 | Login revokes previous tokens (single session per agent) |
| 12 | Agent can only access **their own** support tickets |
| 13 | Support ticket replies are blocked when status is **`closed`** (admin closes only) |
| 14 | Call **`GET /app-update`** on launch; respect `force_update` when `applies_to_platform` is true |


---


## Recommended Client Flow


```
App Launch
  └─ GET /app-update?platform=android|ios
       ├─ force_update + applies → Update screen (block app)
       └─ else → Token in secure storage?
            ├─ Yes → GET /dashboard (or /employees)
            └─ No  → Login Screen


Login Screen
  └─ POST /login → store token + agent info
       └─ Navigate to Dashboard / Employee List


Employee List
  └─ GET /employees
       └─ Tap employee → Employee Detail


Employee Detail
  └─ GET /employees/{id}
       └─ Mark Attendance → POST /employees/{id}/attendance
            (require shift when status = present)


Support Tickets
  └─ GET /tickets → list
       ├─ Create → POST /tickets
       └─ Open ticket → GET /tickets/{id}
            └─ Reply (if open) → POST /tickets/{id}/messages


Logout
  └─ POST /logout → clear token → Login Screen
```


---


## Flutter Integration Notes


- Base URL config: `mobile/lib/config/api_config.dart`
- HTTP client with auth interceptor: `mobile/lib/services/api_service.dart`
- Token storage: `mobile/lib/services/auth_service.dart`
- On `401` from any protected route, clear token and navigate to login.


**Photo / image URLs:** relative paths (e.g. `/storage/...`). Build the full URL as:


```
{APP_URL_WITHOUT_API_SUFFIX}{photo_url}
```


Example: `http://192.168.1.5/Adithya-Security-Services/public/storage/employees/photos/abc.jpg`


---


## Seeded Agent Credentials


These accounts are created by `database/seeders/AgentSeeder.php` when you run `php artisan db:seed`.


| Name | Mobile | Password | Status |
|------|--------|----------|--------|
| Agent One | `9000000001` | `agent@123` | Active |
| Agent Two | `9000000002` | `agent@123` | Active |
| Agent Three | `9000000003` | `agent@123` | Active |


**Seed command:**
```bash
php artisan db:seed --class=AgentSeeder
```


---


## Quick cURL Samples


**Login:**
```bash
curl -X POST http://localhost/Adithya-Security-Services/public/api/v1/agent/login \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d '{"mobile":"9000000001","password":"agent@123"}'
```


**App update:**
```bash
curl "http://localhost/Adithya-Security-Services/public/api/v1/agent/app-update?platform=android" \
  -H "Accept: application/json"
```


**List employees:**
```bash
curl http://localhost/Adithya-Security-Services/public/api/v1/agent/employees \
  -H "Authorization: Bearer 1|your-token-here" \
  -H "Accept: application/json"
```


**Mark attendance:**
```bash
curl -X POST http://localhost/Adithya-Security-Services/public/api/v1/agent/employees/1/attendance \
  -H "Authorization: Bearer 1|your-token-here" \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d '{"date":"2026-07-29","status":"present","shift":"day"}'
```


---


## Changelog


| Date | Version | Notes |
|------|---------|-------|
| 2026-07-29 | v1.0 | Initial API spec |
| 2026-08-04 | v1.1 | Added `GET /dashboard` |
| 2026-08-04 | v1.2 | Added support tickets |
| 2026-08-06 | v1.3 | Attendance **shift** (`day` / `night` / `both`) required when Present |
| 2026-08-10 | v1.4 | Removed overtime / extra hours; salary is shift-based only |
| 2026-08-10 | v1.5 | Added public `GET /app-update`; docs synced to live routes (12 endpoints); clarified assignment 404 payloads |
| 2026-09-21 | v1.6 | Replaced `work_location` with `company_id` / `company_name`; dashboard `location_summary` → `company_summary` |



