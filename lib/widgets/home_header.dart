import 'package:flutter/material.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Image.asset("assets/images/logo.png", height: 34),
              const SizedBox(width: 10),
              const Text(
                "FinFlow",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          // Profile Avatar
          GestureDetector(
            onTap: () {
              // Navigate to Profile Screen later
            },
            child: const CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white24,
              backgroundImage: AssetImage(
                "assets/images/avatar.jpg",
              ), // OR blank
            ),
          ),
        ],
      ),
    );
  }
}
