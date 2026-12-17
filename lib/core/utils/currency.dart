/// Formats an amount in Ethiopian Birr, e.g. `ETB 12,500`.
String formatEtb(num amount) {
  final whole = amount.round().abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) buffer.write(',');
    buffer.write(whole[i]);
  }
  return '${amount < 0 ? '-' : ''}ETB $buffer';
}
