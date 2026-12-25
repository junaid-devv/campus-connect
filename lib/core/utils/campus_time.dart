import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

const campusTimeZone = 'Asia/Karachi';
tz.TZDateTime campusDateTime(DateTime time) =>
    tz.TZDateTime.from(time, tz.getLocation(campusTimeZone));
tz.TZDateTime campusNow() => tz.TZDateTime.now(tz.getLocation(campusTimeZone));
String campusDateLabel(DateTime time) =>
    DateFormat('EEE, d MMM').format(campusDateTime(time));
String campusEventDate(DateTime time) =>
    DateFormat('d MMM, h:mm a').format(campusDateTime(time));
String calendarDate(DateTime date) => DateFormat('y-MM-dd').format(date);
