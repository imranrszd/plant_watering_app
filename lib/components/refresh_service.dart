import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart'; // Optional: for nice date formatting

class RefreshService {
  static const String _key = 'last_refresh_time';

  // Save the current time
  static Future<void> saveRefreshTime() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().toIso8601String();
    await prefs.setString(_key, now);
  }

  // Load the time back
  static Future<String?> getRefreshTime() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTime = prefs.getString(_key);

    if (savedTime == null) return "Never";

    // Format it nicely (e.g., 08:30 PM)
    final dateTime = DateTime.parse(savedTime);
    return DateFormat('hh:mm a').format(dateTime);
  }
}
