import 'package:flutter/material.dart';
import 'package:plant_watering_app/utils/app_colors.dart';

class HoldToFillButton extends StatefulWidget {
  final VoidCallback? onTrigger; // Nullable callback
  final VoidCallback? onComplete;
  final bool isdisbaled;
  final String text;

  const HoldToFillButton({
    super.key,
    this.onTrigger, // If this is null, button is disabled
    required this.text,
    required this.isdisbaled,
    required this.onComplete,
  });

  @override
  State<HoldToFillButton> createState() => _HoldToFillButtonState();
}

class _HoldToFillButtonState extends State<HoldToFillButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  // Helper getter to check if button is enabled
  bool get isEnabled => widget.onTrigger != null || !widget.isdisbaled;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _controller.addStatusListener((status) async {
      if (status == AnimationStatus.completed) {
        // 1. Trigger the watering logic!
        widget.onComplete?.call();

        // 2. Optional: Trigger the other callback if you use it for UI
        widget.onTrigger?.call();

        // 3. Reset the button after a tiny pause so it looks natural
        await Future.delayed(const Duration(milliseconds: 300));
        if (mounted) _controller.reset();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Determine the color based on enabled state
    final Color buttonColor = isEnabled
        ? AppColors.buttonLightGreen
        : Colors.grey.shade400;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: isEnabled
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  spreadRadius: 2,
                  blurRadius: 4,
                  offset: const Offset(1, 4),
                ),
              ]
            : [], // No shadow when disabled
      ),
      child: GestureDetector(
        // Logic: Only start animation if isEnabled is true
        onTapDown: isEnabled ? (_) => _controller.forward() : null,
        onTapUp: isEnabled ? (_) => _controller.reverse() : null,
        onTapCancel: isEnabled ? () => _controller.reverse() : null,
        child: Container(
          width: 250,
          height: 60,
          decoration: BoxDecoration(
            color: buttonColor,
            borderRadius: BorderRadius.circular(20),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              // The Filling Indicator
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return FractionallySizedBox(
                    widthFactor: _controller.value,
                    heightFactor: 1.0,
                    child: Container(
                      color: AppColors.darkGreen.withValues(alpha: 0.5),
                    ),
                  );
                },
              ),
              // The Text Label
              Center(
                child: Text(
                  widget.text,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w500,
                    color: isEnabled
                        ? AppColors.backgroundWhite
                        : Colors.white70,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
