import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:document_management_app/providers/upload_provider.dart';
import 'package:document_management_app/providers/document_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uploadProvider = context.watch<UploadProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SWS AI Document Hub'),
        actions: [
          if (uploadProvider.tasks.isNotEmpty)
            TextButton(
              onPressed: () => uploadProvider.clearQueue(),
              child: const Text('Clear'),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Upload Zone
            GestureDetector(
              onTap: () => uploadProvider.pickAndUpload(),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 40),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.blue.withOpacity(0.2), style: BorderStyle.solid),
                ),
                child: Column(
                  children: [
                    Icon(Icons.cloud_upload_outlined, size: 48, color: theme.primaryColor),
                    const SizedBox(height: 16),
                    Text(
                      'Drop files here or click to browse',
                      style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Any file type · Up to 20 MB per file',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildButton(context, 'Single file'),
                        const SizedBox(width: 12),
                        _buildButton(context, 'Bulk upload'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Try 4+ files to trigger notifications',
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.primaryColor),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Bulk Upload Banner
            if (uploadProvider.isBulkUploading)
              Container(
                margin: const EdgeInsets.only(bottom: 24),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.primaryColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Uploading ${uploadProvider.tasks.where((t) => t.status != 'complete').length} files in background…',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),

            // Upload Queue
            if (uploadProvider.tasks.isNotEmpty) ...[
              Text(
                'Upload Queue',
                style: theme.textTheme.displayLarge?.copyWith(fontSize: 20),
              ),
              const SizedBox(height: 16),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: uploadProvider.tasks.length,
                itemBuilder: (context, index) {
                  final task = uploadProvider.tasks[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.picture_as_pdf, color: Colors.red, size: 24),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  task.filename,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              _buildStatusBadge(task.status),
                            ],
                          ),
                          if (task.status == 'uploading') ...[
                            const SizedBox(height: 12),
                            LinearProgressIndicator(
                              value: task.progress,
                              backgroundColor: Colors.grey[200],
                              color: theme.primaryColor,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            const SizedBox(height: 8),
                            Text('${(task.progress * 100).toInt()}% uploaded', style: theme.textTheme.bodyMedium),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],

            // Quick Library Refresh Tip
            if (uploadProvider.tasks.any((t) => t.status == 'complete'))
               Padding(
                 padding: const EdgeInsets.only(top: 16),
                 child: OutlinedButton.icon(
                   onPressed: () => context.read<DocumentProvider>().fetchDocuments(),
                   icon: const Icon(Icons.refresh),
                   label: const Text('Refresh Library'),
                 ),
               ),
          ],
        ),
      ),
    );
  }

  Widget _buildButton(BuildContext context, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status) {
      case 'complete': color = Colors.green; break;
      case 'failed': color = Colors.red; break;
      case 'uploading': color = Colors.blue; break;
      default: color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}
