import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/batch_provider.dart';
import '../theme/app_theme.dart';
import '../models/category.dart' as models;
import 'category_dialog.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      decoration: const BoxDecoration(
        color: AppTheme.sidebarBackground,
        border: Border(
          right: BorderSide(color: AppTheme.terminalBorder),
        ),
      ),
      child: Column(
        children: [
          // App title
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppTheme.terminalBorder),
              ),
            ),
            child: const Row(
              children: [
                Icon(Icons.code, color: AppTheme.terminalGreen, size: 24),
                SizedBox(width: 12),
                Text(
                  'Batch Provider',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.terminalWhite,
                  ),
                ),
              ],
            ),
          ),

          // Quick access section
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('Quick Access'),
                const SizedBox(height: 8),
                _buildQuickAccessItem(
                  context,
                  icon: Icons.apps,
                  label: 'All Commands',
                  isSelected: context.watch<BatchProvider>().selectedCategoryId == null,
                  onTap: () {
                    context.read<BatchProvider>().setSelectedCategory(null);
                  },
                ),
                _buildQuickAccessItem(
                  context,
                  icon: Icons.star,
                  label: 'Favorites',
                  iconColor: AppTheme.terminalYellow,
                  onTap: () {
                    final provider = context.read<BatchProvider>();
                    provider.setSelectedCategory(null);
                    provider.setShowOnlyFavorites(true);
                  },
                ),
                _buildQuickAccessItem(
                  context,
                  icon: Icons.history,
                  label: 'Recent',
                  onTap: () {
                    _showRecentDialog(context);
                  },
                ),
              ],
            ),
          ),

          const Divider(color: AppTheme.terminalBorder, height: 1),

          // Categories section
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildSectionTitle('Categories'),
                      IconButton(
                        icon: const Icon(Icons.add, size: 18),
                        onPressed: () => _showCategoryDialog(context),
                        tooltip: 'Add category',
                        constraints: const BoxConstraints(
                          minWidth: 28,
                          minHeight: 28,
                        ),
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Consumer<BatchProvider>(
                      builder: (context, provider, child) {
                        final categories = provider.categories;

                        if (categories.isEmpty) {
                          return Center(
                            child: Text(
                              'No categories',
                              style: TextStyle(
                                color: AppTheme.terminalGray.withValues(alpha: 0.7),
                                fontSize: 12,
                              ),
                            ),
                          );
                        }

                        return ListView.builder(
                          itemCount: categories.length,
                          itemBuilder: (context, index) {
                            final category = categories[index];
                            final isSelected = provider.selectedCategoryId == category.id;
                            final itemCount = provider.getItemCount(category.id);

                            return _buildCategoryItem(
                              context,
                              category: category,
                              isSelected: isSelected,
                              itemCount: itemCount,
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Footer
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppTheme.terminalBorder),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 14, color: AppTheme.terminalGray),
                const SizedBox(width: 8),
                Consumer<BatchProvider>(
                  builder: (context, provider, child) {
                    final totalItems = provider.items.length;
                    return Text(
                      '$totalItems commands',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.terminalGray,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: AppTheme.terminalGray,
        letterSpacing: 1,
      ),
    );
  }

  Widget _buildQuickAccessItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    Color? iconColor,
    bool isSelected = false,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        hoverColor: AppTheme.sidebarHover,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.sidebarSelected : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              Icon(icon, size: 16, color: iconColor ?? AppTheme.terminalGray),
              const SizedBox(width: 10),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color: isSelected ? AppTheme.terminalWhite : AppTheme.terminalGray,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryItem(
    BuildContext context, {
    required models.Category category,
    required bool isSelected,
    required int itemCount,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          final provider = context.read<BatchProvider>();
          provider.setShowOnlyFavorites(false);
          provider.setSelectedCategory(category.id);
        },
        onSecondaryTap: () => _showCategoryContextMenu(context, category),
        borderRadius: BorderRadius.circular(6),
        hoverColor: AppTheme.sidebarHover,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.sidebarSelected : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              Icon(
                IconData(category.iconCodePoint, fontFamily: category.iconFontFamily),
                size: 16,
                color: category.color != null
                    ? Color(category.color!)
                    : AppTheme.terminalGray,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  category.name,
                  style: TextStyle(
                    fontSize: 13,
                    color: isSelected ? AppTheme.terminalWhite : AppTheme.terminalGray,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '$itemCount',
                style: TextStyle(
                  fontSize: 11,
                  color: AppTheme.terminalGray.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCategoryDialog(BuildContext context, [models.Category? category]) {
    showDialog(
      context: context,
      builder: (context) => CategoryDialog(editCategory: category),
    );
  }

  void _showCategoryContextMenu(BuildContext context, models.Category category) {
    final RenderBox button = context.findRenderObject() as RenderBox;
    final RenderBox overlay = Navigator.of(context).overlay!.context.findRenderObject() as RenderBox;
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(Offset.zero, ancestor: overlay),
        button.localToGlobal(button.size.bottomRight(Offset.zero), ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );

    showMenu(
      context: context,
      position: position,
      items: [
        PopupMenuItem(
          child: const Row(
            children: [
              Icon(Icons.edit, size: 16),
              SizedBox(width: 8),
              Text('Edit'),
            ],
          ),
          onTap: () => Future.delayed(
            Duration.zero,
            () => _showCategoryDialog(context, category),
          ),
        ),
        PopupMenuItem(
          child: const Row(
            children: [
              Icon(Icons.delete, size: 16, color: AppTheme.terminalRed),
              SizedBox(width: 8),
              Text('Delete', style: TextStyle(color: AppTheme.terminalRed)),
            ],
          ),
          onTap: () => Future.delayed(
            Duration.zero,
            () => _confirmDeleteCategory(context, category),
          ),
        ),
      ],
    );
  }

  void _confirmDeleteCategory(BuildContext context, models.Category category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text('Are you sure you want to delete "${category.name}"?\nItems in this category will be moved to "All Commands".'),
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

    if (confirmed == true && context.mounted) {
      await context.read<BatchProvider>().deleteCategory(category.id);
    }
  }

  void _showRecentDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.history, color: AppTheme.terminalGreen),
            SizedBox(width: 8),
            Text('Recent Commands'),
          ],
        ),
        content: SizedBox(
          width: 400,
          height: 300,
          child: Consumer<BatchProvider>(
            builder: (context, provider, child) {
              final recentItems = provider.recentItems;

              if (recentItems.isEmpty) {
                return const Center(
                  child: Text(
                    'No recent commands',
                    style: TextStyle(color: AppTheme.terminalGray),
                  ),
                );
              }

              return ListView.builder(
                itemCount: recentItems.length,
                itemBuilder: (context, index) {
                  final item = recentItems[index];
                  return ListTile(
                    leading: Icon(
                      IconData(item.iconCodePoint, fontFamily: item.iconFontFamily),
                      color: item.iconColor != null
                          ? Color(item.iconColor!)
                          : AppTheme.terminalGreen,
                    ),
                    title: Text(item.name),
                    subtitle: Text(
                      'Last run: ${_formatDateTime(item.lastRunAt!)}',
                      style: const TextStyle(fontSize: 11),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      // Run the item
                    },
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}
