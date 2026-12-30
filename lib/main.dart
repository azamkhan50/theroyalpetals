import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:royalpetals/controller/ShopifyLoginController.dart';
import 'package:royalpetals/controller/cart_controller.dart';
import 'package:royalpetals/utils/app_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Ensure these imports match your project structure

import 'package:shopify_flutter/shopify_config.dart';
import 'package:webview_flutter/webview_flutter.dart';
void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//    ShopifyConfig.setConfig(
//     storefrontAccessToken: 'cfd6233d39f48a22965e2880afc2514f',
//     storeUrl: 'theroyalpetals.com',
//     storefrontApiVersion: '2024-07',
//   );
// await Get.putAsync(() => SharedPreferences.getInstance());
//   // Initialize your permanent controllers
//   // They will start loading their internal SharedPreferences immediately
//  // Get.put(CartController(), permanent: true);
//   Get.put(ShopifyLoginController(), permanent: true);
//   await Get.putAsync(() async => CartController(), permanent: true);

 

  runApp(const MyApp());
}
// void main() async {
//   // 1. Ensure Flutter binding is initialized
//   WidgetsFlutterBinding.ensureInitialized();

//   // 2. Initialize Permanent Global Controllers
//   // Using Get.put here is correct for permanent global state
//   Get.put(CartController(), permanent: true);
// Get.put(ShopifyLoginController(), permanent: true);
//   // 3. Shopify Configuration
//   // Make sure you have the 'shopify_flutter' package or similar properly installed
//   ShopifyConfig.setConfig(
//     storefrontAccessToken: 'cfd6233d39f48a22965e2880afc2514f',
//     storeUrl: 'theroyalpetals.com',
//     storefrontApiVersion: '2024-07',
//   );

//   runApp(const RoyalPetalsApp());
// }

// class RoyalPetalsApp extends StatelessWidget {
//   const RoyalPetalsApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return GetMaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'The Royal Petals',
      
//       // 4. Routing Setup
//       initialRoute: AppRoutes.splash,
//       getPages: AppRoutes.routes,

//       // Tap anywhere outside a text field to dismiss the keyboard
//       builder: (context, child) => GestureDetector(
//         behavior: HitTestBehavior.translucent,
//         onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
//         child: child,
//       ),

//       // 5. Theme Configuration
//       theme: ThemeData(
//         // Seed color matches your "Petals" brand theme
//         colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFC39A38)), // Using your Brand Gold
//         useMaterial3: true,
//         fontFamily: 'Poppins', // Recommended for modern e-commerce apps
//       ),
      
//       // Default transition for a smoother app feel
//       defaultTransition: Transition.cupertino, 
//     );
//   }
// }



// //2



// // import 'package:flutter/material.dart';
// // import 'package:royalpetals/views/auth/shopify_login_screen.dart';
// // import 'package:royalpetals/views/home/main_navigation_screen.dart';
// // import 'package:royalpetals/views/home/splash_screen.dart';
// // import 'package:shopify_flutter/shopify_flutter.dart';
// // // Make sure this path is correct for your project structure
// // import 'package:royalpetals/views/home/home_screen.dart'; 

// // void main() {
// //   ShopifyConfig.setConfig(
// //     storefrontAccessToken: 'cfd6233d39f48a22965e2880afc2514f',
// //     storeUrl: 'theroyalpetals.com',
// //     storefrontApiVersion: '2024-07', 
// //   );

// //   runApp(const RoyalPetalsApp());
// // }

// // class RoyalPetalsApp extends StatelessWidget {
// //   const RoyalPetalsApp({super.key});

// //   @override
// //   Widget build(BuildContext context) {
// //     return MaterialApp(
// //       debugShowCheckedModeBanner: false,
// //       title: 'The Royal Petals',
// //       theme: ThemeData(
// //         primarySwatch: Colors.pink,
// //         useMaterial3: true,
// //       ),
// //       home:  ShopifyLoginScreen()
// //       //SplashScreen()
// //       // MainNavigationScreen(),
// //     );
// //   }
// // }


// // import 'package:flutter/material.dart';
// // import 'package:royalpetals/views/home/home_screen.dart';
// // import 'package:get/get.dart';
// // import 'package:royalpetals/views/home/splash_screen.dart';
// // void main() {
// //   runApp(const MyApp());
// // }

// // class MyApp extends StatelessWidget {
// //   const MyApp({super.key});

// //   // This widget is the root of your application.
// //   @override
// //   Widget build(BuildContext context) {
// //     return GetMaterialApp(
// //       debugShowCheckedModeBanner: false,
// //       title: 'Flutter Demo',
// //       theme: ThemeData(
       
// //         colorScheme: .fromSeed(seedColor: Colors.deepPurple),
// //       ),
// //       home: const SplashScreen(),
// //     );
// //   }
// // }



class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const WebViewScreen(),
    );
  }
}

class WebViewScreen extends StatefulWidget {
  const WebViewScreen({super.key});

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController controller;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            setState(() {
              isLoading = true;
            });
          },
          onPageFinished: (url) async{
            setState(() {
              isLoading = false;
            });
             await updateBackButton();
          },
        ),
      )
      ..loadRequest(
        Uri.parse("https://theroyalpetals.com/"),
      );
  }
 Future<void> goBack() async {
    if (await controller.canGoBack()) {
      await controller.goBack();
    } else {
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }
  Future<void> updateBackButton() async {
  final result = await controller.canGoBack();

  if (mounted) {
    setState(() {
      canGoBack = result;
    });
  }
}
bool canGoBack = false;
  @override
  Widget build(BuildContext context) {
    return PopScope(
  canPop: false,
  onPopInvokedWithResult: (didPop, result) async {
    if (await controller.canGoBack()) {
      controller.goBack();
    } else {
      SystemNavigator.pop();
    }
  },

  child: Scaffold(
  
      body: SafeArea(
        child: Stack(
          children: [
            WebViewWidget(controller: controller),
           if (canGoBack)
            Positioned(
            top: MediaQuery.of(context).padding.top + 2,
            left: 20,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                ),
                onPressed: goBack,
              ),
            ),
          ),
            if (isLoading)
              const Center(
                child: CircularProgressIndicator(),
              ),
          ],
        ),
      ),
    ));
  }
}