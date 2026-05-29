import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:document_management_app/models/models.dart';

class DocumentProvider with ChangeNotifier {
  List<Document> _documents = [];
  bool _isLoading = false;

  List<Document> get documents => _documents;
  bool get isLoading => _isLoading;

  Future<void> fetchDocuments() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(Uri.parse('http://10.39.14.177:3000/api/documents'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        _documents = data.map((item) => Document.fromJson(item as Map<String, dynamic>)).toList();
      }
    } catch (e) {
      // Error handling
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> deleteDocument(String id) async {
    try {
      final response = await http.delete(Uri.parse('http://10.39.14.177:3000/api/documents/$id'));
      if (response.statusCode == 200) {
        _documents.removeWhere((doc) => doc.id == id);
        notifyListeners();
      }
    } catch (e) {
      // Error handling
    }
  }
}
