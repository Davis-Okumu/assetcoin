// ============================================
// FILE: controllers/asset_controller.dart
// ============================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/asset_service.dart';
import '../services/analytics_service.dart';
import '../services/cache_service.dart';
import '../repositories/asset_repository.dart';
import '../models/asset.dart';
import '../models/api_response.dart';
import '../services/auth_service.dart';
import '../config/env.dart';

class AssetController extends GetxController {
  final AssetService _assetService = AssetService(
    assetRepository: AssetRepository(
      baseUrl: Environment.baseUrl,
      getAuthToken: () => AuthService.cachedToken ?? '',
    ),
  );

  // Observable variables
  final isLoading = false.obs;
  final assets = <Map<String, dynamic>>[].obs;
  final filteredAssets = <Map<String, dynamic>>[].obs;
  final selectedAsset = Rxn<Map<String, dynamic>>();
  final assetTypes = <String>[
    'land',
    'livestock',
    'produce',
    'vehicle',
    'other',
  ].obs;
  final selectedType = 'all'.obs;
  final selectedStatus = 'all'.obs;
  final searchQuery = ''.obs;

  // Text controllers
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final valuationController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchUserAssets();
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    valuationController.dispose();
    super.onClose();
  }

  // ==============================
  // Fetch user assets
  // ==============================
  Future<void> fetchUserAssets() async {
    try {
      isLoading.value = true;

      // Try cache first
      final cached = await CacheService.getCachedAssets();
      if (cached != null) {
        assets.value = cached;
        filteredAssets.value = cached;
      }

      // Fetch from API
      final ApiResponse<List<Asset>> response = await _assetService
          .getMyAssets();
      if (response.success && response.data != null) {
        final fetched = response.data!.map((a) => a.toJson()).toList();
        assets.value = fetched;
        filteredAssets.value = fetched;

        // Update cache
        await CacheService.cacheAssets(fetched);
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to fetch assets: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // ==============================
  // Get asset by ID
  // ==============================
  Future<void> getAssetById(int assetId) async {
    try {
      isLoading.value = true;
      final ApiResponse<Asset> response = await _assetService.getAssetById(
        assetId,
      );
      if (response.success && response.data != null) {
        selectedAsset.value = response.data!.toJson();
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to fetch asset details: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // ==============================
  // Create new asset
  // ==============================
  Future<bool> createAsset({
    required String title,
    required String description,
    required String type,
    required double valuation,
    List<String>? imageUrls,
    String? documentUrl,
  }) async {
    try {
      isLoading.value = true;

      final ApiResponse<Asset> response = await _assetService.createAsset(
        title: title,
        description: description,
        type: type,
        valuation: valuation,
        imageUrls: imageUrls,
        documentUrls: documentUrl != null ? [documentUrl] : null,
      );

      if (!response.success || response.data == null) {
        throw Exception(response.message);
      }

      final asset = response.data!;
      assets.insert(0, asset.toJson());
      filteredAssets.insert(0, asset.toJson());

      // Log analytics
      await AnalyticsService.logAssetCreated(type, valuation);

      Get.snackbar(
        'Success',
        'Asset created successfully and pending approval',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // Clear controllers
      titleController.clear();
      descriptionController.clear();
      valuationController.clear();

      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to create asset: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ==============================
  // Update asset
  // ==============================
  Future<bool> updateAsset(int assetId, Map<String, dynamic> updates) async {
    try {
      isLoading.value = true;

      final ApiResponse<Asset> response = await _assetService.updateAsset(
        assetId: assetId,
        title: updates['title'],
        description: updates['description'],
        valuation: updates['valuation'],
      );

      if (!response.success || response.data == null) {
        throw Exception(response.message);
      }

      final updatedAsset = response.data!;
      final index = assets.indexWhere((a) => a['id'] == assetId);
      if (index != -1) assets[index] = updatedAsset.toJson();

      final filteredIndex = filteredAssets.indexWhere(
        (a) => a['id'] == assetId,
      );
      if (filteredIndex != -1)
        filteredAssets[filteredIndex] = updatedAsset.toJson();

      Get.snackbar(
        'Success',
        'Asset updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update asset: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ==============================
  // Delete asset
  // ==============================
  Future<bool> deleteAsset(int assetId) async {
    try {
      isLoading.value = true;

      final ApiResponse<void> response = await _assetService.deleteAsset(
        assetId,
      );
      if (!response.success) throw Exception(response.message);

      assets.removeWhere((a) => a['id'] == assetId);
      filteredAssets.removeWhere((a) => a['id'] == assetId);

      Get.snackbar(
        'Success',
        'Asset deleted successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to delete asset: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ==============================
  // Filtering & Search
  // ==============================
  void filterByType(String type) {
    selectedType.value = type;
    applyFilters();
  }

  void filterByStatus(String status) {
    selectedStatus.value = status;
    applyFilters();
  }

  void searchAssets(String query) {
    searchQuery.value = query;
    applyFilters();
  }

  void applyFilters() {
    var result = assets.toList();

    if (selectedType.value != 'all') {
      result = result.where((a) => a['type'] == selectedType.value).toList();
    }

    if (selectedStatus.value != 'all') {
      result = result
          .where((a) => a['status'] == selectedStatus.value)
          .toList();
    }

    if (searchQuery.value.isNotEmpty) {
      final query = searchQuery.value.toLowerCase();
      result = result.where((a) {
        final title = (a['title'] as String).toLowerCase();
        final description = (a['description'] as String).toLowerCase();
        return title.contains(query) || description.contains(query);
      }).toList();
    }

    filteredAssets.value = result;
  }

  void clearFilters() {
    selectedType.value = 'all';
    selectedStatus.value = 'all';
    searchQuery.value = '';
    filteredAssets.value = assets.toList();
  }

  // ==============================
  // Get assets by status
  // ==============================
  Future<void> getAssetsByStatus(String status) async {
    try {
      isLoading.value = true;
      final ApiResponse<List<Asset>> response = await _assetService
          .getAssetsByStatus(status);
      if (response.success && response.data != null) {
        filteredAssets.value = response.data!.map((a) => a.toJson()).toList();
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to fetch assets: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // ==============================
  // Asset statistics
  // ==============================
  int get pendingAssetsCount =>
      assets.where((a) => a['status'] == 'pending').length;

  int get approvedAssetsCount =>
      assets.where((a) => a['status'] == 'approved').length;

  int get tokenizedAssetsCount =>
      assets.where((a) => a['status'] == 'tokenized').length;

  double get totalAssetsValue => assets.fold(0.0, (sum, asset) {
    final valuation = asset['valuation'];
    return sum + (valuation is num ? valuation.toDouble() : 0.0);
  });

  /// Fetches user assets and returns them as a List<Asset>
  Future<List<Asset>> getUserAssets() async {
    await fetchUserAssets(); // fetch and populate assets
    return assets.map((a) => Asset.fromJson(a)).toList();
  }
}
