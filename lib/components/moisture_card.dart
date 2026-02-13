import 'package:flutter/material.dart';
import 'package:plant_watering_app/components/water_meter.dart';
import 'package:plant_watering_app/utils/app_colors.dart';

class MoistureCard extends StatefulWidget {
  final VoidCallback onTrigger; // This handles the "Water Button" state in main
  final VoidCallback onToggleAuto; // New: tells main/service to toggle hardware
  final double moistureValue; // New: to show the real percentage
  final String lastWatered;
  final String lastWateredMarkers;

  const MoistureCard({
    super.key,
    required this.onTrigger,
    required this.onToggleAuto,
    required this.moistureValue,
    required this.lastWatered,
    required this.lastWateredMarkers,
  });

  @override
  State<MoistureCard> createState() => _MoistureCardState();
}

class _MoistureCardState extends State<MoistureCard> {
  bool isAutoMode = true;
  String autoModeText = "Auto Mode";
  IconData autoModeIcon = Icons.auto_mode;

  void _autoModeToggle() {
    setState(() {
      widget.onToggleAuto(); // Tell hardware
      widget.onTrigger(); // Disable/Enable the Manual Water button
      isAutoMode = !isAutoMode;
      autoModeText = isAutoMode ? "Auto Mode" : "Manual \nMode";
      autoModeIcon = isAutoMode ? Icons.auto_mode : Icons.opacity;
    });
    print(isAutoMode);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 270,
      width: MediaQuery.of(context).size.width * 0.95,
      decoration: BoxDecoration(
        color: AppColors.primaryGreen,
        border: Border.all(color: AppColors.darkGreen, width: 2),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 10.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          "Today at",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  widget.lastWatered,
                                  style: TextStyle(
                                    fontSize: 40,
                                    fontWeight: FontWeight.w500,
                                    height: 1.1,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: 8.0,
                                    left: 2,
                                  ),
                                  child: Text(
                                    widget.lastWateredMarkers,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              "Last Watered",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: 10,
                    children: [
                      GestureDetector(
                        onTap: _autoModeToggle,
                        child: Container(
                          height: 65,
                          width: 65,
                          decoration: BoxDecoration(
                            color: AppColors.backgroundWhite,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Center(
                            child: Icon(
                              autoModeIcon,
                              size: 40,
                              color: AppColors.darkGreen,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5.0),
                        child: Text(
                          autoModeText,
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: WaterMeter(
                  percentage: widget.moistureValue / 100,
                  size: 170,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
