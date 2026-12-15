abstract final class RegularExpressions {
  static final email = RegExp(
    r'^[^\s@.]+(?:\.[^\s@.]+)*@[^\s@.]+(?:\.[^\s@.]+)+$',
  );
  static final digits = RegExp(r'^[0-9]+$');
}
