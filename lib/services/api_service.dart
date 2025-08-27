import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  
  static const String _base = 'http://192.168.1.17:4000'; 
  // static const String _base = 'http://10.0.2.2:4000';   // Android Emulator
  // static const String _base = 'http://localhost:4000';  // iOS Simulator

  static Future<List<Product>> fetchProducts(
    int start,
    int limit, {
    String? q,
    String? category,
    String? sort,
    double? priceMin,
    double? priceMax,
  }) async {
    final params = {
      'start': '$start',
      'limit': '$limit',
      if (q != null && q.isNotEmpty) 'q': q,
      if (category != null && category.isNotEmpty) 'category': category,
      if (sort != null && sort.isNotEmpty) 'sort': sort,
      if (priceMin != null) 'priceMin': '$priceMin',
      if (priceMax != null) 'priceMax': '$priceMax',
    };

    final query = params.entries
        .map((e) =>
            '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent(e.value)}')
        .join('&');

    final url = Uri.parse('$_base/products?$query');

    final res = await http.get(url);
    if (res.statusCode != 200) throw Exception('Failed to load products');

    final json = jsonDecode(res.body);
    final list = json['data'] as List;
    return list.map((e) => Product.fromJson(e)).toList();
  }

  static Future<Product> fetchProductById(int id) async {
    final url = Uri.parse('$_base/products/$id');
    final res = await http.get(url);
    if (res.statusCode != 200) throw Exception('Not found');
    return Product.fromJson(jsonDecode(res.body));
  }

}
