# Offline-first in Flutter: local storage + sync recovery

Notes from building production Flutter apps where users lose connectivity
mid-task. The goal: the app stays usable offline, never loses user input,
and recovers cleanly when the network returns.

## Core idea: local first, network second

- Read from local storage first and render immediately — no blank spinner
  while waiting for the network.
- Refresh from the API in the background, then update local storage and UI.
- Write locally first (optimistic), then sync to the server. The user sees
  their change instantly even with no connection.

## Choosing local storage

| Need | Good fit |
| --- | --- |
| Small key-value data (flags, last sync time, settings) | `shared_preferences` |
| Structured records, queries, relationships | SQLite (`sqflite`) |
| Cached API responses / documents | SQLite or files, with a timestamp |

Keep tokens in secure storage, not plain preferences.

## The outbox pattern for writes

Never fire-and-forget a write. Queue it:

1. Save the change locally with a status: `pending`, `synced`, or `failed`.
2. Add an entry to an outbox/queue table: operation type, payload, created
   time, retry count, and a client-generated UUID (idempotency key).
3. A sync worker sends queued entries in order when connectivity returns.
4. On success, mark the record `synced` and remove the outbox entry.
5. On failure, keep the entry and retry later — the user's work is never
   silently dropped.

The client UUID matters: if the request reached the server but the response
was lost, resending with the same idempotency key lets the server return the
existing record instead of creating a duplicate.

## Detecting connectivity — and its limits

- `connectivity_plus` tells you the device is on Wi-Fi/mobile data. It does
  **not** prove the server is reachable (captive portals, dead routers).
- Treat connectivity changes as a trigger to *try* syncing, not as proof.
- The real signal is the request result: timeout, socket error, or 5xx
  means "try again later"; 4xx usually means the payload itself is wrong.

## Retry with backoff

```dart
Future<void> syncWithRetry() async {
  var delay = const Duration(seconds: 2);
  for (var attempt = 0; attempt < 5; attempt++) {
    try {
      await flushOutbox(); // sends pending entries in order
      return;
    } catch (_) {
      await Future.delayed(delay);
      delay *= 2; // 2s, 4s, 8s, 16s...
    }
  }
  // Still failing: leave entries pending for the next trigger
  // (app resume, connectivity change, or manual retry).
}
```

- Cap retries per session; do not hammer a struggling server.
- Add a little random jitter in real apps so many devices do not retry in
  lockstep after an outage.
- Do not retry non-retryable errors (400 validation, 401 auth) forever —
  surface them or route to login.

## Conflict handling

When the same record changed on the server while the user edited offline:

- **Last-write-wins** (compare `updated_at` timestamps): simple, fine for
  low-stakes data like settings or drafts.
- **Server wins:** safest for money/permission data — discard the local edit
  and show the user the current value.
- **Merge / ask the user:** for text or important records, keep both
  versions and let the user choose. Never silently overwrite.

Pick per feature, not globally. A wallet balance and a note draft need
different rules.

## Sync triggers

Run a sync attempt when:

- the app starts or returns to foreground,
- connectivity is regained,
- the user pulls to refresh or taps a "retry" action,
- a write is queued while already online.

Guard against overlapping syncs with a simple `isSyncing` flag.

## UI states users actually understand

- Show cached data with a subtle "offline / last updated 10:42" indicator
  instead of an error screen.
- Pending items get a small badge ("waiting to sync"), failed items a retry
  action — not a red crash dialog.
- Empty + offline is different from empty + online: say "no connection,
  nothing cached yet" so the user knows what to do.

## Recovery checklist

- [ ] App killed mid-sync: on next launch, outbox entries still `pending`
      are retried (idempotency key prevents duplicates).
- [ ] Server returns a newer version: apply conflict rule, update cache.
- [ ] Auth token expired while offline: queue stays intact; after re-login,
      resume sync instead of clearing local data.
- [ ] Logout: clear user-specific cache and outbox so the next user on the
      device never sees or syncs the previous user's data.
- [ ] Schema change in an app update: migrate the local DB, or version the
      cache and safely discard stale-shaped data.

## What I would explain in an interview

Offline-first is mostly about not losing user work: local-first reads,
an outbox queue with idempotency keys for writes, backoff retries, and a
conflict rule chosen per feature. Connectivity events only trigger sync
attempts — the request result decides success.
