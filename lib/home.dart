import 'package:flutter/material.dart';
import 'package:plant_watering_app/utils/app_colors.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGreen,
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              "Watering Plant",
              style: TextStyle(color: AppColors.darkGreen, fontSize: 30),
            ),
          ],
        ),
        backgroundColor: AppColors.backgroundGreen,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 30.0),
          child: Column(
            spacing: 15,
            children: [
              RefreshButton(),
              SizedBox(height: 40),
              Row(mainAxisAlignment: MainAxisAlignment.center),
            ],
          ),
        ),
      ),
    );
  }
}

class RefreshButton extends StatelessWidget {
  const RefreshButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        spacing: 15,
        children: [
          Text(
            "Last Updated: 10:45 AM",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              fontStyle: FontStyle.italic,
            ),
          ),
          Container(
            height: 60,
            width: 60,
            decoration: BoxDecoration(
              color: AppColors.backgroundWhite,
              borderRadius: BorderRadius.circular(100),
            ),
            child: Center(
              child: Icon(Icons.refresh, size: 37, color: AppColors.darkGreen),
            ),
          ),
        ],
      ),
    );
  }
}
