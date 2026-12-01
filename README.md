# YFC RiseHub

**A Flutter-Based Task Planner with Supabase Integration**

## Overview

YFC RiseHub is a mobile task planning application developed using Flutter and Supabase. It is designed to help users organize their daily activities, manage responsibilities, and improve their productivity through a simple and user-friendly interface.

The application allows users to create and manage tasks, organize them using categories, set priorities, and keep track of important schedules. It also features an integrated calendar that displays common Philippine fixed-date holidays and Holy Week holidays, helping users plan their activities around significant dates.

YFC RiseHub uses Supabase Authentication for secure account management and PostgreSQL as its database for storing user profiles, task categories, and task records. With its database-backed architecture, users can access their personal tasks through their authenticated accounts while maintaining data privacy through Row-Level Security (RLS).

The project aims to provide a convenient and reliable task management solution that encourages better time management, organization, and productivity.

## Project Objectives

YFC RiseHub aims to:

- Provide a simple and accessible platform for managing daily tasks.
- Help users organize activities through task categories.
- Allow users to set task priorities and manage deadlines.
- Provide a calendar for viewing schedules and important Philippine holidays.
- Implement secure user authentication and personal task storage.
- Promote effective time management and productivity.

## Key Features

### User Authentication
- User registration and login using email and password.
- Secure authentication powered by Supabase Auth.
- Password recovery functionality.
- Personalized user profiles.

### Task Management
- Create, view, update, and delete tasks.
- Organize tasks using categories.
- Set task priorities and due dates.
- Manage personal tasks in one centralized application.

### Calendar
- Integrated calendar for viewing dates and planning activities.
- Displays common Philippine fixed-date holidays.
- Includes Holy Week holidays.
- Supports better scheduling around important occasions.

*Note: Eid holiday dates are not included because they are announced through annual proclamations.*

### Database and Security
- PostgreSQL database managed through Supabase.
- Row-Level Security (RLS) for protecting user data.
- Users can only access and manage their own tasks and profiles.
- Database constraints and relationships help maintain data consistency.

### Android Application
- Built using Flutter for mobile application development.
- Supports signed Android APK release builds.
- Can be distributed to users through Google Drive.
- Includes the required Internet permission for Supabase connectivity.

## Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Mobile application development |
| Dart | Application programming language |
| Supabase Auth | User authentication |
| PostgreSQL | Database management |
| Supabase | Backend services and database hosting |
| Row-Level Security | Database access control |
| Visual Studio Code | Development environment |

## System Architecture

YFC RiseHub follows a client-server architecture.

1. The user interacts with the Flutter application.
2. Supabase Auth verifies the user's account during authentication.
3. The application communicates with the Supabase backend through its API.
4. PostgreSQL stores user profiles, task categories, and task records.
5. RLS policies enforce user-specific access to database records.

The application uses a Supabase project URL and a publishable key for client-side configuration. Sensitive service-role or secret keys are never included in the Flutter application.

## Database Overview

The database consists of three main application tables:

- **Profiles** – Stores user profile information associated with a Supabase Auth account.
- **Task Categories** – Stores shared task category labels.
- **Tasks** – Stores user-created tasks, including their category, priority, due date, and owner.

The database uses relational constraints, foreign keys, indexes, and RLS policies to support data integrity and secure access.

## Project Purpose

YFC RiseHub was developed to provide users with a practical tool for managing their daily responsibilities and schedules. By combining task management, calendar planning, user authentication, and cloud-based data storage, the application offers a centralized platform for organizing activities and maintaining productivity.

The project also demonstrates the integration of Flutter with a backend service, database design, authentication, and access control in a real-world mobile application.

## Future Improvements

Possible future enhancements include:

- Task reminders and notifications.
- Recurring tasks.
- Calendar synchronization.
- Additional calendar events and holiday updates.
- Enhanced task statistics and productivity tracking.
- Improved customization and accessibility options.
