# YFC RiseHub

Flutter task planner backed by Supabase Auth and Postgres.

The calendar shows common Philippine fixed-date and Holy Week holidays.
Eid holiday dates are not included because they are announced by annual
proclamation.

## Configure Supabase

1. Create a Supabase project. Supabase provisions its Postgres database with the project.
2. In the Supabase SQL Editor, run [`supabase/migrations/20261112000000_initial_schema.sql`](supabase/migrations/20261112000000_initial_schema.sql).
   It creates the profile, task-category, and task tables, indexes, the profile creation trigger, and row-level security policies.
3. In **Project Settings → API**, copy the Project URL and the **publishable** key. Never use a `service_role`/secret key in a Flutter app.
4. The current project's URL and publishable key are included as public client defaults, so `flutter run` works without extra arguments. To use a different Supabase project, override them with `--dart-define`. For VS Code development, connect an Android phone with USB debugging enabled or start an Android emulator; select **YFC RiseHub (Mobile)** in **Run and Debug** and press **F5**. The workspace launch config also passes the project values:

   [`.vscode/launch.json`](.vscode/launch.json)

   The Supabase URL and publishable key are public client configuration. Never put a `service_role`/secret key in a Flutter app. **YFC RiseHub (Chrome preview)** is also available for a browser preview.
5. In **Authentication → URL Configuration / Providers**, enable email/password and choose whether email confirmation is required. With confirmation enabled, users must confirm their email before signing in.
   To enable password recovery links on Android and iOS, add
   `io.supabase.yfcrisehub://reset-callback/` to the project's allowed redirect
   URLs. On web, allow the deployed app's origin as a redirect URL.

## Distribute Android APKs through Drive

The Supabase URL and publishable key are compile-time values, so include them in every release build. The Android application ID is `com.yfc.risehub`; keep it unchanged for all future updates.

Create a dedicated signing key once. Keep it private and make a secure backup:

```powershell
keytool -genkeypair -v -keystore android\app\upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias yfc-risehub
Copy-Item android\key.properties.example android\key.properties
```

Edit `android\key.properties` with the passwords you chose when generating the key. That file and the keystore are ignored by Git. **Do not lose or share the key**: every APK update must use the same application ID and signing key.

Build a signed release APK in PowerShell:

```powershell
flutter build apk --release `
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_ID.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

The signed APK is written to `build\app\outputs\flutter-apk\app-release.apk`. Upload that APK to Drive and share it with your users. Android may ask each user to allow app installation from the browser or Drive. The APK contains the public Supabase client configuration; RLS protects the database. The Android app includes the Internet permission required for its HTTPS connection to Supabase.

## Data model and access controls

- `auth.users` is Supabase Auth's identity store; passwords are never copied into app tables.
- `profiles.id` is a one-to-one FK to `auth.users.id`. Username is unique without regard to case. Email stays in Auth to avoid duplicated identity data.
- `task_categories` stores the shared category labels once. `tasks.category_id` references it instead of repeating category text.
- `tasks.owner_id` references the authenticated user. RLS policies restrict every task read/write to `auth.uid()`, and profile policies restrict access to the caller's own profile.
- PostgREST parameters are sent as structured values, not assembled SQL. Database constraints also validate required values and priority/date ranges.

The schema separates values by their dependencies (3NF for this app's profile, category, and task data). No client-side database design can promise protection from every attack. Keep RLS enabled, never expose a secret/service-role key, use strong passwords and email confirmation, configure Supabase Auth rate limits, and keep project dependencies and database backups current.

Existing accounts and tasks saved by the old local-only version are not automatically migrated. They remain in that device's local preferences but are not used by the Supabase-backed app; create a new Supabase account to sign in.
