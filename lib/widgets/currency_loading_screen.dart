import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:currency_converter_v2/provider/currency_provider.dart';
import 'package:currency_converter_v2/provider/my_currencies_provider.dart';

class CurrencyLoadingScreen extends StatefulWidget {
  final String? message;
  final Duration timeout;

  const CurrencyLoadingScreen({
    super.key,
    this.message,
    this.timeout = const Duration(seconds: 10), // Default 10 second timeout
  });

  @override
  State<CurrencyLoadingScreen> createState() => _CurrencyLoadingScreenState();
}

class _CurrencyLoadingScreenState extends State<CurrencyLoadingScreen> {
  bool _showTimeoutMessage = false;

  @override
  void initState() {
    super.initState();

    // Set up timeout to show additional message if loading takes too long
    Future.delayed(widget.timeout, () {
      if (mounted) {
        setState(() {
          _showTimeoutMessage = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.0, vertical: 50.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.all(Radius.circular(10.0)),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.onPrimary,
            blurRadius: 1.0,
            offset: Offset(0, 0.1),
          ),
        ],
      ),
      padding: EdgeInsets.all(40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Animated currency icon
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: Duration(seconds: 2),
            builder: (context, value, child) {
              return Transform.rotate(
                angle: value * 2 * 3.14159, // Full rotation
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withAlpha(30),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.currency_exchange,
                    size: 40,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              );
            },
          ),

          SizedBox(height: 30),

          // Loading text
          Text(
            widget.message ?? "Fetching Currency Data",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          ),

          SizedBox(height: 12),

          Text(
            _showTimeoutMessage
                ? "This is taking longer than expected...\nPlease check your internet connection."
                : "Loading currencies from around the world...",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: _showTimeoutMessage
                  ? Theme.of(context).colorScheme.error
                  : Theme.of(context).colorScheme.onPrimary.withAlpha(180),
              fontWeight: FontWeight.w400,
            ),
          ),

          SizedBox(height: 30),

          // Animated progress indicator
          SizedBox(
            width: 200,
            child: LinearProgressIndicator(
              backgroundColor: Theme.of(
                context,
              ).colorScheme.primary.withAlpha(50),
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).colorScheme.primary,
              ),
            ),
          ),

          SizedBox(height: 20),

          // Fun loading messages or timeout button
          if (_showTimeoutMessage)
            ElevatedButton.icon(
              onPressed: () {
                // Get the CurrencyProvider and force offline mode
                final provider = Provider.of<CurrencyProvider>(
                  context,
                  listen: false,
                );
                final myCurrenciesProvider = Provider.of<MyCurrenciesProvider>(
                  context,
                  listen: false,
                );

                if (myCurrenciesProvider.myCurrencies.isNotEmpty) {
                  // Try to use offline mode
                  provider.createOfflineCountriesList(
                    myCurrenciesProvider.myCurrencies,
                  );
                }
              },
              icon: Icon(Icons.wifi_off),
              label: Text("Try Offline Mode"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
              ),
            )
          else
            TweenAnimationBuilder<int>(
              tween: IntTween(begin: 0, end: 3),
              duration: Duration(seconds: 3),
              builder: (context, value, child) {
                final messages = [
                  "🌍 Gathering global currencies...",
                  "🏦 Connecting to financial data...",
                  "💱 Preparing exchange rates...",
                  "✨ Almost ready!",
                ];
                return Text(
                  messages[value % messages.length],
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
