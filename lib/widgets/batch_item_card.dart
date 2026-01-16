import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/batch_item.dart';
import '../providers/batch_provider.dart';
import '../theme/app_theme.dart';

class BatchItemCard extends StatefulWidget {
  final BatchItem item;
  final VoidCallback onRun;
  final VoidCallback onRunInTerminal;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const BatchItemCard({
    super.key,
    required this.item,
    required this.onRun,
    required this.onRunInTerminal,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<BatchItemCard> createState() => _BatchItemCardState();
}

class _BatchItemCardState extends State<BatchItemCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onDoubleTap: widget.onRun,
        onSecondaryTap: () => _showContextMenu(context),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: _isHovered ? AppTheme.sidebarHover : AppTheme.terminalSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _isHovered ? AppTheme.terminalGreen : AppTheme.terminalBorder,
              width: _isHovered ? 1.5 : 1,
            ),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: AppTheme.terminalGreen.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Icon + Actions
                Row(
                  children: [
                    // Icon
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: (widget.item.iconColor != null
                                ? Color(widget.item.iconColor!)
                                : AppTheme.terminalGreen)
                            .withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        IconData(
                          widget.item.iconCodePoint,
                          fontFamily: widget.item.iconFontFamily,
                        ),
                        size: 22,
                        color: widget.item.iconColor != null
                            ? Color(widget.item.iconColor!)
                            : AppTheme.terminalGreen,
                      ),
                    ),

                    const Spacer(),

                    // Favorite button
                    IconButton(
                      icon: Icon(
                        widget.item.isFavorite ? Icons.star : Icons.star_border,
                        size: 18,
                        color: widget.item.isFavorite
                            ? AppTheme.terminalYellow
                            : AppTheme.terminalGray,
                      ),
                      onPressed: () {
                        context.read<BatchProvider>().toggleFavorite(widget.item);
                      },
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      padding: EdgeInsets.zero,
                      tooltip: widget.item.isFavorite
                          ? 'Remove from favorites'
                          : 'Add to favorites',
                    ),

                    // Type indicator
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: widget.item.itemType == ItemType.batchFile
                            ? AppTheme.terminalBlue.withValues(alpha: 0.2)
                            : AppTheme.terminalPurple.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        widget.item.itemType == ItemType.batchFile ? 'BAT' : 'CMD',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: widget.item.itemType == ItemType.batchFile
                              ? AppTheme.terminalBlue
                              : AppTheme.terminalPurple,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Name
                Text(
                  widget.item.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.terminalWhite,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                // Description or path
                if (widget.item.description != null && widget.item.description!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      widget.item.description!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.terminalGray,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      widget.item.path,
                      style: TextStyle(
                        fontSize: 10,
                        color: AppTheme.terminalGray.withValues(alpha: 0.7),
                        fontFamily: 'Consolas',
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                const Spacer(),

                // Footer: Stats + Run button
                Row(
                  children: [
                    // Run count
                    if (widget.item.runCount > 0)
                      Row(
                        children: [
                          const Icon(
                            Icons.play_arrow,
                            size: 12,
                            color: AppTheme.terminalGray,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${widget.item.runCount}',
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppTheme.terminalGray,
                            ),
                          ),
                        ],
                      ),

                    const Spacer(),

                    // Run button (visible on hover)
                    if (_isHovered) ...[
                      IconButton(
                        icon: const Icon(Icons.open_in_new, size: 16),
                        onPressed: widget.onRunInTerminal,
                        tooltip: 'Run in terminal',
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                        padding: EdgeInsets.zero,
                        color: AppTheme.terminalGray,
                      ),
                      const SizedBox(width: 4),
                      ElevatedButton.icon(
                        onPressed: widget.onRun,
                        icon: const Icon(Icons.play_arrow, size: 14),
                        label: const Text('Run', style: TextStyle(fontSize: 11)),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          minimumSize: Size.zero,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showContextMenu(BuildContext context) {
    final RenderBox button = context.findRenderObject() as RenderBox;
    final RenderBox overlay =
        Navigator.of(context).overlay!.context.findRenderObject() as RenderBox;
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(Offset.zero, ancestor: overlay),
        button.localToGlobal(button.size.bottomRight(Offset.zero), ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );

    showMenu<void>(
      context: context,
      position: position,
      items: <PopupMenuEntry<void>>[
        PopupMenuItem<void>(
          onTap: widget.onRun,
          child: const Row(
            children: [
              Icon(Icons.play_arrow, size: 16, color: AppTheme.terminalGreen),
              SizedBox(width: 8),
              Text('Run'),
            ],
          ),
        ),
        PopupMenuItem<void>(
          onTap: widget.onRunInTerminal,
          child: const Row(
            children: [
              Icon(Icons.open_in_new, size: 16),
              SizedBox(width: 8),
              Text('Run in Terminal'),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem<void>(
          onTap: widget.onEdit,
          child: const Row(
            children: [
              Icon(Icons.edit, size: 16),
              SizedBox(width: 8),
              Text('Edit'),
            ],
          ),
        ),
        PopupMenuItem<void>(
          onTap: () {
            context.read<BatchProvider>().toggleFavorite(widget.item);
          },
          child: Row(
            children: [
              Icon(
                widget.item.isFavorite ? Icons.star : Icons.star_border,
                size: 16,
                color: AppTheme.terminalYellow,
              ),
              const SizedBox(width: 8),
              Text(widget.item.isFavorite
                  ? 'Remove from Favorites'
                  : 'Add to Favorites'),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem<void>(
          onTap: widget.onDelete,
          child: const Row(
            children: [
              Icon(Icons.delete, size: 16, color: AppTheme.terminalRed),
              SizedBox(width: 8),
              Text('Delete', style: TextStyle(color: AppTheme.terminalRed)),
            ],
          ),
        ),
      ],
    );
  }
}
