import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:document_management_app/providers/document_provider.dart';

class DocumentLibraryScreen extends StatefulWidget {
  const DocumentLibraryScreen({super.key});

  @override
  State<DocumentLibraryScreen> createState() => _DocumentLibraryScreenState();
}

class _DocumentLibraryScreenState extends State<DocumentLibraryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DocumentProvider>().fetchDocuments();
    });
  }

  @override
  Widget build(BuildContext context) {
    final docProvider = context.watch<DocumentProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Document Library'),
        actions: [
          IconButton(
            onPressed: () => docProvider.fetchDocuments(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: docProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : docProvider.documents.isEmpty
              ? _buildEmptyState(theme)
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: docProvider.documents.length,
                  itemBuilder: (context, index) {
                    final doc = docProvider.documents[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: ListTile(
                        leading: const Icon(Icons.picture_as_pdf, color: Colors.blue, size: 32),
                        title: Text(doc.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                          '${(doc.size / 1024).toStringAsFixed(1)} KB • ${DateFormat('MMM dd, yyyy').format(DateTime.parse(doc.date))}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => docProvider.deleteDocument(doc.id),
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.folder_open, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text('No documents yet', style: theme.textTheme.displayLarge?.copyWith(fontSize: 20)),
          const SizedBox(height: 8),
          Text(
            'Upload files in the first tab — they\'ll appear here once complete',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
