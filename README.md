# Nawaawi School Portal

A Flutter school portal prototype with administrator and student views. It includes a sign-in screen, student account sign-up, academic overview, student directory, exam results, attendance, class schedules, and announcements.

## Run

```sh
flutter pub get
flutter run
```

## Demo behavior

The portal currently uses sample records and in-memory state. Sign-in validates that a username and password are entered, but does not authenticate against a server. New accounts are student accounts; choose the administrator role on the sign-in screen to explore administrator tools. Changes made in the demo are lost when the app restarts.

Before using this with real student information, connect a secure backend for authentication, role authorization, data storage, and audit history. The logo is loaded from the image URL supplied for this project and falls back to a school icon when unavailable.
