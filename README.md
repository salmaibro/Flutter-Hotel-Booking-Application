# DreamStay – Hotel Booking App

DreamStay is a responsive Flutter hotel-booking app for Android and Web. It has
email/password account screens, hotel browsing and filters, hotel/room details,
date and guest selection, a demo payment screen, reservations, and profile
editing. Hotel images load from Firebase Storage paths when configured, with
network-image fallbacks for the sample listings.

## Run

```powershell
flutter pub get
flutter run -d chrome
flutter run -d <android-device-id>
```

The app currently starts in demo mode until the Firebase setup below is
completed. Demo bookings stay in memory and are not processed as payments.

## Firebase Web setup

The project has Firebase Flutter packages and a Web options template at
`lib/firebase_options.dart`. To connect Web to your existing Firebase project:

1. In Firebase Console, open **Project settings → General → Your apps**.
2. Register a **Web app** in the same project (if one does not exist). Hosting
   is not required.
3. Copy the Web app config values into `lib/firebase_options.dart`:
   - `apiKey` → `apiKey`
   - `appId` → `appId`
   - `messagingSenderId` → `messagingSenderId`
   - `projectId` → `projectId`
   - `authDomain` → `authDomain`
   - `storageBucket` → `storageBucket`
   For `authDomain`, copy the value shown for the app (commonly
   `<project-id>.firebaseapp.com`). Copy `storageBucket` exactly as shown; the
   suffix can vary between Firebase projects.
4. In **Authentication → Sign-in method**, enable **Email/Password** and
   **Google**. Google login uses Firebase's web popup flow.
5. In **Authentication → Settings → Authorized domains**, add the deployed
   Vercel hostname (for example, `flutter-hotel-booking-application-8.vercel.app`).
6. Create a Cloud Firestore database and a Firebase Storage bucket.

`measurementId` is optional and is not used by this app. The Firebase web API
key is a public client identifier; do not put service-account keys or other
private credentials in this Flutter app.

## Android Firebase setup (pending config)

The requested `android/app/google-services.json` was not present when this
project was inspected. The Android application ID is
`com.example.flutter_hotel`. Register an Android app with that exact package
name in the existing Firebase project, download its `google-services.json` into
`android/app/`, then enable the Google Services plugin:

1. In `android/settings.gradle.kts`, add this line inside the existing `plugins`
   block:

   ```kotlin
   id("com.google.gms.google-services") version "4.4.4" apply false
   ```
2. In `android/app/build.gradle.kts`, add
   `id("com.google.gms.google-services")` inside its existing `plugins` block.
3. Rebuild the app. It attempts native Firebase initialization on Android and
   continues in clearly labeled demo mode if native configuration is unavailable.

Do not use a JSON file for a different Firebase Android app/package. The app
does not edit or replace Firebase project configuration.

## Firestore data shape

Create documents in the `hotels` collection with fields such as:

```text
name, city, country, pricePerNight, rating, reviewCount, category,
imageUrl, description, amenities (string array), roomName, roomPrice,
roomImageUrl, storagePath (optional), roomStoragePath (optional), available
```

Hotel docs are read from Firestore; hotel catalog authoring is an administrative
operation and should not be exposed as an unrestricted client write. User
profiles are stored under `users/{uid}` and bookings under
`users/{uid}/bookings/{bookingId}`. Configure Firestore and Storage rules to
allow public hotel reads as appropriate and restrict profile/booking access to
the authenticated owner. Upload hotel and room photos to Storage and set the
matching `storagePath` and `roomStoragePath` fields.

The payment screen is intentionally a demo: it creates a booking record but
does not collect card data or charge a payment method.
