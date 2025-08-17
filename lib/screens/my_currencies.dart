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
    return Scaffold(
      body: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
        child: Column(
          children: [
            Text("4 data found.."),
            Column(
              children: [
                // AddedCurrency(),
                // AddedCurrency(),
                // AddedCurrency(),
                // AddedCurrency(),
                // AddedCurrency(),
                // AddedCurrency(),
                // AddedCurrency(),
                // AddedCurrency(),
                // AddedCurrency(),
                // AddedCurrency(),
                // AddedCurrency(),
                AddedCurrency(),
              ],
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Add your onPressed code here!
        },
        child: Icon(Icons.add),
      ),
    );
  }
}

class AddedCurrency extends StatelessWidget {
  const AddedCurrency({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10.0),
      padding: EdgeInsets.all(10.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8.0),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.onPrimary.withOpacity(0.1),
            blurRadius: 5.0,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("USD"),
          Icon(Icons.delete, color: Colors.red),
        ],
      ),
    );
  }
}
