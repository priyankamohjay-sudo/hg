import 'package:flutter/foundation.dart';
import '../config/api_config.dart';
import 'api_client.dart';
import 'token_service.dart';

class CartApiService with ChangeNotifier {
  static final CartApiService _instance = CartApiService._internal();
  factory CartApiService() => _instance;
  CartApiService._internal();

  final ApiClient _apiClient = ApiClient();
  final TokenService _tokenService = TokenService();

  int _cartCount = 0;
  List<dynamic> _items = [];
  String? _error;
  bool _isLoading = false;

  int get cartCount => _cartCount;
  List<dynamic> get items => List.unmodifiable(_items);
  String? get error => _error;
  bool get isLoading => _isLoading;

  Future<void> fetchCart() async {
    if (!_tokenService.hasValidToken) {
      debugPrint('❌ No valid token, skipping cart fetch');
      _error = 'Please login to view your cart';
      _items = [];
      _cartCount = 0;
      notifyListeners();
      return;
    }

    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      debugPrint('🛒 Fetching cart items...');
      final response = await _apiClient.get<Map<String, dynamic>>(
        ApiConfig.cart,
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;

        if (data['success'] == true) {
          _items = (data['cart'] as List<dynamic>? ?? []);
          _cartCount = _items.length;
          debugPrint('✅ Successfully loaded $_cartCount cart items');
        } else {
          _error = data['message'] ?? 'Failed to load cart';
          debugPrint('❌ Failed to load cart: $_error');
        }
      } else {
        _error = response.error?.message ?? 'Failed to load cart';
        debugPrint('❌ API request failed: $_error');

        // Handle 403 Forbidden
        if (response.error?.code == 403) {
          _error = 'Access denied. Please check your permissions.';
        }
      }
    } catch (e) {
      _error = 'Error loading cart: $e';
      debugPrint('❌ Error in fetchCart: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> add(String courseId) async {
    if (!_tokenService.hasValidToken) {
      debugPrint('❌ No valid token, cannot add to cart');
      _error = 'Please login to add items to cart';
      notifyListeners();
      return false;
    }

    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      debugPrint('➕ Adding item $courseId to cart...');
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiConfig.addToCart(courseId),
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        if (data['success'] == true) {
          await fetchCart();
          return true;
        } else {
          _error = data['message'] ?? 'Failed to add to cart';
          debugPrint('❌ Failed to add to cart: $_error');
        }
      } else {
        _error = response.error?.message ?? 'Failed to add to cart';
        debugPrint('❌ API request failed: $_error');
      }
      return false;
    } catch (e) {
      _error = 'Error adding to cart: $e';
      debugPrint('❌ Error in add: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> remove(String courseId) async {
    if (!_tokenService.hasValidToken) {
      debugPrint('❌ No valid token, cannot remove from cart');
      _error = 'Please login to remove items from cart';
      notifyListeners();
      return false;
    }

    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      debugPrint('➖ Removing item $courseId from cart...');
      final response = await _apiClient.delete<Map<String, dynamic>>(
        ApiConfig.removeFromCart(courseId),
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        if (data['success'] == true) {
          await fetchCart();
          return true;
        } else {
          _error = data['message'] ?? 'Failed to remove from cart';
          debugPrint('❌ Failed to remove from cart: $_error');
        }
      } else {
        _error = response.error?.message ?? 'Failed to remove from cart';
        debugPrint('❌ API request failed: $_error');
      }
      return false;
    } catch (e) {
      _error = 'Error removing from cart: $e';
      debugPrint('❌ Error in remove: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> clear() async {
    if (!_tokenService.hasValidToken) {
      debugPrint('❌ No valid token, cannot clear cart');
      _error = 'Please login to clear your cart';
      notifyListeners();
      return false;
    }

    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      debugPrint('🧹 Clearing cart...');
      final response = await _apiClient.delete<Map<String, dynamic>>(
        ApiConfig.cart,
      );

      if (response.isSuccess && response.data != null) {
        final data = response.data!;
        if (data['success'] == true) {
          await fetchCart();
          return true;
        } else {
          _error = data['message'] ?? 'Failed to clear cart';
          debugPrint('❌ Failed to clear cart: $_error');
        }
      } else {
        _error = response.error?.message ?? 'Failed to clear cart';
        debugPrint('❌ API request failed: $_error');
      }
      return false;
    } catch (e) {
      _error = 'Error clearing cart: $e';
      debugPrint('❌ Error in clear: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
