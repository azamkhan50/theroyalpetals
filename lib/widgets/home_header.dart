import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:royalpetals/controller/ShopifyLoginController.dart';
import 'package:royalpetals/views/home/home_screen.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ShopifyLoginController>();
    final double sw = MediaQuery.of(context).size.width;
    final double avatarRadius = sw * 0.065;
    return Padding(
      padding: EdgeInsets.all(sw * 0.05),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: avatarRadius,
                backgroundImage: const AssetImage('assets/image/person.png'),
              ),
              SizedBox(width: sw * 0.03),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Welcome", style: GoogleFonts.cabin(color: Colors.grey, fontSize: sw * 0.034)),
                  Obx(() => Text(controller.userName.value, style: GoogleFonts.cabin(fontWeight: FontWeight.bold, fontSize: sw * 0.044, color: HomeScreen.brandGold))),
                ],
              ),
            ],
          ),
          Row(
            children: [
              Icon(Icons.location_on_outlined, color: HomeScreen.brandGold, size: sw * 0.05),
              SizedBox(width: sw * 0.01),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Deliver to", style: GoogleFonts.cabin(fontSize: sw * 0.025, color: Colors.grey)),
                  Text("Saudi, Riyadh", style: GoogleFonts.cabin(fontSize: sw * 0.03, fontWeight: FontWeight.bold)),
                ],
              ),
              Icon(Icons.keyboard_arrow_down, size: sw * 0.04),
            ],
          )
        ],
      ),
    );
  }
}