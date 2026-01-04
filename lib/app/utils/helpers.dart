import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Helpers {
  static void showSnackBar(String message) {
    Get.snackbar(
      'Message',
      message,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  static void showLoading() {
    Get.dialog(
      const Center(
        child: CircularProgressIndicator(),
      ),
      barrierDismissible: false,
    );
  }

  static void hideLoading() {
    if (Get.isDialogOpen ?? false) {
      Get.back();
    }
  }
}
