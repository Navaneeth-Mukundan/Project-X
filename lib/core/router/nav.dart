import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

extension BackOr on BuildContext {
  /// Back if there is somewhere to go back to, else [fallback]. A page opened
  /// straight from a link has nothing behind it.
  void backOr(String fallback) => canPop() ? pop() : go(fallback);
}
