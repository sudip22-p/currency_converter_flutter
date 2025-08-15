import 'package:flutter/material.dart';
import 'package:currency_converter_v2/utils/colors.dart';

class MultiModeConverter extends StatefulWidget {
  const MultiModeConverter({
    super.key,
    required this.isDark,
    required this.primaryColor,
  });

  final bool isDark;
  final Color primaryColor;

  @override
  State<MultiModeConverter> createState() => _MultiModeConverterState();
}

class _MultiModeConverterState extends State<MultiModeConverter> {
  @override
  Widget build(BuildContext context) {
    final bool isDark = widget.isDark;
    final Color primaryColor = widget.primaryColor;
    return Container(
      child: Column(
        children: [
          Text(
            'Multi Mode Converter',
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
