/// Merge two sorted lists into one sorted list.
///
/// Interview notes:
/// - Two pointers walk both lists once, always taking the smaller front
///   value, so no re-sorting is needed.
/// - Time: O(n + m) — every element is visited exactly once.
/// - Space: O(n + m) for the result list.
/// - Inputs are not modified; ties take from [a] first (stable for equal
///   values when the elements carry extra data in a real app).
/// - Real use: merging two already-sorted feeds, e.g. local cached items
///   with fresh API items sorted by date, without an O(k log k) sort.
List<int> mergeSorted(List<int> a, List<int> b) {
  final result = <int>[];
  var i = 0;
  var j = 0;

  while (i < a.length && j < b.length) {
    if (a[i] <= b[j]) {
      result.add(a[i]);
      i++;
    } else {
      result.add(b[j]);
      j++;
    }
  }

  // At most one of these tails is non-empty; append it as-is because it
  // is already sorted and every remaining value is >= the last taken.
  if (i < a.length) result.addAll(a.sublist(i));
  if (j < b.length) result.addAll(b.sublist(j));

  return result;
}

void _check(String name, List<int> actual, List<int> expected) {
  var ok = actual.length == expected.length;
  if (ok) {
    for (var k = 0; k < actual.length; k++) {
      if (actual[k] != expected[k]) {
        ok = false;
        break;
      }
    }
  }
  if (!ok) {
    throw StateError('$name failed: got $actual, expected $expected');
  }
  print('PASS $name -> $actual');
}

void main() {
  _check('interleaved', mergeSorted([1, 3, 5], [2, 4, 6]), [1, 2, 3, 4, 5, 6]);
  _check('duplicates', mergeSorted([1, 2, 2], [2, 3]), [1, 2, 2, 2, 3]);
  _check('negatives', mergeSorted([-5, -1, 4], [-3, 0]), [-5, -3, -1, 0, 4]);
  _check('one empty', mergeSorted([], [7, 8]), [7, 8]);
  _check('other empty', mergeSorted([7, 8], []), [7, 8]);
  _check('both empty', mergeSorted([], []), []);
  _check('all of a first', mergeSorted([1, 2], [10, 20]), [1, 2, 10, 20]);
  _check('all of b first', mergeSorted([10, 20], [1, 2]), [1, 2, 10, 20]);
  _check('single elements', mergeSorted([3], [1]), [1, 3]);

  // Inputs must not be mutated.
  final a = [1, 4];
  final b = [2, 3];
  mergeSorted(a, b);
  _check('inputs unchanged (a)', a, [1, 4]);
  _check('inputs unchanged (b)', b, [2, 3]);

  print('All merge-sorted-lists self-checks passed.');
}
