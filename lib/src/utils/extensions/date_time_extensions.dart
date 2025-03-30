import 'package:intl/intl.dart';

extension DateTimeExtensions on DateTime {
  String toLocalString([String format = 'yyyy-MM-dd HH:mm:ss']) {
    var strDate = DateFormat(format).format(toLocal());
    return strDate;
  }

  String toUtcString([String format = 'yyyy-MM-dd HH:mm:ss']) {
    var strDate = DateFormat(format).format(toUtc());
    return strDate;
  }

  bool get isToday {
    var now = DateTime.now();
    return day == now.day && month == now.month && year == now.year;
  }

  bool isSameDay(DateTime dateTime) {
    return day == dateTime.day && month == dateTime.month && year == dateTime.year;
  }

  DateTime toDate() {
    return DateTime(year, month, day);
  }

  String toFormattedString({String format = 'dd/MM/yyyy'}) {
    return DateFormat(format).format(this);
  }

  String timeAgo() {
    final Duration difference = DateTime.now().difference(this);

    if (difference.inSeconds < 60) {
      return '${difference.inSeconds}s';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d';
    } else if (difference.inDays < 30) {
      return '${(difference.inDays / 7).floor()}w';
    } else if (difference.inDays < 365) {
      return '${(difference.inDays / 30).floor()}mo';
    } else {
      return '${(difference.inDays / 365).floor()}y';
    }
  }
}
