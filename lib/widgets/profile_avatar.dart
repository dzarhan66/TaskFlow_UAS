import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/profile_controller.dart';
import '../utils/app_colors.dart';

class ProfileAvatar extends StatelessWidget {
  final double radius;

  const ProfileAvatar({
    super.key,
    this.radius = 45,
  });

  @override
  Widget build(BuildContext context) {
    final profile = Get.find<ProfileController>();

    return Obx(() {
      final image = profile.photo.value;

      return CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.secondary,
        backgroundImage:
            image != null ? MemoryImage(image) : null,
        child: image == null
            ? Icon(
                Icons.person,
                size: radius * 1.1,
                color: Colors.white,
              )
            : null,
      );
    });
  }
}