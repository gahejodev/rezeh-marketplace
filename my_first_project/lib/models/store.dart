import 'product.dart';

class Store {
  final String id;
  final String name;
  final String category;
  final String rating;
  final String deliveryTime;
  final String? imageUrl;
  final List<Product> menu;
  final bool isFreeDelivery;

  Store({
    required this.id, required this.name, required this.category,
    required this.rating, required this.deliveryTime, this.imageUrl,
    required this.menu, this.isFreeDelivery = true,
  });
}
