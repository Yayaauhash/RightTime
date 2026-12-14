# RightTime
<<<<<<< HEAD

RightTime is a Flutter app for sharing relevant information with the right
people at the right time. It uses Material 3 and Firebase Authentication and
Cloud Firestore on the Firebase Spark plan.

## Firebase setup

1. Create a Firebase project and keep it on the **Spark** plan.
2. Register the Android app with application ID
   `com.example.campus_peer_tutoring`.
3. Enable **Email/Password** in Firebase Authentication and create a
   **Cloud Firestore** database.
4. Generate the Android Firebase configuration:

   ```powershell
   dart pub global activate flutterfire_cli
   flutterfire configure --project=YOUR_FIREBASE_PROJECT_ID
   ```

   This generates `lib/firebase_options.dart`.
5. Review and deploy the Firestore security rules and index:

   ```powershell
   firebase deploy --only firestore:rules,firestore:indexes
   ```

   Set the Firebase CLI project first with
   `firebase use YOUR_FIREBASE_PROJECT_ID`.

## Chat photo and voice delivery

Chat media uses a private Supabase Storage bucket and a Supabase Edge Function.
The function verifies the Firebase ID token and checks conversation membership
before uploading, deleting, or creating a short-lived download URL. Media is
limited to 3 MB per file; photos are JPEG and voice recordings are M4A.

1. Create a Supabase project on its free tier.
2. In Supabase Storage, create a **private** bucket named `chat-media`. Set its
   maximum file size to 3 MB and allowed MIME types to `image/jpeg` and
   `audio/mp4`.
3. Install and link the Supabase CLI, then configure the Firebase project ID
   and deploy the Edge Function:

   ```powershell
   supabase login
   supabase link --project-ref YOUR_SUPABASE_PROJECT_REF
   supabase secrets set FIREBASE_PROJECT_ID=YOUR_FIREBASE_PROJECT_ID
   supabase functions deploy chat-media
   ```

   Supabase provides `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` to Edge
   Functions. Keep the service-role key on Supabase; never put it in Flutter,
   `--dart-define`, or source control.
4. Run the app with the Supabase URL and public publishable key:

   ```powershell
   flutter run `
     --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co `
     --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_SUPABASE_PUBLISHABLE_KEY
   ```

5. Deploy the updated Firestore rules. They allow only conversation members to
   create media-message records; the Edge Function independently verifies
   membership before handling the file.

Supabase free-tier quotas and limits apply. If the media service is not
configured, chat text still works, but media cannot be sent.

## Run

Requirements: Flutter stable, Dart 3.4+, Android Studio, and an Android device
or emulator.

```powershell
flutter pub get
flutter devices
flutter run
```

Run tests with `flutter test`.

## Backend behavior and free-tier scope

- Email/password accounts use Firebase Authentication.
- Announcements are stored in `announcements`; saved items are stored under
  `users/{uid}/savedAnnouncements`.
- Signed-in users can publish non-important notices in the general, community,
  and education categories (stored as `Kampus`, `Komunitas`, and
  `Pendidikan`). Firestore rules validate authors and field sizes.
- Each user registers with their own email and password. A minimal
  discoverable profile is created automatically with a temporary alias;
  tap the profile card in the Profil tab to change the display name. Account
  emails stay private. Discover suggests profiles with similar organizations
  and interests, and users can connect through in-app chat. Profiles
  support student, lecturer, teacher, tutor, campus staff, or a custom
  occupation. The interface language can be switched between Indonesian and
  English from the home preferences.
- Discover can use device GPS to sort profiles by distance. Location sharing
  is opt-in and publishes only a coarse five-character geohash area, never
  exact device coordinates. Android requests location permission only when
  needed.
- Chat supports sending photos from the camera or gallery and voice recordings.
  Both are visible to members of the conversation.
- Users can only read and manage their own saved-item records.
- `firestore.rules` denies updates and deletes to published announcements.
- This version does not use Firebase Cloud Functions, Firebase Storage, or push
  notifications. Chat photos and voice notes use the optional Supabase
  Edge Function described above. The Notifikasi tab displays recent
  announcements.
- Firebase Spark quotas apply. Exceeding a no-cost quota can pause that
  product's usage until the quota resets; it does not automatically upgrade
  the project to a paid plan.
=======
Sebuah aplikasi untuk mencari informasi disekitar,dari sesama user yang berada ditempat yang sama.
>>>>>>> f4f19f978035b2bd2fa920f918b9d20bb0794cf4
