import 'package:flutter/material.dart';
import 'package:currency_converter_v2/utils/colors.dart';

class MyCurrenciesScreen extends StatefulWidget {
  const MyCurrenciesScreen({
    super.key,
    required this.isDark,
    required this.primaryColor,
  });
  final bool isDark;
  final Color primaryColor;

  @override
  State<MyCurrenciesScreen> createState() => _MyCurrenciesScreenState();
}

class _MyCurrenciesScreenState extends State<MyCurrenciesScreen> {
  @override
  Widget build(BuildContext context) {
    final bool isDark = widget.isDark;
    final Color primaryColor = widget.primaryColor;
    return Center(
      child: Text(
        'My Currencies',
        style: TextStyle(
          fontSize: 24,
          color: isDark ? AppColors.whiteText : AppColors.blackText,
        ),
      ),
    );
  }
}
