import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

class ApiService {
  final String _baseUrl = 'https://fakestoreapi.com/products';

  Future<List<Product>> getAllProducts() async {
    final response = await http.get(Uri.parse(_baseUrl));
    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil data!');
    }

    final List<dynamic> jsonList = json.decode(response.body);
    return jsonList
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
