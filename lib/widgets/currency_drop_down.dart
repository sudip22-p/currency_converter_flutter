import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:currency_converter_v2/utils/currency_list.dart';

class DropDownCurrency extends StatelessWidget {
  const DropDownCurrency({
    super.key,
    required this.defaultValue,
    required this.label,
    required this.onChanged,
  });
  final String defaultValue;
  final String label;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 16,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
        SizedBox(height: 8.0),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 15.0, vertical: 7.0),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(7),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).colorScheme.onPrimary,
                blurRadius: 1.0,
                offset: Offset(0, 0.1),
              ),
            ],
          ),
          child: DropdownButton(
            value: defaultValue,
            isDense: true,
            isExpanded: true,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onPrimary,
              fontSize: 18,
            ),
            underline: SizedBox(height: 0),
            icon: HeroIcon(
              HeroIcons.chevronDown,
              style: HeroIconStyle.outline,
              color: Theme.of(context).colorScheme.onPrimary,
              size: 16,
            ),
            items: currencyNames.map((item) {
              return DropdownMenuItem(value: item, child: Text(item));
            }).toList(),
            onChanged: (value) {
              onChanged(value.toString());
            },
          ),
        ),
        SizedBox(height: 15.0),
      ],
    );
  }
}
