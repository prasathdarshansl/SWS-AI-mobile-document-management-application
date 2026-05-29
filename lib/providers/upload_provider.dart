import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:document_management_app/models/models.dart';

class UploadProvider with ChangeNotifier {
  final List<UploadTask> _tasks = [];
  bool _isBulkUploading = false;

  List<UploadTask> get tasks => _tasks;
  bool get isBulkUploading => _isBulkUploading;

  Future<void> pickAndUpload() async {
    FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      allowMultiple: true,
    );

    if (result == null) return;

    final files = result.files
        .where((file) => file.path != null)
        .map((file) => (file: File(file.path!), name: file.name))
        .toList();

    if (files.length > 3) {
      _isBulkUploading = true;
      notifyListeners();
    }

    for (var file in files) {
      final task = UploadTask(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        filename: file.name,
      );
      _tasks.add(task);
      notifyListeners();
      _startUpload(task, file.file);
    }
  }

  Future<void> _startUpload(UploadTask task, File file) async {
    task.status = 'uploading';
    notifyListeners();

    // Simulate progress
    for (int i = 0; i <= 100; i += 10) {
      await Future.delayed(const Duration(milliseconds: 300));
      task.progress = i / 100;
      notifyListeners();
    }

    try {
      // Actual upload to backend
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('http://10.39.14.177:3000/api/upload'),
      );
      request.files.add(await http.MultipartFile.fromPath('files', file.path));

      var response = await request.send();

      if (response.statusCode == 200) {
        task.status = 'complete';
      } else {
        task.status = 'failed';
      }
    } catch (e) {
      task.status = 'failed';
    }

    // Check if all in batch are done
    if (_tasks.every((t) => t.status == 'complete' || t.status == 'failed')) {
      _isBulkUploading = false;
    }
    notifyListeners();
  }

  void clearQueue() {
    _tasks.clear();
    notifyListeners();
  }
}
