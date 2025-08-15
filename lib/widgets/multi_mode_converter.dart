import 'package:flutter/material.dart';
import 'package:currency_converter_v2/utils/colors.dart';

class MultiModeConverter extends StatefulWidget {
  const MultiModeConverter({super.key});

  @override
  State<MultiModeConverter> createState() => _MultiModeConverterState();
}

class _MultiModeConverterState extends State<MultiModeConverter> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'Multi Mode Converter',
          style: TextStyle(
            fontSize: 24,
            color: 1 == 1 ? AppColors.whiteText : AppColors.blackText,
          ),
        ),
        // Add more widgets for the single-mode converter
      ],
    );
  }
}
