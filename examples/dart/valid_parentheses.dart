/// Valid parentheses — stack (LIFO) approach.
///
/// Problem: given a string containing only `()[]{}`, decide whether every
/// opening bracket is closed by the same type, in the correct order.
/// Examples: `()[]{}` is valid, `(]` and `([)]` are not.
///
/// Why a stack: the most recently opened bracket must be the first one
/// closed. A list used as a stack (add / removeLast) gives that order.
///
/// Complexity: O(n) time — one pass; O(n) space in the worst case
/// (e.g. `((((...`, where every opener sits on the stack).
bool isValidParentheses(String s) {
  const closingFor = {'(': ')', '[': ']', '{': '}'};
  final stack = <String>[];

  for (final ch in s.split('')) {
    if (closingFor.containsKey(ch)) {
      stack.add(ch);
    } else {
      // A closer with nothing open, or closing the wrong opener, is invalid.
      if (stack.isEmpty || closingFor[stack.removeLast()] != ch) {
        return false;
      }
    }
  }
  // Valid only if every opener was closed.
  return stack.isEmpty;
}

void _check(String input, bool expected) {
  final actual = isValidParentheses(input);
  if (actual != expected) {
    throw StateError('isValidParentheses("$input") = $actual, expected $expected');
  }
  print('ok: "$input" -> $actual');
}

void main() {
  _check('()', true); // simple pair
  _check('()[]{}', true); // pairs side by side
  _check('{[()]}', true); // nested, closed in reverse order
  _check('(]', false); // wrong closing type
  _check('([)]', false); // crossed order — stack catches this
  _check('(((', false); // openers never closed
  _check(')', false); // closer with nothing open
  _check('', true); // empty string is trivially valid
  print('All valid-parentheses checks passed.');
}
