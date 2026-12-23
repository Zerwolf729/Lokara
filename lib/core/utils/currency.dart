import 'package:intl/intl.dart';

/// Formats an amount stored in smallest currency units (Rupiah = IDR 1)
/// for display. Per spec 03 §4.6: integer represents smallest unit; for
/// the IDR-only MVP, 1 unit = 1 Rupiah (no minor-unit division).
String formatIdr(int amountInRupiah) {
  final format = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  return format.format(amountInRupiah);
}

/// Format integer quantities for Indonesian display.
String formatNumber(int value) => NumberFormat('#,##0', 'id_ID').format(value);
