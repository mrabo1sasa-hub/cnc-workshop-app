import 'package:intl/intl.dart';

String formatSar(double amount, {bool isAr = true}) {
  final f = NumberFormat('#,##0.00', 'en');
  return isAr ? '${f.format(amount)} ر.س' : '${f.format(amount)} SAR';
}

String formatArea(double areaM2, {bool isAr = true}) {
  final f = NumberFormat('#,##0.00', 'en');
  return isAr ? '${f.format(areaM2)} م²' : '${f.format(areaM2)} m²';
}

String formatNum(num val) {
  final f = NumberFormat('#,##0.##', 'en');
  return f.format(val);
}

String formatDateShort(String iso) {
  try {
    final dt = DateTime.parse(iso);
    return DateFormat('yyyy/MM/dd HH:mm').format(dt);
  } catch (_) {
    return iso;
  }
}
