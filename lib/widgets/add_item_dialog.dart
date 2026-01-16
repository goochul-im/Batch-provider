import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../models/batch_item.dart';
import '../providers/batch_provider.dart';
import '../theme/app_theme.dart';
import 'icon_picker_dialog.dart';

class AddItemDialog extends StatefulWidget {
  final BatchItem? editItem;

  const AddItemDialog({super.key, this.editItem});

  @override
  State<AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<AddItemDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _pathController;

  late ItemType _itemType;
  String? _selectedCategoryId;
  int _iconCodePoint = 0xe047; // terminal icon
  String _iconFontFamily = 'MaterialIcons';
  int? _iconColor;
  bool _initialized = false;

  bool get isEditing => widget.editItem != null;

  @override
  void initState() {
    super.initState();

    final item = widget.editItem;
    _nameController = TextEditingController(text: item?.name ?? '');
    _descriptionController = TextEditingController(text: item?.description ?? '');
    _pathController = TextEditingController(text: item?.path ?? '');

    _itemType = item?.itemType ?? ItemType.batchFile;
    _selectedCategoryId = item?.categoryId;
    _iconCodePoint = item?.iconCodePoint ?? 0xe047;
    _iconFontFamily = item?.iconFontFamily ?? 'MaterialIcons';
    _iconColor = item?.iconColor;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Set default category to currently selected category (only for new items)
    if (!_initialized && !isEditing) {
      final provider = context.read<BatchProvider>();
      _selectedCategoryId = provider.selectedCategoryId;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _pathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 500,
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
                    isEditing ? Icons.edit : Icons.add_circle,
                    color: AppTheme.terminalGreen,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    isEditing ? 'Edit Command' : 'Add New Command',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Item type selector
              Row(
                children: [
                  const Text('Type:', style: TextStyle(fontSize: 13)),
                  const SizedBox(width: 16),
                  ChoiceChip(
                    label: const Text('Batch File'),
                    selected: _itemType == ItemType.batchFile,
                    onSelected: (selected) {
                      if (selected) setState(() => _itemType = ItemType.batchFile);
                    },
                    selectedColor: AppTheme.terminalBlue.withValues(alpha: 0.3),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Command'),
                    selected: _itemType == ItemType.command,
                    onSelected: (selected) {
                      if (selected) setState(() => _itemType = ItemType.command);
                    },
                    selectedColor: AppTheme.terminalPurple.withValues(alpha: 0.3),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Icon and Name row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon picker
                  GestureDetector(
                    onTap: _pickIcon,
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
                      child: Stack(
                        children: [
                          Center(
                            child: Icon(
                              IconData(_iconCodePoint, fontFamily: _iconFontFamily),
                              size: 28,
                              color: _iconColor != null
                                  ? Color(_iconColor!)
                                  : AppTheme.terminalGreen,
                            ),
                          ),
                          Positioned(
                            right: 2,
                            bottom: 2,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: AppTheme.terminalSurface,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Icon(Icons.edit, size: 10),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  // Name field
                  Expanded(
                    child: TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        hintText: 'Enter command name',
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a name';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Path/Command field
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _pathController,
                      decoration: InputDecoration(
                        labelText: _itemType == ItemType.batchFile
                            ? 'File Path'
                            : 'Command',
                        hintText: _itemType == ItemType.batchFile
                            ? 'C:\\path\\to\\script.bat'
                            : 'Enter command (e.g., npm start)',
                      ),
                      maxLines: _itemType == ItemType.command ? 3 : 1,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return _itemType == ItemType.batchFile
                              ? 'Please select a batch file'
                              : 'Please enter a command';
                        }
                        return null;
                      },
                    ),
                  ),
                  if (_itemType == ItemType.batchFile) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.folder_open),
                      onPressed: _pickFile,
                      tooltip: 'Browse',
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 16),

              // Description field
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  hintText: 'Brief description of what this does',
                ),
                maxLines: 2,
              ),

              const SizedBox(height: 16),

              // Category selector
              Consumer<BatchProvider>(
                builder: (context, provider, child) {
                  final categories = provider.categories;

                  return DropdownButtonFormField<String?>(
                    value: _selectedCategoryId,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('None'),
                      ),
                      ...categories.map((category) => DropdownMenuItem(
                            value: category.id,
                            child: Row(
                              children: [
                                Icon(
                                  IconData(
                                    category.iconCodePoint,
                                    fontFamily: category.iconFontFamily,
                                  ),
                                  size: 16,
                                  color: category.color != null
                                      ? Color(category.color!)
                                      : null,
                                ),
                                const SizedBox(width: 8),
                                Text(category.name),
                              ],
                            ),
                          )),
                    ],
                    onChanged: (value) {
                      setState(() => _selectedCategoryId = value);
                    },
                  );
                },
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
                    child: Text(isEditing ? 'Save' : 'Add'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['bat', 'cmd'],
    );

    if (result != null && result.files.single.path != null) {
      final path = result.files.single.path!;
      _pathController.text = path;

      // Auto-fill name if empty
      if (_nameController.text.isEmpty) {
        final fileName = path.split('\\').last;
        final nameWithoutExt = fileName.contains('.')
            ? fileName.substring(0, fileName.lastIndexOf('.'))
            : fileName;
        _nameController.text = nameWithoutExt;
      }
    }
  }

  Future<void> _pickIcon() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => IconPickerDialog(
        initialIconCodePoint: _iconCodePoint,
        initialColor: _iconColor,
      ),
    );

    if (result != null) {
      setState(() {
        _iconCodePoint = result['codePoint'] as int;
        _iconFontFamily = result['fontFamily'] as String? ?? 'MaterialIcons';
        _iconColor = result['color'] as int?;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<BatchProvider>();

    if (isEditing) {
      final updatedItem = widget.editItem!.copyWith(
        name: _nameController.text,
        description: _descriptionController.text.isEmpty
            ? null
            : _descriptionController.text,
        path: _pathController.text,
        itemTypeIndex: _itemType.index,
        categoryId: _selectedCategoryId,
        iconCodePoint: _iconCodePoint,
        iconFontFamily: _iconFontFamily,
        iconColor: _iconColor,
      );

      await provider.updateBatchItem(updatedItem);
    } else {
      await provider.addBatchItem(
        name: _nameController.text,
        description: _descriptionController.text.isEmpty
            ? null
            : _descriptionController.text,
        path: _pathController.text,
        type: _itemType,
        categoryId: _selectedCategoryId,
        iconCodePoint: _iconCodePoint,
        iconFontFamily: _iconFontFamily,
        iconColor: _iconColor,
      );
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }
}
