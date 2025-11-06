// ============================================
// FILE: controllers/kyc_controller.dart
// ============================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:io';
import '../services/kyc_service.dart';
import '../services/file_upload_service.dart';
import '../services/analytics_service.dart';

class KycController extends GetxController {
  // Observable variables
  final isLoading = false.obs;
  final kycStatus = 'pending'.obs;
  final kycHistory = <Map<String, dynamic>>[].obs;
  final selectedDocument = Rxn<File>();
  final uploadProgress = 0.0.obs;

  // Text controllers
  final nationalIdController = TextEditingController();
  final remarksController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchKycStatus();
    fetchKycHistory();
  }

  @override
  void onClose() {
    nationalIdController.dispose();
    remarksController.dispose();
    super.onClose();
  }

  // Fetch KYC status
  Future<void> fetchKycStatus() async {
    try {
      final status = await KycService.getKycStatus();
      kycStatus.value = status;
    } catch (e) {
      debugPrint('Error fetching KYC status: $e');
    }
  }

  // Fetch KYC history
  Future<void> fetchKycHistory() async {
    try {
      final history = await KycService.getKycHistory();
      kycHistory.value = history;
    } catch (e) {
      debugPrint('Error fetching KYC history: $e');
    }
  }

  // Submit KYC
  Future<bool> submitKyc() async {
    try {
      isLoading.value = true;

      final nationalId = nationalIdController.text.trim();

      if (nationalId.isEmpty) {
        Get.snackbar(
          'Error',
          'Please enter your National ID',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }

      if (selectedDocument.value == null) {
        Get.snackbar(
          'Error',
          'Please upload your ID document',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }

      // Upload document
      final documentUrl = await FileUploadService.uploadWithProgress(
        selectedDocument.value!,
        (progress) {
          uploadProgress.value = progress;
        },
        folder: 'kyc',
      );

      // Submit KYC
      await KycService.submitKyc(
        nationalId: nationalId,
        idDocumentUrl: documentUrl,
      );

      kycStatus.value = 'pending';

      // Log analytics
      await AnalyticsService.logKycSubmission();

      Get.snackbar(
        'Success',
        'KYC submitted successfully. You will be notified once verified.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // Clear fields
      nationalIdController.clear();
      selectedDocument.value = null;
      uploadProgress.value = 0.0;

      // Refresh history
      await fetchKycHistory();

      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'KYC submission failed: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Update KYC documents
  Future<bool> updateKycDocuments(File document) async {
    try {
      isLoading.value = true;

      // Upload new document
      final documentUrl = await FileUploadService.uploadWithProgress(document, (
        progress,
      ) {
        uploadProgress.value = progress;
      }, folder: 'kyc');

      await KycService.updateKycDocuments(documentUrl);

      Get.snackbar(
        'Success',
        'KYC documents updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      uploadProgress.value = 0.0;
      await fetchKycHistory();

      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update documents: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Select document
  void selectDocument(File document) {
    selectedDocument.value = document;
  }

  // Clear selected document
  void clearDocument() {
    selectedDocument.value = null;
  }

  // Check if KYC is verified
  bool get isKycVerified {
    return kycStatus.value == 'verified' || kycStatus.value == 'approved';
  }

  // Check if KYC is pending
  bool get isKycPending {
    return kycStatus.value == 'pending';
  }

  // Check if KYC is rejected
  bool get isKycRejected {
    return kycStatus.value == 'rejected';
  }

  // Get KYC status color
  Color get kycStatusColor {
    switch (kycStatus.value) {
      case 'verified':
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // Get KYC status text
  String get kycStatusText {
    switch (kycStatus.value) {
      case 'verified':
      case 'approved':
        return 'Verified';
      case 'pending':
        return 'Pending Verification';
      case 'rejected':
        return 'Rejected';
      default:
        return 'Not Submitted';
    }
  }
}
