import 'dart:math' as math;

import 'package:intl/intl.dart';

extension NumberExtensions on num? {
  String formattedAmount([int? decimalDigits]) {
    final NumberFormat numberFormat = NumberFormat.currency(
      locale: 'en',
      customPattern: '##,###.##',
      decimalDigits: decimalDigits ?? 2,
    );
    final String amountString = numberFormat.format(this ?? 0);
    return amountString;
  }

  double toPrecision([int? decimalDigits]) {
    if (0 == this || this == double.infinity) return 0;
    final decimalPoint = math.pow(10, (decimalDigits ?? 2));
    return ((this ?? 0) * decimalPoint).toInt() / decimalPoint;
  }
}
