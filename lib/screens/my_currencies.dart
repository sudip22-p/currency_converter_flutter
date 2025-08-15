import 'package:flutter/material.dart';
import 'package:currency_converter_v2/utils/colors.dart';

class MyCurrenciesScreen extends StatefulWidget {
  const MyCurrenciesScreen({super.key});

  @override
  State<MyCurrenciesScreen> createState() => _MyCurrenciesScreenState();
}

class _MyCurrenciesScreenState extends State<MyCurrenciesScreen> {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'My Currencies',
        style: TextStyle(
          fontSize: 24,
          color: 1 == 1 ? AppColors.whiteText : AppColors.blackText,
        ),
      ),
    );
  }
}
