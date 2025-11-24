import 'package:intl/intl.dart';

String formatDate(int epochMillis) {
  final date = DateTime.fromMillisecondsSinceEpoch(epochMillis);
  return DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(date);
}
