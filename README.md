# OriginalityGuard AI Flutter

Fixed demo Flutter app with Admin, Teacher and Student flows.

## Demo Logins

- Admin: `admin@og.test` / `12345678`
- Teacher: `teacher@og.test` / `12345678`
- Student: `student@og.test` / `12345678`

## Run on Chrome

```bash
flutter clean
flutter pub get
flutter run -d chrome
```

## Demo Flow

1. Login as Teacher.
2. Create Assessment.
3. Upload question file.
4. Copy assessment slug.
5. Logout and login as Student.
6. Paste slug, open assessment, upload answer file.
7. Report is generated automatically.
8. Login as Teacher and open Reports to see student submission.

## Important

This zip runs in demo mode until Supabase URL and anon key are added in `lib/core/app_config.dart`.
In demo mode, files are stored in app memory during the current run. For permanent real upload, connect Supabase Storage buckets and database schema.
