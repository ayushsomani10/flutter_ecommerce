import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';

class ProductDetailsPage extends StatefulWidget {
  final Product product;

  ProductDetailsPage({required this.product});

  @override
  _ProductDetailsPageState createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final product = widget.product;

    return Scaffold(
      appBar: AppBar(
        title: Text(product.title),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Image.network(
                product.imageUrl,
                height: 200,
                errorBuilder: (context, error, stackTrace) =>
                    Icon(Icons.broken_image, size: 200, color: Colors.grey),
              ),
            ),
            SizedBox(height: 16),
            Text(product.title,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text("\$${product.price.toStringAsFixed(2)}",
                style: TextStyle(fontSize: 18, color: Colors.green)),
            SizedBox(height: 8),
            Text(
              product.inStock ? "In Stock" : "Out of Stock",
              style: TextStyle(
                fontSize: 16,
                color: product.inStock ? Colors.green : Colors.red,
              ),
            ),
            SizedBox(height: 16),
            Text(product.description),
            SizedBox(height: 20),

            
            Row(
              children: [
                Text("Quantity:", style: TextStyle(fontSize: 16)),
                SizedBox(width: 10),
                IconButton(
                  icon: Icon(Icons.remove),
                  onPressed: _quantity > 1
                      ? () => setState(() => _quantity--)
                      : null,
                ),
                Text("$_quantity", style: TextStyle(fontSize: 16)),
                IconButton(
                  icon: Icon(Icons.add),
                  onPressed: () => setState(() => _quantity++),
                ),
              ],
            ),
            SizedBox(height: 20),

            /// Add to Cart Button
            ElevatedButton.icon(
              onPressed: () {
                for (int i = 0; i < _quantity; i++) {
                  cartProvider.addToCart(product);
                }
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text("${product.title} added to cart")));
              },
              icon: Icon(Icons.shopping_cart),
              label: Text("Add to Cart"),
              style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50)),
            ),

            SizedBox(height: 30),
            Text("User Reviews",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Divider(),

            /// Static reviews
            _buildReview("Ayush", "Great product, loved the quality!", 5),
            _buildReview("Kashav", "Worth the price!", 4),
            _buildReview("Rohit", "Not bad, delivery was slow.", 3),
          ],
        ),
      ),
    );
  }

  Widget _buildReview(String name, String comment, int rating) {
    return ListTile(
      leading: CircleAvatar(child: Text(name[0])),
      title: Row(
        children: [
          Text(name, style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(width: 8),
          Row(
            children: List.generate(
              5,
              (index) => Icon(
                index < rating ? Icons.star : Icons.star_border,
                color: Colors.amber,
                size: 18,
              ),
            ),
          )
        ],
      ),
      subtitle: Text(comment),
    );
  }
}
