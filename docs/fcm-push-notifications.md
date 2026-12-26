# Push notifications with FCM in Flutter — notes

Notes from shipping push notifications in production Flutter apps. Generic
examples only — no project keys or tokens belong in a repo.

## The three app states

A notification behaves differently depending on the app state, so handle all
three instead of only testing the foreground case:

| State | What happens | What to code |
| --- | --- | --- |
| Foreground | No system tray banner by default | `FirebaseMessaging.onMessage` — show an in-app banner or a local notification |
| Background | System tray shows it; tap opens the app | `FirebaseMessaging.onMessageOpenedApp` — read `message.data` and navigate |
| Terminated | System tray shows it; tap cold-starts the app | `getInitialMessage()` after Firebase init — same navigation path |

Route both tap cases through one handler so background and terminated taps
cannot drift apart:

```dart
void handleMessage(RemoteMessage? message) {
  if (message == null) return;
  final route = message.data['route'];
  if (route != null) Get.toNamed(route, arguments: message.data);
}
```

## Permission and token lifecycle

- Ask for notification permission at a moment that makes sense to the user,
  not on first launch, and handle the denied case without nagging.
- `getToken()` returns the device token; send it to the backend tied to the
  signed-in user, and remove it on logout so the next user on the device does
  not receive the previous user's notifications.
- Listen to `onTokenRefresh` — tokens rotate, and a stale token silently
  stops delivery.
- On Android 13+ the `POST_NOTIFICATIONS` runtime permission is required;
  without it notifications are dropped even though FCM delivered them.

## Data payloads over notification payloads

- Prefer sending a `data` payload with ids and a route name, then fetch the
  real content from the API. Titles baked into the payload go stale, and
  sensitive content should not sit in a tray banner.
- Keep payload values as strings — FCM data values are strings, so parse
  numbers/booleans defensively instead of assuming types.

## Background handler rules

- The background message handler must be a top-level (or static) function
  annotated with `@pragma('vm:entry-point')`; it runs in its own isolate.
- Initialise Firebase inside it before using any Firebase service.
- Keep it light: log or store, do not try to navigate or touch UI from there.

## Debugging checklist

1. Token printed and matches what the backend stored?
2. Permission granted (especially Android 13+)?
3. Tested in foreground, background and terminated states — not just one?
4. Tap opens the right screen from both background and terminated states?
5. Logout clears the token on the backend?
6. Notification icon/channel set, so it does not show a blank icon?

## Interview one-liner

"FCM delivers the message; the app state decides who shows it — foreground
needs my own UI, background and terminated taps come back through
`onMessageOpenedApp` and `getInitialMessage`, and I route both through one
handler using the data payload."
