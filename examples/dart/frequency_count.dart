/// Counts how often each value appears in [items].
///
/// Uses a Dart [Map] as a hash map: one pass over the list, updating the
/// count for each value in average O(1) time.
///
/// Time complexity: O(n) — each item is visited once.
/// Space complexity: O(k) — one map entry per distinct value,
/// where k is the number of distinct values (k <= n).
///
/// Example:
/// ```dart
/// frequencyCount(['a', 'b', 'a']); // {'a': 2, 'b': 1}
/// ```
Map<T, int> frequencyCount<T>(List<T> items) {
  final counts = <T, int>{};
  for (final item in items) {
    counts[item] = (counts[item] ?? 0) + 1;
  }
  return counts;
}

/// Returns the most frequent value in [items], or null if [items] is empty.
///
/// On a tie, returns the value that reached the highest count first
/// in map insertion order (the order values were first seen).
///
/// Time complexity: O(n). Space complexity: O(k).
T? mostFrequent<T>(List<T> items) {
  if (items.isEmpty) return null;
  final counts = frequencyCount(items);
  T? best;
  var bestCount = 0;
  counts.forEach((value, count) {
    if (count > bestCount) {
      best = value;
      bestCount = count;
    }
  });
  return best;
}

void main() {
  // Self-checks — run with: dart --enable-asserts run frequency_count.dart
  assert(frequencyCount(<int>[]).isEmpty);
  assert(frequencyCount([1, 2, 2, 3, 2, 1]).toString() == '{1: 2, 2: 3, 3: 1}');
  assert(frequencyCount(['flutter', 'dart', 'flutter'])['flutter'] == 2);
  assert(mostFrequent([1, 2, 2, 3, 2, 1]) == 2);
  assert(mostFrequent(<String>[]) == null);
  assert(mostFrequent(['a', 'b', 'b', 'a']) == 'a'); // tie: first seen wins
  print('All frequency_count checks passed.');
}
