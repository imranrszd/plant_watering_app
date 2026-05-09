import 'dart:async';

import 'package:flutter/material.dart';
import 'package:plant_watering_app/components/hold_button.dart';
import 'package:plant_watering_app/components/humidity_card.dart';
import 'package:plant_watering_app/components/moisture_card.dart';
import 'package:plant_watering_app/components/temp_card.dart';
import 'package:plant_watering_app/services/iot_services.dart';
import 'package:plant_watering_app/utils/app_colors.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.greenAccent),
        textTheme: ThemeData.light().textTheme.apply(
              bodyColor: const Color(0xFF00A36F),
              displayColor: const Color(0xFF00A36F),
            ),
      ),
      home: const MyHomePage(title: 'Evergreen Home'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String lastWateredTime = "--:--";
  String lastWateredMarkers = "";
  String refreshTime = "--:--";
  bool isLoading = false;

  bool isWaterButtonDisable = true;
  void _handleAutoModeToggle() {
    setState(() {
      isWaterButtonDisable = !isWaterButtonDisable;
    });
    print("Auto mode toggled");
  }

  @override
  void initState() {
    super.initState();
    _loadWateringTime();
    _refreshApp();

    Timer.periodic(const Duration(seconds: 5), (timer) {
      _refreshApp(isSilent: true);
    });
  }

  final IoTService _iotService = IoTService();
  double moisture = 0;
  double temp = 0;
  double humidity = 0;
  bool isPumpRunning = false;

  bool _previousPumpStatus = false;

  Future<void> _refreshApp({bool isSilent = false}) async {
    if (!isSilent) setState(() => isLoading = true);

    final data = await _iotService.fetchSensors();

    if (data.isNotEmpty && mounted) {
      setState(() {
        moisture = data['moisture'].toDouble();
        temp = data['temp'].toDouble();
        humidity = data['humidity'].toDouble();

        bool currentPumpStatus = data['pump'] == "ON";

        if (currentPumpStatus == true && _previousPumpStatus == false) {
          _saveWateringTime();
        }

        _previousPumpStatus = currentPumpStatus;
        isPumpRunning = currentPumpStatus;

        refreshTime = DateFormat('hh:mm a').format(DateTime.now());
        if (!isSilent) isLoading = false;
      });
    } else {
      if (mounted && !isSilent) setState(() => isLoading = false);
    }
  }

  // Future<void> _refreshApp() async {
  //   setState(() => isLoading = true);

  //   // 1. Fetch real data from ESP32
  //   final data = await _iotService.fetchSensors();

  //   if (data.isNotEmpty && mounted) {
  //     setState(() {
  //       temp = data['temp'].toDouble();
  //       bool isHot = data['isHot'] == true;

  //       if (isHot) {
  //         print("Warning: High Temperature Watering Active!");
  //       }

  //       moisture = data['moisture'].toDouble();
  //       temp = data['temp'].toDouble();
  //       humidity = data['humidity'].toDouble();
  //       isPumpRunning = data['pump'] == "ON" ? true : false;
  //       refreshTime = DateFormat('hh:mm a').format(DateTime.now());
  //       isLoading = false;
  //       if (data['pump'] == "ON" ? true : false) {
  //         lastWateredTime = DateFormat('h:mm').format(DateTime.now());
  //         lastWateredMarkers = DateFormat('a').format(DateTime.now());
  //       }
  //     });
  //   } else {
  //     // 2. Fallback if ESP32 is off
  //     if (mounted) setState(() => isLoading = false);
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text("Could not find plant sensor")),
  //     );
  //   }
  // }

  void startPumpUpdateTimer() {
    Timer.periodic(Duration(seconds: 1), (timer) {
      _refreshApp();
      if (!isPumpRunning) {
        timer.cancel();
      }
    });
  }

  void _startWatchingPump() {
    int secondsPassed = 0;
    double initialMoisture = moisture;

    Timer.periodic(const Duration(seconds: 2), (timer) async {
      await _refreshApp();
      secondsPassed += 2;

      if (!isPumpRunning) {
        timer.cancel();
        _saveWateringTime();

        if (moisture <= initialMoisture) {
          _showWaterWarning("Water source might be empty!");
        }
        return;
      }

      if (secondsPassed >= 10) {
        timer.cancel();
        _showWaterWarning("Check water source or pump connection!");
      }
    });
  }

  // Helper to show the warning
  void _showWaterWarning(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: "OK",
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
  }

  Future<void> _saveWateringTime() async {
    final prefs = await SharedPreferences.getInstance();
    String formattedTime = DateFormat('h:mm').format(DateTime.now());

    await prefs.setString('last_watered', formattedTime);
    setState(() {
      lastWateredTime = formattedTime;
      lastWateredMarkers = DateFormat('a').format(DateTime.now());
    });
  }

  Future<void> _loadWateringTime() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      // If it's the first time ever, show "Never"
      lastWateredTime = prefs.getString('last_watered') ?? "Never";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGreen,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 50.0),
          child: Column(
            spacing: 15,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 20.0, right: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        color: AppColors.darkGreen,
                        fontSize: 32,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              MoistureCard(
                moistureValue: moisture,
                onTrigger: _handleAutoModeToggle,
                onToggleAuto: () => _iotService.toggleAutoMode(),
                lastWatered: lastWateredTime,
                lastWateredMarkers: lastWateredMarkers,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 10,
                children: [
                  TempCard(temperatureValue: temp),
                  HumidityCard(humidityValue: humidity),
                ],
              ),
              RefreshButton(
                refreshTime: refreshTime,
                onRefresh: () => _refreshApp(),
                isLoading: isLoading,
              ),
              SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  HoldToFillButton(
                    text: "Water Plant",
                    isdisbaled: isWaterButtonDisable || isPumpRunning,
                    onComplete: () async {
                      await _iotService.waterPlant();
                      _startWatchingPump();

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Pumping Water..."),
                          backgroundColor: Colors.blue,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RefreshButton extends StatelessWidget {
  const RefreshButton({
    super.key,
    required this.refreshTime,
    required this.onRefresh,
    required this.isLoading,
  });

  final VoidCallback onRefresh;
  final String refreshTime;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            isLoading ? "Updating..." : "Last Updated: $refreshTime",
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(width: 15),
          GestureDetector(
            onTap: isLoading ? null : onRefresh,
            child: Container(
              height: 60,
              width: 60,
              decoration: BoxDecoration(
                color: AppColors.backgroundWhite,
                borderRadius: BorderRadius.circular(100),
              ),
              child: Center(
                child: isLoading
                    ? SizedBox(
                        width: 25,
                        height: 25,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: AppColors.darkGreen,
                        ),
                      )
                    : Icon(Icons.refresh, size: 37, color: AppColors.darkGreen),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
