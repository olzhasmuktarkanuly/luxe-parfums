import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../utils/money.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ProductApiService {
  static const String _baseUrl = 'https://fakestoreapi.com/products';
  static const Duration _timeout = Duration(seconds: 10);

  Future<List<Product>> fetchProducts() async {
    final decoded = await _getJson(_baseUrl);
    if (decoded is! List) {
      throw const ApiException('Сервер вернул некорректные данные.');
    }
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(_parse)
        .toList();
  }

  Future<Product> fetchProductById(String id) async {
    final decoded = await _getJson('$_baseUrl/$id');
    if (decoded is! Map<String, dynamic>) {
      throw const ApiException('Товар не найден.', statusCode: 404);
    }
    return _parse(decoded);
  }

  /// API отдаёт цену в долларах — переводим в тенге и только потом парсим.
  /// В кеше и корзине цена уже хранится в тенге, поэтому fromJson её не трогает.
  static Product _parse(Map<String, dynamic> json) {
    final usd = (json['price'] as num?)?.toDouble() ?? 0.0;
    return Product.fromJson({
      ...json,
      'price': (usd * Money.kztPerUsd).roundToDouble(),
    });
  }

  Future<dynamic> _getJson(String url) async {
    try {
      final response = await http.get(Uri.parse(url)).timeout(_timeout);

      switch (response.statusCode) {
        case 200:
          return jsonDecode(response.body);
        case 404:
          throw const ApiException('Товары не найдены (404).',
              statusCode: 404);
        default:
          if (response.statusCode >= 500) {
            throw ApiException(
              'Ошибка сервера (${response.statusCode}). Попробуйте позже.',
              statusCode: response.statusCode,
            );
          }
          throw ApiException(
            'Неожиданный ответ сервера (${response.statusCode}).',
            statusCode: response.statusCode,
          );
      }
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
          'Сервер не ответил за 10 секунд. Проверьте интернет.');
    } on SocketException {
      // Нет сети: телефон не смог открыть соединение с сервером.
      throw const ApiException(
          'Нет подключения к интернету. Включите его и нажмите «Повторить».');
    } on http.ClientException {
      throw const ApiException(
          'Нет подключения к интернету. Включите его и нажмите «Повторить».');
    } on FormatException {
      throw const ApiException('Сервер вернул некорректные данные.');
    } catch (_) {
      throw const ApiException('Что-то пошло не так. Попробуйте ещё раз.');
    }
  }
}
