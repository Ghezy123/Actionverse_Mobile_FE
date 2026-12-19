import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final NumberFormat _idrFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy');
  static final DateFormat _dateTimeFormat = DateFormat('dd MMM yyyy, HH:mm');

  static String rupiah(num amount) => _idrFormat.format(amount);

  static String date(DateTime dateTime) => _dateFormat.format(dateTime.toLocal());

  static String dateTime(DateTime dateTime) =>
      _dateTimeFormat.format(dateTime.toLocal());
}
