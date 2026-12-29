// Two Sum — find two indices whose values add up to a target.
//
// Brute force checks every pair: O(n^2) time, O(1) extra space.
// This version stores each value's index in a hash map as it scans, so
// for every number it only has to look up the complement
// (target - current) once.
//
// Time:  O(n) — one pass, average O(1) map lookup/insert per element.
// Space: O(n) — the map can hold up to n entries in the worst case.
//
// Edge cases handled:
// - No pair exists  -> returns null (not an empty list, so callers must
//   handle the "not found" case explicitly).
// - Duplicate values -> [3, 3] with target 6 returns [0, 1], because the
//   first 3 is already in the map when the second 3 is scanned.
// - An element is never paired with itself: the complement lookup
//   happens before the current element is inserted.

/// Returns the indices `[i, j]` (i < j) of two numbers in [nums] that
/// add up to [target], or `null` if no such pair exists.
List<int>? twoSum(List<int> nums, int target) {
  final indexByValue = <int, int>{};
  for (var i = 0; i < nums.length; i++) {
    final complement = target - nums[i];
    final j = indexByValue[complement];
    if (j != null) return [j, i];
    indexByValue[nums[i]] = i;
  }
  return null;
}

void _expect(List<int>? actual, List<int>? expected, String label) {
  final ok = (actual == null && expected == null) ||
      (actual != null &&
          expected != null &&
          actual.length == expected.length &&
          actual[0] == expected[0] &&
          actual[1] == expected[1]);
  if (!ok) throw StateError('$label: expected $expected, got $actual');
  print('ok - $label -> $actual');
}

void main() {
  _expect(twoSum([2, 7, 11, 15], 9), [0, 1], 'basic pair');
  _expect(twoSum([3, 2, 4], 6), [1, 2], 'pair not at the start');
  _expect(twoSum([3, 3], 6), [0, 1], 'duplicate values');
  _expect(twoSum([-1, -2, -3, -4, -5], -8), [2, 4], 'negative numbers');
  _expect(twoSum([1, 2, 3], 7), null, 'no pair exists');
  _expect(twoSum([], 0), null, 'empty list');
  _expect(twoSum([5], 10), null, 'single element cannot pair with itself');
  print('All two-sum self-checks passed.');
}
