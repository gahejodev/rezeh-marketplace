import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/store.dart';
import '../models/cart_item.dart';

class DataRepository extends ChangeNotifier {
  static final DataRepository _instance = DataRepository._internal();
  factory DataRepository() => _instance;
  DataRepository._internal();

  // LEGACY DESKTOP-ONLY PATH: must be replaced before Android/device use.
  static const String _sharedPath = 'C:/Users/HP/AndroidStudioProjects/rezeh_shared_data.json';

  List<Product> _products = [];
  List<Store> _stores = [];
  List<dynamic> _orders = [];
  final List<String> _favoriteProductIds = [];
  String statusMessage = "Checking connection...";

  List<Product> getAllProducts() => _products;
  List<Store> get stores => _stores;
  List<dynamic> get orders => _orders;

  void toggleFavorite(String productId) {
    _favoriteProductIds.contains(productId) ? _favoriteProductIds.remove(productId) : _favoriteProductIds.add(productId);
    notifyListeners();
  }

  bool isFavorite(String productId) => _favoriteProductIds.contains(productId);

  Future<void> loadData() async {
    try {
      final file = File(_sharedPath);
      if (!await file.exists()) {
        statusMessage = "Admin file not found. Using defaults.";
        _loadMockData();
        notifyListeners();
        return;
      }

      final content = await file.readAsString();
      if (content.isEmpty) return;
      final data = jsonDecode(content);
      final List rawProducts = data['products'] ?? [];

      final List<Product> newProducts = rawProducts.map((p) => Product(
        id: p['id'].toString(),
        name: p['name'].toString(),
        category: p['category']?.toString() ?? 'General',
        price: (p['price'] as num).toDouble(),
        isAvailable: p['isAvailable'] ?? true,
        icon: _getIconForCategory(p['category']?.toString()),
      )).toList();

      final List rawMerchants = data['merchants'] ?? [];
      final List<Store> newStores = rawMerchants.where((m) => m['isActive'] == true).map((m) {
        return Store(
          id: m['id'].toString(),
          name: m['name'].toString(),
          category: m['category']?.toString() ?? 'General',
          rating: '4.5',
          deliveryTime: '25 min',
          menu: newProducts.where((p) => p.id.startsWith(m['id'].toString()) || _isProductFromMerchant(p.id, m['id'].toString(), rawProducts)).toList(),
        );
      }).toList();

      _products = newProducts;
      _stores = newStores;
      _orders = data['orders'] ?? [];
      statusMessage = "Connected to REZEH Admin";
      notifyListeners();
    } catch (e) {
      statusMessage = "Sync Error: $e";
      _loadMockData();
      notifyListeners();
    }
  }

  void _loadMockData() {
    _products = [Product(id: 'p1', name: 'Zinger Burger', category: 'Prepared', price: 450, icon: Icons.lunch_dining)];
    _stores = [Store(id: 's1', name: 'Rezeh Test Shop', category: 'Fast Food', rating: '4.8', deliveryTime: '20 min', menu: [_products[0]])];
  }

  Future<void> placeOrder(List<CartItem> items, double total, String paymentMethod) async {
    try {
      final file = File(_sharedPath);
      Map<String, dynamic> data = {'merchants': [], 'products': [], 'orders': []};
      if (await file.exists()) {
        final content = await file.readAsString();
        if (content.isNotEmpty) data = jsonDecode(content);
      }

      final List orders = data['orders'] ?? [];
      final newOrder = {
        'id': 'REZ${DateTime.now().millisecondsSinceEpoch % 10000}',
        'customerName': 'Customer_Guest',
        'items': items.map((item) => {
          'name': item.product.name,
          'price': item.product.price,
          'quantity': item.quantity,
          'merchantId': 'M-1',
        }).toList(),
        'total': total,
        'paymentMethod': paymentMethod,
        'status': 'Pending',
        'timestamp': DateTime.now().toIso8601String(),
      };

      orders.add(newOrder);
      data['orders'] = orders;
      await file.writeAsString(jsonEncode(data));
      _orders = orders;
      notifyListeners();
      debugPrint('REZEH LOG: Order placed and saved to shared database.');
    } catch (e) {
      debugPrint('Error placing order: $e');
    }
  }

  bool _isProductFromMerchant(String pId, String mId, List raw) {
    final p = raw.firstWhere((x) => x['id'].toString() == pId, orElse: () => null);
    return p != null && p['merchantId'].toString() == mId;
  }

  IconData _getIconForCategory(String? cat) {
    if (cat == 'Prepared') return Icons.lunch_dining;
    if (cat == 'Fresh Food') return Icons.bakery_dining;
    return Icons.shopping_basket;
  }
}

final dataRepository = DataRepository();
