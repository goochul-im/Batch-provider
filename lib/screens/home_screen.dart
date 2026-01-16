import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:desktop_drop/desktop_drop.dart';
import '../providers/batch_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/sidebar.dart';
import '../widgets/batch_item_card.dart';
import '../widgets/add_item_dialog.dart';
import '../widgets/execution_output_dialog.dart';
import '../models/batch_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isDragging = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          const Sidebar(),

          // Main content
          Expanded(
            child: DropTarget(
              onDragDone: (details) async {
                final provider = context.read<BatchProvider>();
                for (final file in details.files) {
                  if (file.path.endsWith('.bat') || file.path.endsWith('.cmd')) {
                    await provider.importBatchFile(file.path);
                  }
                }
              },
              onDragEntered: (details) => setState(() => _isDragging = true),
              onDragExited: (details) => setState(() => _isDragging = false),
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.terminalBackground,
                  border: _isDragging
                      ? Border.all(color: AppTheme.terminalGreen, width: 2)
                      : null,
                ),
                child: Column(
                  children: [
                    // Header
                    _buildHeader(),

                    // Content
                    Expanded(
                      child: _buildContent(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddItemDialog(context),
        backgroundColor: AppTheme.terminalGreen,
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: AppTheme.terminalSurface,
        border: Border(
          bottom: BorderSide(color: AppTheme.terminalBorder),
        ),
      ),
      child: Row(
        children: [
          // Title
          Consumer<BatchProvider>(
            builder: (context, provider, child) {
              final category = provider.getCategoryById(provider.selectedCategoryId);
              return Row(
                children: [
                  const Icon(Icons.terminal, color: AppTheme.terminalGreen, size: 24),
                  const SizedBox(width: 12),
                  Text(
                    category?.name ?? 'All Commands',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.terminalWhite,
                    ),
                  ),
                ],
              );
            },
          ),

          const Spacer(),

          // Search bar
          SizedBox(
            width: 300,
            height: 36,
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                context.read<BatchProvider>().setSearchQuery(value);
              },
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Search commands...',
                prefixIcon: const Icon(Icons.search, size: 18),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 16),
                        onPressed: () {
                          _searchController.clear();
                          context.read<BatchProvider>().setSearchQuery('');
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Favorites toggle
          Consumer<BatchProvider>(
            builder: (context, provider, child) {
              return IconButton(
                icon: Icon(
                  provider.showOnlyFavorites ? Icons.star : Icons.star_border,
                  color: provider.showOnlyFavorites
                      ? AppTheme.terminalYellow
                      : AppTheme.terminalGray,
                ),
                tooltip: 'Show favorites only',
                onPressed: () {
                  provider.setShowOnlyFavorites(!provider.showOnlyFavorites);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Consumer<BatchProvider>(
      builder: (context, provider, child) {
        final items = provider.items;

        if (items.isEmpty) {
          return _buildEmptyState();
        }

        return Padding(
          padding: const EdgeInsets.all(20),
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 280,
              childAspectRatio: 1.4,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              return BatchItemCard(
                item: items[index],
                onRun: () => _runItem(items[index]),
                onRunInTerminal: () => _runItemInTerminal(items[index]),
                onEdit: () => _showEditItemDialog(context, items[index]),
                onDelete: () => _deleteItem(items[index]),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.terminal,
            size: 80,
            color: AppTheme.terminalGray.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 24),
          const Text(
            'No commands yet',
            style: TextStyle(
              fontSize: 20,
              color: AppTheme.terminalGray,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add a batch file or command to get started',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.terminalGray.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'or drag and drop .bat/.cmd files here',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.terminalGray.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () => _showAddItemDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Add Command'),
          ),
        ],
      ),
    );
  }

  void _showAddItemDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const AddItemDialog(),
    );
  }

  void _showEditItemDialog(BuildContext context, BatchItem item) {
    showDialog(
      context: context,
      builder: (context) => AddItemDialog(editItem: item),
    );
  }

  Future<void> _runItem(BatchItem item) async {
    final provider = context.read<BatchProvider>();
    final result = await provider.executeItem(item);

    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => ExecutionOutputDialog(
          itemName: item.name,
          result: result,
        ),
      );
    }
  }

  Future<void> _runItemInTerminal(BatchItem item) async {
    final provider = context.read<BatchProvider>();
    await provider.executeItemInTerminal(item);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Opened "${item.name}" in terminal'),
          backgroundColor: AppTheme.terminalSurface,
        ),
      );
    }
  }

  Future<void> _deleteItem(BatchItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Command'),
        content: Text('Are you sure you want to delete "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.terminalRed,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<BatchProvider>().deleteBatchItem(item.id);
    }
  }
}
