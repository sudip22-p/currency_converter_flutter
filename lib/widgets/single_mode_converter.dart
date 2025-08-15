import 'package:flutter/material.dart';
import 'package:currency_converter_v2/utils/colors.dart';

class SingleModeConverter extends StatefulWidget {
  const SingleModeConverter({
    super.key,
    required this.isDark,
    required this.primaryColor,
  });

  final bool isDark;
  final Color primaryColor;

  @override
  State<SingleModeConverter> createState() => _SingleModeConverterState();
}

class _SingleModeConverterState extends State<SingleModeConverter> {
  @override
  Widget build(BuildContext context) {
    final bool isDark = widget.isDark;
    final Color primaryColor = widget.primaryColor;
    return Container(
      child: Column(
        children: [
          Text(
            'Single Mode Converter',
            style: TextStyle(
              fontSize: 24,
              color: isDark ? AppColors.whiteText : AppColors.blackText,
            ),
          ),
          // Add more widgets for the single-mode converter
        ],
      ),
    );
  }
}
