import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    AppColors.secondary,
                    AppColors.primary,
                  ],
                ),
                borderRadius: BorderRadius.circular(25),
              ),
              child: const Icon(
                Icons.assignment_turned_in_rounded,
                color: Colors.white,
                size: 65,
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'TaskFlow',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Manajemen Tugas Kelompok',
              style: TextStyle(fontSize: 16),
            ),

            const Text(
              'Lebih mudah, lebih terorganisir!',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.grey,
              ),
            ),

            const SizedBox(height: 40),

            const CircularProgressIndicator(
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}