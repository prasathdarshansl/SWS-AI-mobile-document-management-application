import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:document_management_app/config/api_config.dart';
import 'package:document_management_app/models/models.dart';

class DocumentProvider with ChangeNotifier {
  List<Document> _documents = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Document> get documents => _documents;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchDocuments() async {
    _isLoading = true;
    notifyListeners();

    try {
      _errorMessage = null;
      final response = await http.get(ApiConfig.uri('/api/documents'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        _documents = data.map((item) => Document.fromJson(item as Map<String, dynamic>)).toList();
      } else {
        _errorMessage = 'Could not load documents (${response.statusCode}).';
      }
    } catch (e) {
      _errorMessage = 'Backend is not reachable at ${ApiConfig.baseUrl}.';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> deleteDocument(String id) async {
    try {
      final response = await http.delete(ApiConfig.uri('/api/documents/$id'));
      if (response.statusCode == 200) {
        _documents.removeWhere((doc) => doc.id == id);
        notifyListeners();
      }
    } catch (e) {
      // Error handling
    }
  }
}
