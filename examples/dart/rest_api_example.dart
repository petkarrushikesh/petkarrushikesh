/// REST API example: model classes + error handling in pure Dart.
///
/// This is a small, dependency-free version of the pattern I use in Flutter
/// apps: decode JSON into a typed model, keep HTTP failures separate from
/// parsing failures, and return a result the UI can turn into
/// loading / data / empty / error states instead of throwing everywhere.
///
/// Run: dart run examples/dart/rest_api_example.dart

import 'dart:convert';

/// A typed model for one API item, with defensive parsing.
class Product {
  const Product({required this.id, required this.name, required this.price});

  final int id;
  final String name;
  final double price;

  factory Product.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final price = json['price'];
    if (id is! int || name is! String || price is! num) {
      throw FormatException('Unexpected product shape: $json');
    }
    return Product(id: id, name: name, price: price.toDouble());
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'price': price};

  @override
  String toString() => 'Product(id: $id, name: $name, price: $price)';
}

/// Failures the UI should handle differently.
sealed class ApiFailure {
  const ApiFailure(this.message);
  final String message;
}

class HttpFailure extends ApiFailure {
  const HttpFailure(this.statusCode) : super('Server error');
  final int statusCode;
}

class ParseFailure extends ApiFailure {
  const ParseFailure(super.message);
}

class NetworkFailure extends ApiFailure {
  const NetworkFailure(super.message);
}

/// Minimal result type: either data or a typed failure.
sealed class Result<T> {
  const Result();
}

class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

class Err<T> extends Result<T> {
  const Err(this.failure);
  final ApiFailure failure;
}

/// Stands in for an HTTP GET so the example runs without a network or
/// an http package. In a Flutter app this would call the real endpoint
/// (with a timeout) and return the status code + body.
typedef Fetcher = Future<({int statusCode, String body})> Function(Uri uri);

Future<Result<List<Product>>> fetchProducts(Fetcher fetcher) async {
  final ({int statusCode, String body}) response;
  try {
    response = await fetcher(Uri.parse('https://example.com/api/products'));
  } catch (e) {
    return Err(NetworkFailure('Could not reach the server: $e'));
  }

  if (response.statusCode != 200) {
    return Err(HttpFailure(response.statusCode));
  }

  try {
    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      return const Err(ParseFailure('Expected a JSON list of products'));
    }
    final products = decoded
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
    return Ok(products);
  } on FormatException catch (e) {
    return Err(ParseFailure(e.message));
  }
}

Future<void> main() async {
  // 1) Success: valid JSON becomes typed models (empty list = empty state).
  final ok = await fetchProducts(
    (_) async => (
      statusCode: 200,
      body: '[{"id":1,"name":"Notebook","price":199.0},'
          '{"id":2,"name":"Pen","price":49}]',
    ),
  );
  assert(ok is Ok<List<Product>> && ok.value.length == 2);
  assert((ok as Ok<List<Product>>).value.first.toJson()['name'] == 'Notebook');

  // 2) HTTP error is reported with its status code, not a crash.
  final httpError =
      await fetchProducts((_) async => (statusCode: 500, body: 'oops'));
  assert(httpError is Err<List<Product>> &&
      (httpError as Err<List<Product>>).failure is HttpFailure);

  // 3) Malformed JSON is a parse failure the UI can show as an error state.
  final badJson =
      await fetchProducts((_) async => (statusCode: 200, body: 'not json'));
  assert(badJson is Err<List<Product>> &&
      (badJson as Err<List<Product>>).failure is ParseFailure);

  // 4) A thrown network error is caught, not propagated to the UI.
  final offline = await fetchProducts((_) async => throw Exception('offline'));
  assert(offline is Err<List<Product>> &&
      (offline as Err<List<Product>>).failure is NetworkFailure);

  print('All REST API example checks passed.');
}
