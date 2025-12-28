import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/transaction_model.dart';

class ApiService {
  static final String baseUrl = '${dotenv.env['API_BASE_URL']!}/transactions';

  static const headers = {'Content-Type': 'application/json'};

  /// GET ALL
  static Future<List<TransactionModel>> getTransactions() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode != 200) {
      throw Exception('Failed to load transactions');
    }

    final List data = json.decode(response.body);

    final transactions = data.map((e) => TransactionModel.fromJson(e)).toList();

    // SORT: terbaru di atas

    // SORT: transaksi terbaru berdasarkan tanggal transaksi
    transactions.sort((a, b) => b.date.compareTo(a.date));

    return transactions;
  }

  /// GET BY ID
  static Future<TransactionModel> getTransactionById(String id) async {
    final response = await http.get(Uri.parse('$baseUrl/$id'));

    if (response.statusCode != 200) {
      throw Exception('Transaction not found');
    }

    final data = json.decode(response.body);
    return TransactionModel.fromJson(data);
  }

  /// CREATE
  static Future<TransactionModel> createTransaction(
    TransactionModel transaction,
  ) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: headers,
      body: json.encode(transaction.toJson()),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Failed to create transaction');
    }

    final data = json.decode(response.body);
    return TransactionModel.fromJson(data);
  }

  /// UPDATE
  static Future<TransactionModel> updateTransaction(
    String id,
    TransactionModel transaction,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: headers,
      body: json.encode(transaction.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update transaction');
    }

    final data = json.decode(response.body);
    return TransactionModel.fromJson(data);
  }

  /// DELETE
  static Future<void> deleteTransaction(String id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete transaction');
    }
  }
}
