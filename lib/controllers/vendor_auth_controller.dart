import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mac_vendor_store/global_variables.dart';
import 'package:mac_vendor_store/models/vendor.dart';
import 'package:http/http.dart' as http;
import 'package:mac_vendor_store/provider/vendor_provider.dart';
import 'package:mac_vendor_store/services/manage_http_response.dart';
import 'package:mac_vendor_store/views/screens/main_vendor_screen.dart';
import 'package:mac_vendor_store/widgets/start_stripe_onboarding_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

final providerContainer = ProviderContainer();

class VendorAuthController {
  Future<void> signUpVendor({
    required String fullName,
    required String email,
    required String password,
    required context,
  }) async {
    try {
      Vendor vendor = Vendor(
        id: '',
        fullName: fullName,
        email: email,
        state: '',
        city: '',
        locality: '',
        role: '',
        password: password,
      );

      http.Response response = await http.post(
        Uri.parse("$uri/api/vendor/signup"),
        body: vendor
            .toJson(), //Covert the Vendor user object  to json  for the request body
        headers: <String, String>{
          //Set the Headers for the request
          "Content-Type": 'application/json; charset=UTF-8',
        },
      );

      //managehttp response to handle http response base on their status code
      manageHttpResponse(
        response: response,
        context: context,
        onSuccess: () {
          showSnackBar(context, 'Vendor Account Created');
        },
      );
    } catch (e) {
      showSnackBar(context, '$e');
    }
  }

  ///function to consume the backend vendor signin api

  Future<void> signInVendor({
    required String email,
    required String password,
    required BuildContext context,
    required WidgetRef ref, // <- add this
  }) async {
    try {
      http.Response response = await http.post(
        Uri.parse('$uri/api/v2/vendor/signin'),
        body: jsonEncode({"email": email, "password": password}),
        headers: <String, String>{
          "Content-Type": 'application/json; charset=UTF-8',
        },
      );

      manageHttpResponse(
        response: response,
        context: context,
        onSuccess: () async {
          SharedPreferences preferences = await SharedPreferences.getInstance();
          final token = jsonDecode(response.body)['token'];
          await preferences.setString('auth_token', token);

          final vendorJson = jsonEncode(
            jsonDecode(response.body)['vendorWithoutPassword'],
          );

          // Use ref to update provider
          ref.read(vendorProvider.notifier).setVendor(vendorJson);

          await preferences.setString('vendor', vendorJson);

          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const MainVendorScreen()),
            (route) => false,
          );

          showSnackBar(context, 'Logged in successfully');
        },
      );
    } catch (e) {
      print(e);
      showSnackBar(context, '$e');
    }
  }

  Future<bool> hasStripeAccount({required String vendorId}) async {
    try {
      final response = await http.get(
        Uri.parse('$uri/api/vendors/$vendorId/stripe-account-status'),
        headers: <String, String>{
          "Content-Type": 'application/json; charset=UTF-8',
        },
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['hasStripeAccount'] ?? false;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  Future<void> startStripeOnboarding({
    required vendorId,
   required email,
    context,
  }) async {
    final response = await http.post(
      Uri.parse('$uri//api/vendor/create-connect-account'),
      headers: <String, String>{
        "Content-Type": 'application/json; charset=UTF-8',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final url = data['onboardingUrl'];

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) {
            return StripeOnboardingScreen(onboardingUrl: url);
          },
        ),
      );
    }
  }
}
