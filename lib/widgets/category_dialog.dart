import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart' as models;
import '../providers/batch_provider.dart';
import '../theme/app_theme.dart';

class CategoryDialog extends StatefulWidget {
  final models.Category? editCategory;

  const CategoryDialog({super.key, this.editCategory});

  @override
  State<CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<CategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  int _iconCodePoint = 0xe2c7; // folder icon
  String _iconFontFamily = 'MaterialIcons';
  int? _iconColor;

  bool get isEditing => widget.editCategory != null;

  static const List<int> _categoryIcons = [
    0xe2c7, // folder
    0xe873, // folder_open
    0xe047, // terminal
    0xe86f, // code
    0xe037, // settings
    0xe161, // build
    0xe1db, // storage
    0xe1a0, // dns
    0xe63e, // cloud
    0xe923, // bug_report
    0xe8de, // schedule
    0xe8c4, // save
    0xe897, // lock
    0xe865, // bolt
    0xea3b, // api
    0xe545, // rule
  ];

  static const List<Color> _colorOptions = [
    AppTheme.terminalGreen,
    AppTheme.terminalBlue,
    AppTheme.terminalYellow,
    AppTheme.terminalRed,
    AppTheme.terminalPurple,
    AppTheme.terminalOrange,
    AppTheme.terminalCyan,
    Color(0xFF98C379),
    Color(0xFFE06C75),
    Color(0xFF61AFEF),
    Color(0xFFD19A66),
    Color(0xFFC678DD),
  ];

  @override
  void initState() {
    super.initState();

    final category = widget.editCategory;
    _nameController = TextEditingController(text: category?.name ?? '');
    _iconCodePoint = category?.iconCodePoint ?? 0xe2c7;
    _iconFontFamily = category?.iconFontFamily ?? 'MaterialIcons';
    _iconColor = category?.color;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Icon(
                    isEditing ? Icons.edit : Icons.create_new_folder,
                    color: AppTheme.terminalGreen,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    isEditing ? 'Edit Category' : 'New Category',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Preview
              Center(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: (_iconColor != null
                            ? Color(_iconColor!)
                            : AppTheme.terminalGreen)
                        .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.terminalBorder),
                  ),
                  child: Icon(
                    IconData(_iconCodePoint, fontFamily: _iconFontFamily),
                    size: 28,
                    color: _iconColor != null
                        ? Color(_iconColor!)
                        : AppTheme.terminalGreen,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Name field
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Category Name',
                  hintText: 'Enter category name',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Icon picker
              const Text(
                'ICON',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.terminalGray,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _categoryIcons.map((codePoint) {
                  final isSelected = _iconCodePoint == codePoint;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _iconCodePoint = codePoint);
                    },
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.sidebarSelected
                            : AppTheme.terminalSurface,
                        borderRadius: BorderRadius.circular(6),
                        border: isSelected
                            ? Border.all(color: AppTheme.terminalGreen)
                            : Border.all(color: Colors.transparent),
                      ),
                      child: Icon(
                        IconData(codePoint, fontFamily: 'MaterialIcons'),
                        size: 18,
                        color: isSelected
                            ? AppTheme.terminalGreen
                            : AppTheme.terminalGray,
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),

              // Color picker
              const Text(
                'COLOR',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.terminalGray,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _colorOptions.map((color) {
                  final isSelected = _iconColor == color.toARGB32();
                  return GestureDetector(
                    onTap: () {
                      setState(() => _iconColor = color.toARGB32());
                    },
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(6),
                        border: isSelected
                            ? Border.all(color: Colors.white, width: 2)
                            : null,
                      ),
                      child: isSelected
                          ? const Icon(Icons.check, size: 14, color: Colors.white)
                          : null,
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),

              // Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _save,
                    child: Text(isEditing ? 'Save' : 'Create'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<BatchProvider>();

    if (isEditing) {
      final updated = widget.editCategory!.copyWith(
        name: _nameController.text,
        iconCodePoint: _iconCodePoint,
        iconFontFamily: _iconFontFamily,
        color: _iconColor,
      );
      await provider.updateCategory(updated);
    } else {
      await provider.addCategory(
        name: _nameController.text,
        iconCodePoint: _iconCodePoint,
        iconFontFamily: _iconFontFamily,
        color: _iconColor,
      );
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }
}
