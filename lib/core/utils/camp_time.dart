// lib/core/utils/camp_time.dart
//
// The app must show NIGERIAN time (WAT, UTC+1, no DST) no matter what the phone
// says. Two things can be wrong on a device: its timezone AND its clock itself
// (common on emulators). CampTime.sync() fixes both by asking a time server once
// at startup and remembering the difference.
//
// pubspec.yaml:   http: ^1.2.0
// main.dart:      WidgetsFlutterBinding.ensureInitialized();
//                 await CampTime.sync();   // before runApp (fails silently offline)
import 'dart:convert';
import 'package:http/http.dart' as http;

class CampTime {
  CampTime._();

  static const _wat = Duration(hours: 1);
  static Duration _skew = Duration.zero; // server time minus device time

  /// Call once at startup. Never throws; offline = device clock is trusted.
  static Future<void> sync() async {
    try {
      final res = await http
          .get(Uri.parse('https://worldtimeapi.org/api/timezone/Africa/Lagos'))
          .timeout(const Duration(seconds: 5));
      if (res.statusCode != 200) return;
      final unix = (jsonDecode(res.body)['unixtime'] as num).toInt();
      final server = DateTime.fromMillisecondsSinceEpoch(unix * 1000, isUtc: true);
      _skew = server.difference(DateTime.now().toUtc());
    } catch (_) {/* keep device clock */}
  }

  /// Current wall-clock time in Nigeria (UTC-flagged so no device-tz maths).
  static DateTime now() => DateTime.now().toUtc().add(_skew).add(_wat);

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// "Tue, 24 Nov 2026"
  static String date(DateTime d) =>
      '${_days[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]} ${d.year}';

  /// "Nov 2027"
  static String monthYear(DateTime d) => '${_months[d.month - 1]} ${d.year}';

  /// "2:00 PM"
  static String time12(DateTime d) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    return '$h:$m ${d.hour < 12 ? 'AM' : 'PM'}';
  }
}