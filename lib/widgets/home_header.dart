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
              Text(
                "FinFlow",
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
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
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white24,
              child: ClipOval(
                child: Image.asset(
                  "assets/images/avatar.jpg",
                  fit: BoxFit.cover,
                  width: 36,
                  height: 36,
                  errorBuilder: (context, error, stackTrace) {
                    // Show fallback icon when asset is missing
                    return const Icon(
                      Icons.person,
                      size: 20,
                      color: Colors.white,
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
