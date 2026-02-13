import 'package:flutter/material.dart';
import 'package:plant_watering_app/utils/app_colors.dart';

class TempCard extends StatelessWidget {
  final double temperatureValue;

  const TempCard({super.key, required this.temperatureValue});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      width: 170,
      decoration: BoxDecoration(
        color: temperatureValue < 33
            ? AppColors.primaryGreen
            : Colors.red.shade100,
        border: Border.all(
          color: temperatureValue < 33 ? AppColors.darkGreen : Colors.red,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5.0, horizontal: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  height: 60,
                  width: 60,
                  decoration: BoxDecoration(
                    color: AppColors.backgroundWhite,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.device_thermostat,
                      size: 37,
                      color: temperatureValue < 33
                          ? AppColors.darkGreen
                          : Colors.red,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 10.0, right: 5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            temperatureValue.toInt().toString(),
                            style: TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.w400,
                              height: 1,
                              color: temperatureValue < 33
                                  ? AppColors.darkGreen
                                  : Colors.red,
                            ),
                          ),
                          Text(
                            "°C",
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 20,
                              color: temperatureValue < 33
                                  ? AppColors.darkGreen
                                  : Colors.red,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        temperatureValue < 33 ? "Great" : "Too Hot",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          fontStyle: FontStyle.italic,
                          color: temperatureValue < 33
                              ? AppColors.darkGreen
                              : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: Text(
                "Temperature",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: temperatureValue < 33
                      ? AppColors.darkGreen
                      : Colors.red,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
