import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'homepage.dart';
import 'view_details.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  List<Product> _favoriteProducts = [];
  
  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }
  
  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    
    final favoriteNames = prefs.getStringList('favorites') ?? [];
    
    final products = favoriteNames.map((name) {
      final index = int.tryParse(name.replaceAll(RegExp(r'[^0-9]'), '')) ?? 1;
      return Product(
        name: name,
        price: '\$1',
        description: 'TESTING',
        imagePath: 'assets/drink$index.png',
      );
    }).toList();
    
    setState(() => _favoriteProducts = products);
  }
  
  Future<void> _removeFavorite(String productName) async {
    final prefs = await SharedPreferences.getInstance();
    
    final favoriteKey = 'favorites';
    List<String> favorites = prefs.getStringList(favoriteKey) ?? [];
    favorites.remove(productName);
    await prefs.setStringList(favoriteKey, favorites);
    _loadFavorites();
  }

  Widget _buildProductCard(Product product) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ViewDetails(product: product))).then((_) => _loadFavorites()),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    product.imagePath,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey[200],
                      child: const Icon(Icons.local_drink, size: 50, color: Colors.grey),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 4),
              Text(product.price, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue)),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => _removeFavorite(product.name),
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 36), backgroundColor: Colors.red),
                child: const Text('Remove'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FAVOURITES'), automaticallyImplyLeading: false),
      body: Column(
        children: [
          // Banner Image
          Container(
            width: double.infinity,
            height: 120,
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              image: const DecorationImage(
                image: AssetImage('assets/bannerimg.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Expanded(
            child: _favoriteProducts.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.favorite_border, size: 80, color: Colors.grey),
                        SizedBox(height: 20),
                        Text('No favorite drinks yet', style: TextStyle(fontSize: 20, color: Colors.grey)),
                      ],
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.all(16),
                    child: GridView.builder(
                      itemCount: _favoriteProducts.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2, 
                        crossAxisSpacing: 16, 
                        mainAxisSpacing: 16, 
                        childAspectRatio: 0.8
                      ),
                      itemBuilder: (context, index) => _buildProductCard(_favoriteProducts[index]),
                    ),
                  ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        onTap: (index) {
          if (index == 2) return;
          final routes = ['/home', '/profile', '/cart', '/about'];
          Navigator.pushReplacementNamed(context, routes[index]);
        },
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'HOME'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'MY PROFILE'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'FAVOURITES'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'MY CART'),
          BottomNavigationBarItem(icon: Icon(Icons.info), label: 'ABOUT'),
        ],
      ),
    );
  }
}