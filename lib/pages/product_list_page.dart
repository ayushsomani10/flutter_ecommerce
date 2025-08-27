import 'package:demo/cart_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../providers/cart_provider.dart';
import '../pages/product_details_page.dart';

class ProductListPage extends StatefulWidget {
  @override
  _ProductListPageState createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  List<Product> _products = [];
  List<Product> _filteredProducts = [];
  int _start = 0;
  final int _limit = 20;
  bool _isLoading = false;
  final ScrollController _scrollController = ScrollController();

  String _searchQuery = "";
  String _filterOption = "none"; // none | low_to_high | high_to_low

  @override
  void initState() {
    super.initState();
    _fetchProducts();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        _fetchProducts();
      }
    });
  }

  Future<void> _fetchProducts({bool refresh = false}) async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    if (refresh) {
      _start = 0;
      _products.clear();
    }

    List<Product> newProducts = await ApiService.fetchProducts(_start, _limit);
    setState(() {
      _products.addAll(newProducts);
      _start += _limit;
      _applyFilters(); // ✅ ensure filters apply right after fetching
      _isLoading = false;
    });
  }

  void _applyFilters() {
    List<Product> temp = List.from(_products); // ✅ safe copy

    
    if (_searchQuery.isNotEmpty) {
      temp = temp
          .where((p) =>
              p.title.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    
    if (_filterOption == "low_to_high") {
      temp.sort((a, b) => a.price.compareTo(b.price));
    } else if (_filterOption == "high_to_low") {
      temp.sort((a, b) => b.price.compareTo(a.price));
    }

    setState(() {
      _filteredProducts = temp;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text("E-commerce Store"),
        actions: [
          
          IconButton(
            icon: Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: ProductSearchDelegate(
                  products: _products,
                  onSelected: (query) {
                    setState(() {
                      _searchQuery = query;
                      _applyFilters();
                    });
                  },
                ),
              );
            },
          ),

          
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                _filterOption = value;
                _applyFilters();
              });
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: "none", child: Text("No Filter")),
              PopupMenuItem(value: "low_to_high", child: Text("Price: Low → High")),
              PopupMenuItem(value: "high_to_low", child: Text("Price: High → Low")),
            ],
            icon: Icon(Icons.filter_list),
          ),

         
          Stack(
            children: [
              IconButton(
                icon: Icon(Icons.shopping_cart),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => CartScreen()),
                  );
                },
              ),
              if (cartProvider.cartCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: CircleAvatar(
                    radius: 10,
                    backgroundColor: Colors.red,
                    child: Text(
                      cartProvider.cartCount.toString(),
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                )
            ],
          )
        ],
      ),

      body: RefreshIndicator(
        onRefresh: () => _fetchProducts(refresh: true),
        child: GridView.builder(
          controller: _scrollController,
          padding: EdgeInsets.all(10),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.75,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: _filteredProducts.length,
          itemBuilder: (context, index) {
            final product = _filteredProducts[index];
            return InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductDetailsPage(product: product),
                  ),
                );
              },
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    
                    ClipRRect(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(12)),
                      child: Image.network(
                        product.imageUrl.isNotEmpty
                            ? product.imageUrl
                            : "https://via.placeholder.com/150",
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.network(
                            "https://via.placeholder.com/150",
                            height: 120,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          );
                        },
                      ),
                    ),

                    SizedBox(height: 8),

                    
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text(
                        product.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),

                    
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text(
                        "\$${product.price.toStringAsFixed(2)}",
                        style: TextStyle(color: Colors.green, fontSize: 14),
                      ),
                    ),

                    Spacer(),

                   
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: ElevatedButton(
                        onPressed: () {
                          cartProvider.addToCart(product);
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: Size(double.infinity, 36),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text("Add to Cart"),
                      ),
                    )
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}


class ProductSearchDelegate extends SearchDelegate<String> {
  final List<Product> products;
  final Function(String) onSelected;

  ProductSearchDelegate({required this.products, required this.onSelected});

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: Icon(Icons.clear),
          onPressed: () => query = '',
        )
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.arrow_back),
      onPressed: () => close(context, ""),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final results = products
        .where((p) => p.title.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final product = results[index];
        return ListTile(
          leading: Image.network(
            product.imageUrl.isNotEmpty
                ? product.imageUrl
                : "https://via.placeholder.com/150",
            width: 40,
            height: 40,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                Icon(Icons.image_not_supported, size: 40, color: Colors.grey),
          ),
          title: Text(product.title),
          subtitle: Text("\$${product.price.toStringAsFixed(2)}"),
          onTap: () {
            onSelected(query);
            close(context, query);
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = products
        .where((p) => p.title.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return ListView.builder(
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final product = suggestions[index];
        return ListTile(
          leading: Image.network(
            product.imageUrl.isNotEmpty
                ? product.imageUrl
                : "https://via.placeholder.com/150",
            width: 40,
            height: 40,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                Icon(Icons.image_not_supported, size: 40, color: Colors.grey),
          ),
          title: Text(product.title),
          onTap: () {
            query = product.title;
            showResults(context);
          },
        );
      },
    );
  }
}
