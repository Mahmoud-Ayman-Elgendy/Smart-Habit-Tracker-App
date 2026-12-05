import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/quote.dart';

class QuoteService {
  Future<Quote> fetchQuote() async {
    final response = await http
        .get(Uri.parse('https://dummyjson.com/quotes/random'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final map = jsonDecode(response.body) as Map<String, dynamic>;
      return Quote.fromJson(map);
    }
    throw Exception('Failed to load quote (${response.statusCode})');
  }
}
