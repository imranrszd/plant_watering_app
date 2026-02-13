// lib/services/iot_services.dart
import 'package:http/http.dart' as http;
import 'dart:convert';

class IoTService {
  // Use the IP address printed in your Arduino Serial Monitor
  final String ip = "172.20.10.14";

  Future<Map<String, dynamic>> fetchSensors() async {
    try {
      final response = await http
          .get(Uri.parse('http://$ip/data'))
          .timeout(const Duration(seconds: 3));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      print("Connection failed: $e");
    }
    return {};
  }

  Future<void> waterPlant() async {
    try {
      await http.get(Uri.parse('http://$ip/water'));
    } catch (e) {
      print("Watering command failed: $e");
    }
  }

  // lib/services/iot_services.dart
  Future<void> toggleAutoMode() async {
    try {
      await http.get(Uri.parse('http://$ip/toggleAuto'));
    } catch (e) {
      print("Toggle failed: $e");
    }
  }
}
