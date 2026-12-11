import 'package:flutter/material.dart';

class WatermarkBanner extends StatelessWidget {
  const WatermarkBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      color: Colors.deepOrange.withValues(alpha: 0.12),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.verified_user, size: 14, color: Colors.deepOrange),
          SizedBox(width: 6),
          Text(
            'Developed by Rifky Firdaus • Praktikum P13',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.deepOrange,
            ),
          ),
        ],
      ),
    );
  }
}