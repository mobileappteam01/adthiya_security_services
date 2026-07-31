# Sai Securities — Agent Mobile App

Flutter mobile app for Sai Securities Service agents to manage attendance and overtime for their assigned security employees.

## Tech Stack

- **Flutter** (latest stable)
- **Dio** for HTTP client
- **flutter_secure_storage** for token storage
- **provider** or **riverpod** for state management

## API Base URL

```
http://<your-server>/api/v1/agent
```

## Authentication

All requests (except `/login`) require a Bearer token header:
```
Authorization: Bearer <token>
```

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| `POST` | `/login` | Login with mobile + password → returns `token` |
| `POST` | `/logout` | Revoke current token |
| `GET`  | `/employees` | List assigned active employees |
| `GET`  | `/employees/{id}` | Employee detail + attendance history |
| `POST` | `/employees/{id}/attendance` | Mark Present/Absent |
| `PUT`  | `/employees/{id}/attendance/{date}` | Edit attendance for a date |
| `POST` | `/employees/{id}/overtime` | Log extra hours |
| `PUT`  | `/employees/{id}/overtime/{date}` | Update extra hours |

## Login Request/Response

**POST /api/v1/agent/login**

```json
// Request
{
  "mobile": "9876543210",
  "password": "secret123"
}

// Response 200
{
  "success": true,
  "token": "1|abc...",
  "agent": {
    "id": 1,
    "name": "Agent Name",
    "mobile": "9876543210"
  }
}
```

## Attendance Request

**POST /api/v1/agent/employees/{id}/attendance**

```json
// Request
{
  "date": "2026-07-29",
  "status": "present"   // "present" or "absent"
}
```

## Overtime Request

**POST /api/v1/agent/employees/{id}/overtime**

```json
// Request
{
  "date": "2026-07-29",
  "hours": 2.5
}
```

## Business Rules (enforced server-side)

1. Agent can only see their own assigned employees.
2. Cannot mark attendance for future dates.
3. Backdate limit applies (configurable in Admin Settings, default: 2 days).
4. Overtime only allowed on days the employee is marked **Present**.
5. Deactivated agent gets 403 on all protected routes.
6. Entries in a **finalized** salary period cannot be modified.

## Screens (PRD Minimum)

1. **Login Screen** — mobile number + password input
2. **Employee List** — paginated list of assigned employees with search
3. **Employee Detail** — photo, work location, daily salary, attendance history (last 30 days)
4. **Mark Attendance** — tap Present/Absent for today or allowed past dates
5. **Log Extra Hours** — input hours.decimal on a Present day

## Setup Instructions

```bash
# Prerequisites: Flutter SDK installed, Android Studio or Xcode
flutter create sai_securities_agent
cd sai_securities_agent

# Add to pubspec.yaml:
# dependencies:
#   dio: ^5.0.0
#   flutter_secure_storage: ^9.0.0
#   provider: ^6.0.0

flutter pub get
flutter run
```

## Project Structure (recommended)

```
lib/
  main.dart
  config/
    api_config.dart          # base URL, timeout
  services/
    api_service.dart         # Dio instance with auth interceptor
    auth_service.dart        # login/logout, token management
  screens/
    login_screen.dart
    employee_list_screen.dart
    employee_detail_screen.dart
    attendance_screen.dart
    overtime_screen.dart
  models/
    agent.dart
    employee.dart
    attendance.dart
```
