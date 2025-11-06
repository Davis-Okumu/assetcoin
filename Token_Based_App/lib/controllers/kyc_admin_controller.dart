// ============================================
// FILE: controllers/kyc_admin_controller.dart
// ============================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/kyc_service.dart';

class KycAdminController extends GetxController {
  // Observable variables
  final isLoading = false.obs;
  final pendingRequests = <Map<String, dynamic>>[].obs;
  final selectedRequest = Rxn<Map<String, dynamic>>();

  @override
  void onInit() {
    super.onInit();
    fetchPendingRequests();
  }

  // Fetch pending KYC requests
  Future<void> fetchPendingRequests() async {
    try {
      isLoading.value = true;
      final requests = await KycService.getPendingKycRequests();
      pendingRequests.value = requests;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to fetch pending requests: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Approve KYC
  Future<bool> approveKyc(int userId, {String? remarks}) async {
    try {
      isLoading.value = true;

      await KycService.approveKyc(userId: userId, remarks: remarks);

      // Remove from pending list
      pendingRequests.removeWhere((req) => req['userId'] == userId);

      Get.snackbar(
        'Success',
        'KYC approved successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to approve KYC: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Reject KYC
  Future<bool> rejectKyc(int userId, String remarks) async {
    try {
      isLoading.value = true;

      if (remarks.isEmpty) {
        Get.snackbar(
          'Error',
          'Please provide a reason for rejection',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }

      await KycService.rejectKyc(userId: userId, remarks: remarks);

      // Remove from pending list
      pendingRequests.removeWhere((req) => req['userId'] == userId);

      Get.snackbar(
        'Success',
        'KYC rejected',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to reject KYC: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // View request details
  void viewRequestDetails(Map<String, dynamic> request) {
    selectedRequest.value = request;
  }

  // Clear selected request
  void clearSelectedRequest() {
    selectedRequest.value = null;
  }

  // Get pending count
  int get pendingCount {
    return pendingRequests.length;
  }
}
