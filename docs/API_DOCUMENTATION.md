# Sai Securities — Agent Mobile API Specification


API contract for the Agent mobile application (Flutter). All endpoints are under the `/api/v1/agent` prefix.


---


## Base URL


```
{APP_URL}/api/v1/agent
```


**Examples:**
- Local (XAMPP): `http://192.168.x.x/Adithya-Security-Services/public/api/v1/agent`
- Android emulator → host machine: `http://10.0.2.2/Adithya-Security-Services/public/api/v1/agent`
- Production: `https://your-domain.com/api/v1/agent`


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
| 2 | `POST` | `/logout` | Yes | Revoke current token |
| 3 | `GET` | `/dashboard` | Yes | Agent dashboard stats for today |
| 4 | `GET` | `/employees` | Yes | List assigned active employees |
| 5 | `GET` | `/employees/{id}` | Yes | Employee detail + last 30 days attendance |
| 6 | `POST` | `/employees/{id}/attendance` | Yes | Mark Present/Absent |
| 7 | `PUT` | `/employees/{id}/attendance/{date}` | Yes | Update attendance for a date |
| 8 | `POST` | `/employees/{id}/overtime` | Yes | Log extra hours |
| 9 | `PUT` | `/employees/{id}/overtime/{date}` | Yes | Update extra hours |
| 10 | `GET` | `/tickets` | Yes | List own support tickets |
| 11 | `POST` | `/tickets` | Yes | Create a support ticket |
| 12 | `GET` | `/tickets/{id}` | Yes | Ticket detail + message thread |
| 13 | `POST` | `/tickets/{id}/messages` | Yes | Reply on an open ticket |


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


## 2. Logout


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


## 3. Dashboard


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
      "extra_hours_today": 4.5,
      "attendance_coverage_percent": 80.0
    },
    "location_summary": [
      {
        "work_location": "Gate A - Tech Park",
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
        "work_location": "Gate A - Tech Park",
        "photo_url": "/storage/employees/photos/xxx.jpg",
        "today_status": "present",
        "shift": "day"
      },
      {
        "id": 13,
        "name": "Ramesh",
        "work_location": "Gate B",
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
| `stats.extra_hours_today` | float | Total overtime hours logged today |
| `stats.attendance_coverage_percent` | float | `(present + absent) / total * 100` |
| `location_summary` | array | Attendance breakdown by work location |
| `employees_today` | array | All assigned employees with today's status |
| `employees_today[].today_status` | string \| null | `present`, `absent`, or `null` if not marked |
| `employees_today[].shift` | string \| null | `day`, `night`, `both` when present; `null` when absent or not marked |


### Error Responses


| Status | Condition |
|--------|-----------|
| `401` | Missing/invalid token |
| `403` | Agent inactive |


---


## 4. List Assigned Employees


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
      "work_location": "Gate A - Tech Park",
      "daily_salary": 500.0,
      "extra_hour_rate": 75.0,
      "photo_url": "/storage/employees/photos/xxx.jpg",
      "attendance": [
        { "date": "2026-08-04", "status": "present", "shift": "day", "extra_hours": 2.5 }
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
| `work_location` | string | Deployment site |
| `daily_salary` | float | Daily rate in INR |
| `extra_hour_rate` | float | Overtime rate per hour in INR |
| `photo_url` | string \| null | Relative path; prefix with server base URL |
| `attendance` | array | Today's attendance only (empty if not marked) |
| `attendance[].date` | string | `Y-m-d` format |
| `attendance[].status` | string | `present` or `absent` |
| `attendance[].shift` | string \| null | `day`, `night`, or `both` when present; `null` when absent |
| `attendance[].extra_hours` | float | Overtime hours logged for that date |


---


## 5. Employee Detail


**`GET /api/v1/agent/employees/{id}`**


### Success Response `200`


```json
{
  "success": true,
  "data": {
    "id": 12,
    "name": "Suresh",
    "mobile": "9000000001",
    "work_location": "Gate A - Tech Park",
    "daily_salary": 500.0,
    "extra_hour_rate": 75.0,
    "photo_url": "/storage/employees/photos/xxx.jpg",
    "address": "Bangalore",
    "attendance": [
      { "date": "2026-07-29", "status": "present", "shift": "day", "extra_hours": 2.5 },
      { "date": "2026-07-28", "status": "absent", "shift": null, "extra_hours": 0 }
    ]
  }
}
```


| Field | Type | Notes |
|-------|------|-------|
| `attendance` | array | Last 30 days, newest first |
| `attendance[].date` | string | `Y-m-d` format |
| `attendance[].status` | string | `present` or `absent` |
| `attendance[].shift` | string \| null | `day`, `night`, or `both` when present; `null` when absent |
| `attendance[].extra_hours` | float | Overtime hours logged for that date |


### Error Response `404`


```json
{
  "success": false,
  "message": "Employee not found."
}
```


Returned when employee is not assigned to this agent, is inactive, or does not exist.


---


## 6. Mark Attendance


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
| `404` | Employee not found (not assigned or inactive) |
| `422` | `shift` is required when status is `present` |
| `422` | Cannot mark attendance for a future date |
| `422` | Attendance can only be marked for today and up to {N} past day(s) |
| `422` | The salary period for this date is already finalized |
| `500` | Failed to mark attendance |


---


## 7. Update Attendance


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
| `404` | Employee not found, or no attendance record for this date |
| `422` | `shift` is required when status is `present` |
| `422` | Date outside allowed backdate window |
| `422` | Salary period finalized |


---


## 8. Log Overtime (Extra Hours)


**`POST /api/v1/agent/employees/{id}/overtime`**


Creates or updates overtime for the given date (upsert). **Requires employee to be marked Present on that date.**


### Request Body


```json
{
  "date": "2026-07-29",
  "hours": 2.5
}
```


| Field | Type | Required | Rules |
|-------|------|----------|-------|
| `date` | string | Yes | Format: `Y-m-d` |
| `hours` | number | Yes | Min `0.25`, max `24` |


### Success Response `200`


```json
{
  "success": true,
  "message": "Overtime logged successfully.",
  "data": {
    "date": "2026-07-29",
    "hours": 2.5
  }
}
```


### Error Responses


| Status | Message / Condition |
|--------|-------------------|
| `404` | Employee not found |
| `422` | Cannot log overtime for a future date |
| `422` | Overtime can only be logged for today and up to {N} past day(s) |
| `422` | Overtime can only be logged on days the employee is marked Present |
| `422` | The salary period for this date is already finalized |
| `500` | Failed to log overtime |


---


## 9. Update Overtime


**`PUT /api/v1/agent/employees/{id}/overtime/{date}`**


### Path Parameters


| Parameter | Format | Example |
|-----------|--------|---------|
| `id` | integer | `12` |
| `date` | `Y-m-d` | `2026-07-29` |


### Request Body


```json
{
  "hours": 3.0
}
```


### Success Response `200`


```json
{
  "success": true,
  "message": "Overtime updated.",
  "data": {
    "date": "2026-07-29",
    "hours": 3.0
  }
}
```


### Error Responses


| Status | Condition |
|--------|-----------|
| `404` | Employee not found, or no overtime entry for this date |
| `422` | Date outside allowed backdate window |
| `422` | Employee not Present on that date |


---


## 10. List Support Tickets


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
| `latest_message` | object \| null | Preview of the most recent message |
| `latest_message.sender_type` | string | `agent` or `admin` |


---


## 11. Create Support Ticket


**`POST /api/v1/agent/tickets`**


Creates a ticket and stores the first message in one step.


### Request Body


```json
{
  "subject": "Attendance not syncing",
  "message": "I marked present for Suresh but it is not showing."
}
```


| Field | Type | Required | Rules |
|-------|------|----------|-------|
| `subject` | string | Yes | Max 200 characters |
| `message` | string | Yes | Max 5000 characters |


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
        "body": "I marked present for Suresh but it is not showing.",
        "sender_type": "agent",
        "sender_name": "Agent One",
        "created_at": "2026-08-04T10:00:00+05:30"
      }
    ]
  }
}
```


---


## 12. Get Support Ticket Detail


**`GET /api/v1/agent/tickets/{id}`**


Returns the full message thread. Only the ticket owner can access it.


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
        "body": "I marked present for Suresh but it is not showing.",
        "sender_type": "agent",
        "sender_name": "Agent One",
        "created_at": "2026-08-04T10:00:00+05:30"
      },
      {
        "id": 2,
        "body": "Please check Gate A records and retry.",
        "sender_type": "admin",
        "sender_name": "Super Admin",
        "created_at": "2026-08-04T11:20:00+05:30"
      }
    ]
  }
}
```


### Error Responses


| Status | Condition |
|--------|-----------|
| `404` | Ticket not found or owned by another agent |


---


## 13. Reply to Support Ticket


**`POST /api/v1/agent/tickets/{id}/messages`**


Adds an agent reply. **Closed tickets cannot accept new messages.**


### Request Body


```json
{
  "message": "Retried and it is still missing."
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
    "ticket": { "...": "full ticket with messages" },
    "message": {
      "id": 3,
      "body": "Retried and it is still missing.",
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
| `404` | Ticket not found or owned by another agent |
| `422` | Ticket is closed |


---


## Authentication & Error Handling


### HTTP Status Codes


| Status | Meaning | Mobile App Action |
|--------|---------|-------------------|
| `200` | Success | Process response |
| `401` | Unauthenticated / invalid credentials | Clear token, redirect to login |
| `403` | Agent account inactive | Show "contact admin" message, block app |
| `404` | Resource not found / not owned by agent | Show not-found message |
| `422` | Validation or business rule failure | Display `message` from response |
| `500` | Server error | Show generic error, allow retry |


### Response Shapes


**Business rule failure:**
```json
{
  "success": false,
  "message": "Overtime can only be logged on days the employee is marked Present."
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
| 3 | **No future dates** for attendance or overtime |
| 4 | **Backdate limit** applies (admin setting `attendance_backdate_limit_days`, default: **2 days**) |
| 5 | Overtime only allowed when attendance status is **`present`** for that date |
| 6 | **Deactivated agent** receives `403` on all protected routes |
| 7 | No create/update when the **salary period is finalized** |
| 8 | One attendance record per employee per day (upsert on duplicate date) |
| 9 | **`shift` is required** when marking **`present`**: `day`, `night`, or `both` (absent records have `shift = null`) |
| 10 | **`both` shift** counts as two shift units for salary (`daily_salary × 2`) |
| 11 | One overtime record per employee per day (upsert on duplicate date) |
| 12 | Login revokes previous tokens (single session per agent) |
| 13 | Agent can only access **their own** support tickets |
| 14 | Support ticket replies are blocked when status is **`closed`** (admin closes only) |


---


## Recommended Client Flow


```
App Launch
  └─ Token in secure storage?
       ├─ Yes → GET /employees
       └─ No  → Login Screen


Login Screen
  └─ POST /login → store token + agent info
       └─ Navigate to Employee List


Employee List
  └─ GET /employees
       └─ Tap employee → Employee Detail


Employee Detail
  └─ GET /employees/{id}
       ├─ Mark Attendance → POST /employees/{id}/attendance
       └─ Log Overtime     → POST /employees/{id}/overtime
            (only if status = present for selected date)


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


**Photo URLs:** `photo_url` is a relative path (e.g. `/storage/employees/photos/abc.jpg`). Build the full URL as:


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


Or run all seeders:
```bash
php artisan db:seed
```


---


## Testing


1. Run the seeder (if not already): `php artisan db:seed --class=AgentSeeder`
2. Use one of the credentials above with `POST /login`.
3. Security employees are assigned to these agents via `SecurityEmployeeSeeder`.
4. Use the returned token for subsequent requests.


**Sample cURL — Login:**
```bash
curl -X POST http://localhost/Adithya-Security-Services/public/api/v1/agent/login \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d '{"mobile":"9000000001","password":"agent@123"}'
```


**Sample cURL — List Employees:**
```bash
curl http://localhost/Adithya-Security-Services/public/api/v1/agent/employees \
  -H "Authorization: Bearer 1|your-token-here" \
  -H "Accept: application/json"
```


**Sample cURL — Mark Attendance:**
```bash
curl -X POST http://localhost/Adithya-Security-Services/public/api/v1/agent/employees/1/attendance \
  -H "Authorization: Bearer 1|your-token-here" \
  -H "Content-Type: application/json" \
  -d '{"date":"2026-07-29","status":"present","shift":"day"}'
```


---


## Changelog


| Date | Version | Notes |
|------|---------|-------|
| 2026-07-29 | v1.0 | Initial API spec — 8 endpoints under `/api/v1/agent` |
| 2026-08-04 | v1.1 | Added `GET /dashboard` with agent-scoped stats |
| 2026-08-04 | v1.2 | Added support tickets (list, create, detail, reply) |
| 2026-08-06 | v1.3 | Attendance **shift** field (`day` / `night` / `both`) required when marking Present; exposed in list, detail, dashboard, and salary calculations |



