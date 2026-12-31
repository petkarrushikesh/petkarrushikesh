/// Binary search on a sorted list.
///
/// Interview notes:
/// - Works only on sorted data; each step halves the search range.
/// - Time: O(log n) comparisons. Space: O(1) for the iterative version.
/// - Midpoint is `low + (high - low) ~/ 2` to avoid overflow in
///   fixed-width integer languages (Dart ints are 64-bit, but the
///   habit is worth showing in interviews).
/// - Returns the index of [target], or -1 when it is not present.
///   With duplicates, any matching index may be returned.
///
/// Run: `dart run examples/dart/binary_search.dart`
int binarySearch(List<int> sorted, int target) {
  var low = 0;
  var high = sorted.length - 1;

  while (low <= high) {
    final mid = low + (high - low) ~/ 2;
    final value = sorted[mid];
    if (value == target) return mid;
    if (value < target) {
      low = mid + 1; // Target, if present, is in the right half.
    } else {
      high = mid - 1; // Target, if present, is in the left half.
    }
  }
  return -1;
}

void _check(String name, int actual, int expected) {
  if (actual != expected) {
    throw StateError('$name: expected $expected, got $actual');
  }
  print('PASS $name -> $actual');
}

void main() {
  const numbers = [2, 5, 8, 12, 16, 23, 38, 56, 72, 91];

  _check('middle element', binarySearch(numbers, 23), 5);
  _check('first element', binarySearch(numbers, 2), 0);
  _check('last element', binarySearch(numbers, 91), 9);
  _check('missing between values', binarySearch(numbers, 10), -1);
  _check('smaller than all', binarySearch(numbers, 1), -1);
  _check('larger than all', binarySearch(numbers, 100), -1);
  _check('empty list', binarySearch(const [], 5), -1);
  _check('single element hit', binarySearch(const [7], 7), 0);
  _check('single element miss', binarySearch(const [7], 8), -1);
  _check('negative values', binarySearch(const [-9, -4, 0, 3], -4), 1);

  // Duplicates: any matching index is acceptable, so check the value.
  const withDuplicates = [1, 3, 3, 3, 7];
  final dupIndex = binarySearch(withDuplicates, 3);
  if (dupIndex < 0 || withDuplicates[dupIndex] != 3) {
    throw StateError('duplicates: bad index $dupIndex');
  }
  print('PASS duplicates -> index $dupIndex (value 3)');

  print('All binary search self-checks passed.');
}
