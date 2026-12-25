# Firebase Auth + Firestore in Flutter — notes from production use

I have used Firebase Auth, Cloud Firestore, Cloud Messaging (FCM) and
Storage in production Flutter apps (including an app supporting 100+
daily active users). These are the patterns I reuse. They are generic
examples — no project keys or private data belong in a public repo;
`google-services.json` / `GoogleService-Info.plist` come from your own
Firebase console and security rules do the real access control.

## 1. Auth state drives the first screen

Listen to the auth-state stream instead of checking a stored flag.
The stream emits on sign-in, sign-out and token refresh, so the UI
always matches the real session:

```dart
StreamBuilder<User?>(
  stream: FirebaseAuth.instance.authStateChanges(),
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const SplashScreen(); // loading state
    }
    return snapshot.hasData ? const HomeScreen() : const LoginScreen();
  },
)
```

## 2. Sign in with error handling, not just a happy path

`FirebaseAuthException.code` tells you what actually went wrong.
Map the common codes to messages a user can act on, and always
reset the loading state:

```dart
Future<String?> signIn(String email, String password) async {
  try {
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return null; // success
  } on FirebaseAuthException catch (e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email or password is incorrect.';
      case 'network-request-failed':
        return 'No internet connection. Please try again.';
      case 'too-many-requests':
        return 'Too many attempts. Wait a few minutes and retry.';
      default:
        return 'Sign-in failed. Please try again.';
    }
  }
}
```

## 3. Firestore: one document per user, typed reads

Keep a `users/{uid}` document created right after sign-up, and read
it through a model class instead of passing raw maps around the UI:

```dart
final uid = FirebaseAuth.instance.currentUser!.uid;
final doc = await FirebaseFirestore.instance
    .collection('users')
    .doc(uid)
    .get();

if (!doc.exists) {
  // empty state: profile not created yet
} else {
  final profile = UserProfile.fromMap(doc.data()!);
}
```

For lists that change live, use `snapshots()` and handle all three
states in the builder: loading (`ConnectionState.waiting`), error
(`snapshot.hasError`) and empty (`snapshot.data!.docs.isEmpty`) —
not only the data case.

## 4. Writes: merge, timestamps, and offline behaviour

- Use `set(data, SetOptions(merge: true))` for partial profile
  updates so you do not wipe fields you did not send.
- Use `FieldValue.serverTimestamp()` for `createdAt`/`updatedAt`;
  device clocks are not trustworthy.
- Firestore caches reads and queues writes offline by default on
  mobile. The UI should still show a pending/syncing state instead
  of pretending the server confirmed the write.

## 5. Security rules are the real backend check

Client code can be modified, so rules must enforce ownership.
The basic per-user pattern:

```
match /users/{userId} {
  allow read, write: if request.auth != null
                     && request.auth.uid == userId;
}
```

Never ship rules that allow public read/write "for testing" to a
production app, and never put service-account keys in the app.

## Checklist I follow

- [ ] Auth-state stream decides login vs home screen
- [ ] Every async screen has loading, empty and error states
- [ ] Auth error codes mapped to user-friendly messages
- [ ] Models (`fromMap`/`toMap`) instead of raw maps in widgets
- [ ] Server timestamps and merge writes
- [ ] Security rules tested in the Firebase console before release
