import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:document_management_app/providers/document_provider.dart';
import 'package:document_management_app/providers/notification_provider.dart';
import 'package:document_management_app/providers/upload_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _completedUploads = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DocumentProvider>().fetchDocuments();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final completed = context
        .watch<UploadProvider>()
        .tasks
        .where((task) => task.status == 'complete')
        .length;

    if (completed > _completedUploads) {
      _completedUploads = completed;
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          context.read<DocumentProvider>().fetchDocuments();
          context.read<NotificationProvider>().fetchUnreadCount();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final uploadProvider = context.watch<UploadProvider>();
    final documentProvider = context.watch<DocumentProvider>();
    final unreadCount = context.watch<NotificationProvider>().unreadCount;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: TextButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.arrow_back, size: 18),
          label: const Text('Back'),
          style: TextButton.styleFrom(
            foregroundColor: AppThemeColors.muted,
            padding: const EdgeInsets.only(left: 12),
          ),
        ),
        leadingWidth: 92,
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(7),
              ),
              child: const Icon(Icons.upload_file, color: Colors.white, size: 17),
            ),
            const SizedBox(width: 8),
            const Flexible(child: Text('SWS AI Document Hub')),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text(unreadCount.toString()),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: documentProvider.fetchDocuments,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
          children: [
            _UploadPanel(uploadProvider: uploadProvider),
            if (uploadProvider.errorMessage != null) ...[
              const SizedBox(height: 14),
              _InlineMessage(
                icon: Icons.error_outline,
                color: Colors.red,
                text: uploadProvider.errorMessage!,
              ),
            ],
            if (uploadProvider.tasks.isNotEmpty) ...[
              const SizedBox(height: 18),
              _UploadQueue(uploadProvider: uploadProvider),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                Text(
                  'Document Library',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Refresh',
                  onPressed: documentProvider.fetchDocuments,
                  icon: const Icon(Icons.refresh, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (documentProvider.errorMessage != null)
              _InlineMessage(
                icon: Icons.cloud_off_outlined,
                color: Colors.orange,
                text: documentProvider.errorMessage!,
              )
            else if (documentProvider.isLoading)
              const SizedBox(
                height: 190,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (documentProvider.documents.isEmpty)
              const _EmptyLibrary()
            else
              ...documentProvider.documents.map(
                (doc) => _DocumentTile(
                  name: doc.name,
                  size: doc.size,
                  onDelete: () => documentProvider.deleteDocument(doc.id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _UploadPanel extends StatelessWidget {
  const _UploadPanel({required this.uploadProvider});

  final UploadProvider uploadProvider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: uploadProvider.pickAndUpload,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 44),
        decoration: BoxDecoration(
          color: const Color(0xFFFCFCFD),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppThemeColors.border),
        ),
        child: Column(
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.upload_file_outlined,
                color: Color(0xFF94A3B8),
                size: 34,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Drop files here or click to\nbrowse',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Any file type - Up to 20 MB per file',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            const Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _ModePill(text: 'Single file'),
                _ModePill(text: 'Bulk upload'),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF3FF),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'Try 4+ files to trigger notifications',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModePill extends StatelessWidget {
  const _ModePill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppThemeColors.ink,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _UploadQueue extends StatelessWidget {
  const _UploadQueue({required this.uploadProvider});

  final UploadProvider uploadProvider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Upload Queue',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: uploadProvider.clearQueue,
              child: const Text('Clear'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...uploadProvider.tasks.map((task) {
          final color = switch (task.status) {
            'complete' => Colors.green,
            'failed' => Colors.red,
            'uploading' => theme.colorScheme.primary,
            _ => Colors.grey,
          };

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppThemeColors.border),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.insert_drive_file_outlined, color: color),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        task.filename,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    _StatusBadge(status: task.status, color: color),
                  ],
                ),
                if (task.status == 'uploading') ...[
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: task.progress.clamp(0, 1),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ],
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status, required this.color});

  final String status;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _EmptyLibrary extends StatelessWidget {
  const _EmptyLibrary();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 210,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFCFCFD),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppThemeColors.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.inventory_2_outlined, size: 48, color: Color(0xFFD6DEE8)),
          const SizedBox(height: 16),
          Text(
            'No documents yet',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: AppThemeColors.muted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Upload files above - they will appear\nhere once complete',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: AppThemeColors.muted),
          ),
        ],
      ),
    );
  }
}

class _DocumentTile extends StatelessWidget {
  const _DocumentTile({
    required this.name,
    required this.size,
    required this.onDelete,
  });

  final String name;
  final int size;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppThemeColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.description_outlined, color: Color(0xFF2563EB)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text('${(size / 1024).toStringAsFixed(1)} KB'),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Delete',
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, color: Colors.red),
          ),
        ],
      ),
    );
  }
}

class _InlineMessage extends StatelessWidget {
  const _InlineMessage({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class AppThemeColors {
  static const Color ink = Color(0xFF1F2937);
  static const Color muted = Color(0xFF6B7280);
  static const Color border = Color(0xFFE5E7EB);
}
