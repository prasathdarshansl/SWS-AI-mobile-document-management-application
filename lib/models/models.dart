class Document {
  final String id;
  final String name;
  final int size;
  final String date;
  final String url;
  final String status;

  Document({
    required this.id,
    required this.name,
    required this.size,
    required this.date,
    required this.url,
    this.status = 'complete',
  });

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      id: json['id'],
      name: json['name'],
      size: json['size'],
      date: json['date'],
      url: json['url'],
      status: json['status'] ?? 'complete',
    );
  }
}

class AppNotification {
  final String id;
  final String message;
  final String type;
  final String timestamp;
  bool read;

  AppNotification({
    required this.id,
    required this.message,
    required this.type,
    required this.timestamp,
    required this.read,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'],
      message: json['message'],
      type: json['type'],
      timestamp: json['timestamp'],
      read: json['read'],
    );
  }
}

class UploadTask {
  final String id;
  final String filename;
  double progress;
  String status; // queued, uploading, complete, failed

  UploadTask({
    required this.id,
    required this.filename,
    this.progress = 0.0,
    this.status = 'queued',
  });
}
