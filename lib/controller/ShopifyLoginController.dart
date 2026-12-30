import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:get/get.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:royalpetals/utils/app_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ShopifyLoginController extends GetxController {
  final FlutterAppAuth _appAuth = const FlutterAppAuth();

  var isLoggingIn = false.obs;
  var email = ''.obs; // For input field

  // User Data Observables
  var userName = "Guest User".obs;
  var cid = "".obs;
  var userEmail = "Not Logged In".obs;
  var accessToken = "".obs;

  final String _clientId = 'f0d02e49-f6f8-477a-9c86-5724b5182fad';
  final String _redirectUrl = 'shop.81516691692.app://callback';
  final List<String> _scopes = ['openid', 'email', 'customer-account-api:full'];

  @override
  void onInit() {
    super.onInit();
    _loadSavedUserData(); // Load data as soon as the controller is created
  }

  // --- PERSISTENCE METHODS ---

  // Load data from phone storage
  Future<void> _loadSavedUserData() async {
    final prefs = await SharedPreferences.getInstance();
    String? savedToken = prefs.getString('access_token');
    
    if (savedToken != null && savedToken.isNotEmpty) {
      accessToken.value = savedToken;
      userName.value = prefs.getString('user_name') ?? "Guest User";
      userEmail.value = prefs.getString('user_email') ?? "Not Logged In";
      debugPrint("Restored session for: ${userName.value}");
    }
  }

  // Save data to phone storage
  Future<void> _saveUserData(String token, String name, String email,String cid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', token);
    await prefs.setString('user_name', name);
    await prefs.setString('user_email', email);
    await prefs.setString('cid', cid);
  }

  // Clear data (Logout)
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Clears all saved login data
    
    accessToken.value = "";
    userName.value = "Guest User";
    userEmail.value = "Not Logged In";
    
    Get.offAllNamed(AppRoutes.login);
  }

Future<bool> deleteAccount(String id) async {
  final uri = Uri.parse(
    'https://nifdo.com/acc/delete.php?id=$id',
  );

  try {
    final response = await http.delete(uri);

    if (response.statusCode == 200) {
       final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
     accessToken.value = "";
    userName.value = "Guest User";
    userEmail.value = "Not Logged In";
    
    Get.offAllNamed(AppRoutes.login);
      print('Account deleted: ${response.body}');
      return true;
    } else {
       final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
     accessToken.value = "";
    userName.value = "Guest User";
    userEmail.value = "Not Logged In";
    
    Get.offAllNamed(AppRoutes.login);
      print('Delete failed: ${response.statusCode}');
      print(response.body);
      return false;
    }
  } catch (e) {
    print('Error: $e');
    return false;
  }
}
  // --- LOGIN LOGIC ---

  Future<void> loginWithEmail() async {
    isLoggingIn.value = true;
    try {
      // Step 1: browser OAuth — returns auth code only, no ID token parsing
      final authResult = await _appAuth.authorize(
        AuthorizationRequest(
          _clientId,
          _redirectUrl,
          loginHint: email.value,
          serviceConfiguration: const AuthorizationServiceConfiguration(
            authorizationEndpoint: 'https://shopify.com/authentication/81516691692/oauth/authorize',
            tokenEndpoint: 'https://shopify.com/authentication/81516691692/oauth/token',
          ),
          scopes: _scopes,
          additionalParameters: {
            'audience': '350616da-0590-485d-88bc-2efcc6317b2b',
          },
        ),
      );

      if (authResult == null || authResult.authorizationCode == null) {
        throw Exception('Authorization cancelled');
      }

      // Step 2: manual token exchange — bypasses AppAuth ID token validation
      final tokenData = await _exchangeCodeForToken(
        code: authResult.authorizationCode!,
        codeVerifier: authResult.codeVerifier,
      );

      final token = tokenData['access_token'] as String? ?? '';
      accessToken.value = token;

      // Decode access token for user info
      try {
        final decoded = JwtDecoder.decode(token);
        print(decoded);
        userEmail.value = (decoded['email'] as String?) ?? email.value;
        final name = decoded['name'] as String?;
        cid.value = (decoded['sub'].toString() );
        userName.value = name?.isNotEmpty == true
            ? name!
            : (userEmail.value.contains('@') ? userEmail.value.split('@')[0] : 'User');
      } catch (_) {
        userEmail.value = email.value;
        userName.value = email.value.contains('@') ? email.value.split('@')[0] : 'User';
      }

      await _saveUserData(accessToken.value, userName.value, userEmail.value, cid.value);
      debugPrint('Logged in: ${userName.value}');
      Get.offAllNamed(AppRoutes.mainNav);
    } catch (e) {
      debugPrint('Login Error: $e');
      Get.snackbar(
        'Error',
        'Login failed. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isLoggingIn.value = false;
    }
  }

  Future<Map<String, dynamic>> _exchangeCodeForToken({
    required String code,
    String? codeVerifier,
  }) async {
    final client = HttpClient();
    try {
      final request = await client.postUrl(
        Uri.parse('https://shopify.com/authentication/81516691692/oauth/token'),
      );

      final params = <String, String>{
        'grant_type': 'authorization_code',
        'client_id': _clientId,
        'redirect_uri': _redirectUrl,
        'code': code,
        if (codeVerifier != null) 'code_verifier': codeVerifier,
      };

      final body = params.entries
          .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
          .join('&');

      request.headers.set(HttpHeaders.contentTypeHeader, 'application/x-www-form-urlencoded');
      request.write(body);

      final response = await request.close();
      final responseBody = await response.transform(utf8.decoder).join();
      return jsonDecode(responseBody) as Map<String, dynamic>;
    } finally {
      client.close();
    }
  }
}



// import 'package:flutter/material.dart';
// import 'package:flutter_appauth/flutter_appauth.dart';
// import 'package:get/get.dart';
// import 'package:jwt_decoder/jwt_decoder.dart';
// import 'package:royalpetals/utils/app_routes.dart';
// import 'package:shared_preferences/shared_preferences.dart'; // Add this package


// class ShopifyLoginController extends GetxController {
//   final FlutterAppAuth _appAuth = const FlutterAppAuth();

//   var isLoggingIn = false.obs;
//   var email = ''.obs; // For input field

//   // User Data Observables
//   var userName = "Guest User".obs;
//   var userEmail = "Not Logged In".obs;
//   var accessToken = "".obs;

//   final String _clientId = 'f0d02e49-f6f8-477a-9c86-5724b5182fad';
//   final String _redirectUrl = 'shop.81516691692.app://callback';

//   final List<String> _scopes = ['openid', 'email', 'customer-account-api:full'];
//   Future<void> loginWithEmail() async {
//     isLoggingIn.value = true;
//     try {
//       final result = await _appAuth.authorizeAndExchangeCode(
//         AuthorizationTokenRequest(
//           _clientId,
//           _redirectUrl,
//           loginHint: email.value,
//           serviceConfiguration: const AuthorizationServiceConfiguration(
//             authorizationEndpoint:
//                 'https://shopify.com/authentication/81516691692/oauth/authorize',
//             tokenEndpoint:
//                 'https://shopify.com/authentication/81516691692/oauth/token',
//           ),
//           scopes: _scopes,
//           additionalParameters: {
//             'audience': '350616da-0590-485d-88bc-2efcc6317b2b',
//           },
//         ),
//       );

//       // Use safe navigation ?. and check for null
//       if (result != null && result.accessToken != null) {
//         accessToken.value = result.accessToken!;

//         // DECODE JWT TOKEN
//         Map<String, dynamic> decodedToken = JwtDecoder.decode(
//           result.accessToken!,
//         );

//         // Safely extract email
//         userEmail.value = decodedToken['email'] ?? email.value ?? "No Email";

//         // Safely extract name or fallback to the part of email before @
//         userName.value =
//             decodedToken['name'] ??
//             (userEmail.value.contains('@')
//                 ? userEmail.value.split('@')[0]
//                 : "User");

//         debugPrint("Logged in as: ${userName.value}");

//         // FIX: Remove the quotes around AppRoutes.mainNav
//         Get.offAllNamed(AppRoutes.mainNav);
//       }
//     } catch (e) {
//       debugPrint("Login Error: $e");
//       Get.snackbar(
//         "Error",
//         "Login failed: $e",
//         snackPosition: SnackPosition.BOTTOM,
//       );
//     } finally {
//       isLoggingIn.value = false;
//     }
//   }
  
// }


