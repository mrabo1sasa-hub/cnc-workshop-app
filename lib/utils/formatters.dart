import 'package:intl/intl.dart';

String formatSar(double amount) {
  final f = NumberFormat('#,##0.00', 'en');
  return '${f.format(amount)} ر.س';
}

String formatArea(double areaM2) {
  final f = NumberFormat('#,##0.00', 'en');
  return '${f.format(areaM2)} م²';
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
