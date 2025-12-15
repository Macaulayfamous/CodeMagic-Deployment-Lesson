import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:mac_vendor_store/services/manage_http_response.dart';

class StripeOnboardingScreen extends StatefulWidget {
  final String onboardingUrl;

  const StripeOnboardingScreen({super.key, required this.onboardingUrl});

  @override
  State<StripeOnboardingScreen> createState() => _StripeOnboardingScreenState();
}

class _StripeOnboardingScreenState extends State<StripeOnboardingScreen> {
  late final WebViewController controller;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(widget.onboardingUrl))
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            if (request.url.contains("/success")) {
              showSnackBar(context, "Stripe onboarding completed!");

              Future.delayed(const Duration(milliseconds: 500), () {
                Navigator.pop(context, true); // return success
              });

              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Stripe Onboarding")),
      body: WebViewWidget(controller: controller),
    );
  }
}
