import 'package:flutter/material.dart';
import '../services/cart_provider.dart';
import '../services/data_repository.dart';
import '../models/store.dart';
import '../widgets/product_card.dart';
import 'cart_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => dataRepository.loadData());
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: dataRepository,
      builder: (context, child) {
        final stores = dataRepository.stores;
        return Scaffold(
          backgroundColor: const Color(0xFFFBFBFB),
          body: RefreshIndicator(
            onRefresh: () => dataRepository.loadData(),
            color: const Color(0xFFFF5722),
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              slivers: [
                _buildModernAppBar(),
                _buildConnectionBar(),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(25, 10, 25, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Assalam-o-Alaikum, 👋', style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                        const Text('REZEH Marketplace', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                      ],
                    ),
                  ),
                ),
                _buildHorizontalShops(stores),
                if (stores.isEmpty)
                  const SliverFillRemaining(
                    child: Center(child: Text('No shops active. Enable them in Admin!', style: TextStyle(color: Colors.grey))),
                  )
                else
                  ...stores.map((store) => SliverToBoxAdapter(
                    key: ValueKey('shop_sec_${store.id}'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle("${store.name} Specials 🍱"),
                        SizedBox(
                          height: 260,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            itemCount: store.menu.length,
                            itemBuilder: (context, i) => ProductCard(product: store.menu[i]),
                          ),
                        ),
                      ],
                    ),
                  )),
                const SliverToBoxAdapter(child: SizedBox(height: 150)),
              ],
            ),
          ),
          floatingActionButton: _buildFloatingBasket(context),
          floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        );
      },
    );
  }

  Widget _buildConnectionBar() {
    return SliverToBoxAdapter(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.black.withOpacity(0.05), borderRadius: BorderRadius.circular(8)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.hub_outlined, size: 12, color: Colors.grey),
            const SizedBox(width: 8),
            Text(dataRepository.statusMessage, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildModernAppBar() {
    return SliverAppBar(
      expandedHeight: 100,
      pinned: true,
      backgroundColor: Colors.white,
      elevation: 0,
      title: const Text('REZEH', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: Color(0xFFFF5722))),
      actions: [
        IconButton(icon: const Icon(Icons.sync, color: Colors.grey), onPressed: () => dataRepository.loadData()),
        IconButton(icon: const Icon(Icons.search_rounded, color: Colors.black87), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen()))),
        const SizedBox(width: 10),
      ],
    );
  }

  Widget _buildHorizontalShops(List<Store> stores) {
    if (stores.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle("Available Shops 🏪"),
          SizedBox(
            height: 130,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 15),
              itemCount: stores.length,
              itemBuilder: (context, index) {
                final store = stores[index];
                return Container(
                  width: 100,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    children: [
                      Container(
                        height: 85,
                        width: 85,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 15, offset: const Offset(0, 10))],
                          border: Border.all(color: const Color(0xFFFF5722).withAlpha(40), width: 2),
                        ),
                        child: ClipOval(child: Center(child: Icon(Icons.storefront_rounded, color: const Color(0xFFFF5722), size: 40))),
                      ),
                      const SizedBox(height: 10),
                      Text(store.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF1A1A1A)), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(25, 25, 25, 15),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
    );
  }

  Widget _buildFloatingBasket(BuildContext context) {
    return ListenableBuilder(
      listenable: cartProvider,
      builder: (context, child) {
        if (cartProvider.items.isEmpty) return const SizedBox.shrink();
        return Container(
          height: 60,
          margin: const EdgeInsets.only(left: 32, right: 32, bottom: 20),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withAlpha(40), blurRadius: 20, offset: const Offset(0, 10))],
          ),
          child: InkWell(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen())),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  const Icon(Icons.shopping_basket_rounded, color: Colors.white, size: 20),
                  const SizedBox(width: 15),
                  Text('${cartProvider.totalItems} Items', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                  const Spacer(),
                  Text('Rs. ${cartProvider.totalPrice.toInt()}', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)),
                  const SizedBox(width: 10),
                  const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 10),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
