import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:document_management_app/config/api_config.dart';
import 'package:document_management_app/models/models.dart';

class UploadProvider with ChangeNotifier {
  final List<UploadTask> _tasks = [];
  bool _isBulkUploading = false;
  String? _errorMessage;

  List<UploadTask> get tasks => _tasks;
  bool get isBulkUploading => _isBulkUploading;
  String? get errorMessage => _errorMessage;

  Future<void> pickAndUpload() async {
    FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.any,
      allowMultiple: true,
    );

    if (result == null) return;

    final files = result.files
        .where((file) => file.path != null)
        .map((file) => (file: File(file.path!), name: file.name, size: file.size))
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

      if (file.size > 20 * 1024 * 1024) {
        task.status = 'failed';
        _errorMessage = '${file.name} is larger than 20 MB.';
        notifyListeners();
        continue;
      }

      _startUpload(task, file.file);
    }
  }

  Future<void> _startUpload(UploadTask task, File file) async {
    task.status = 'uploading';
    task.progress = 0.05;
    _errorMessage = null;
    notifyListeners();

    try {
      var request = http.MultipartRequest(
        'POST',
        ApiConfig.uri('/api/upload'),
      );
      request.files.add(await http.MultipartFile.fromPath('files', file.path));

      var response = await request.send();
      task.progress = 0.75;
      notifyListeners();

      if (response.statusCode == 200) {
        final body = await response.stream.bytesToString();
        final uploadedId = body.isNotEmpty
            ? RegExp(r'"id"\s*:\s*"([^"]+)"').firstMatch(body)?.group(1)
            : null;
        if (uploadedId != null) {
          await _waitForProcessing(uploadedId, task);
        } else {
          task.status = 'complete';
          task.progress = 1;
        }
      } else {
        task.status = 'failed';
        _errorMessage = 'Upload failed (${response.statusCode}).';
      }
    } catch (e) {
      task.status = 'failed';
      _errorMessage = 'Backend is not reachable at ${ApiConfig.baseUrl}.';
    }

    // Check if all in batch are done
    if (_tasks.every((t) => t.status == 'complete' || t.status == 'failed')) {
      _isBulkUploading = false;
    }
    notifyListeners();
  }

  void clearQueue() {
    _tasks.clear();
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> _waitForProcessing(String id, UploadTask task) async {
    for (var attempt = 0; attempt < 20; attempt++) {
      await Future.delayed(const Duration(milliseconds: 500));
      final response = await http.get(ApiConfig.uri('/api/upload/$id/status'));
      if (response.statusCode == 200 && response.body.contains('"complete"')) {
        task.status = 'complete';
        task.progress = 1;
        return;
      }

      task.progress = 0.75 + (attempt + 1) * 0.01;
      notifyListeners();
    }

    task.status = 'failed';
    _errorMessage = '${task.filename} is still processing. Try refreshing the library.';
  }
}
