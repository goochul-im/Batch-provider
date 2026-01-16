import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class IconPickerDialog extends StatefulWidget {
  final int initialIconCodePoint;
  final int? initialColor;

  const IconPickerDialog({
    super.key,
    required this.initialIconCodePoint,
    this.initialColor,
  });

  @override
  State<IconPickerDialog> createState() => _IconPickerDialogState();
}

class _IconPickerDialogState extends State<IconPickerDialog> {
  late int _selectedCodePoint;
  late int? _selectedColor;

  // Common icons for batch/command operations
  static const List<int> _commonIcons = [
    0xe047, // terminal
    0xe86f, // code
    0xe873, // folder
    0xe24d, // play_arrow
    0xe037, // settings
    0xe161, // build
    0xe028, // backup
    0xe2c7, // folder_open
    0xe63e, // cloud_upload
    0xe2cc, // cloud_download
    0xe1db, // storage
    0xe1e0, // sync
    0xe923, // bug_report
    0xe868, // check_circle
    0xe000, // 3d_rotation
    0xe8b8, // power_settings_new
    0xe425, // rocket_launch
    0xe8de, // schedule
    0xe853, // autorenew
    0xe5d5, // refresh
    0xe8b6, // note
    0xe14f, // insert_drive_file
    0xe873, // folder
    0xe1a0, // dns
    0xe30a, // vpn_key
    0xe897, // lock
    0xe898, // lock_open
    0xe8b4, // public
    0xe051, // computer
    0xe63d, // memory
    0xe322, // developer_board
    0xe30c, // security
    0xe865, // bolt
    0xea3b, // api
    0xe943, // data_object
    0xe8c4, // save
    0xe161, // build
    0xe84f, // assessment
    0xef42, // database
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
    AppTheme.terminalWhite,
    Color(0xFF98C379), // green
    Color(0xFFE06C75), // red
    Color(0xFF61AFEF), // blue
    Color(0xFFD19A66), // orange
    Color(0xFFC678DD), // purple
    Color(0xFF56B6C2), // cyan
    Color(0xFFE5C07B), // yellow
    Color(0xFFABB2BF), // gray
  ];

  @override
  void initState() {
    super.initState();
    _selectedCodePoint = widget.initialIconCodePoint;
    _selectedColor = widget.initialColor;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            const Row(
              children: [
                Icon(Icons.emoji_emotions, color: AppTheme.terminalGreen),
                SizedBox(width: 12),
                Text(
                  'Choose Icon',
                  style: TextStyle(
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
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: (_selectedColor != null
                          ? Color(_selectedColor!)
                          : AppTheme.terminalGreen)
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.terminalBorder),
                ),
                child: Icon(
                  IconData(_selectedCodePoint, fontFamily: 'MaterialIcons'),
                  size: 36,
                  color: _selectedColor != null
                      ? Color(_selectedColor!)
                      : AppTheme.terminalGreen,
                ),
              ),
            ),

            const SizedBox(height: 24),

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
              spacing: 8,
              runSpacing: 8,
              children: _colorOptions.map((color) {
                final isSelected = _selectedColor == color.toARGB32();
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedColor = color.toARGB32());
                  },
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(6),
                      border: isSelected
                          ? Border.all(color: Colors.white, width: 2)
                          : null,
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, size: 16, color: Colors.white)
                        : null,
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            // Icon grid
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
            SizedBox(
              height: 200,
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 8,
                  crossAxisSpacing: 4,
                  mainAxisSpacing: 4,
                ),
                itemCount: _commonIcons.length,
                itemBuilder: (context, index) {
                  final codePoint = _commonIcons[index];
                  final isSelected = _selectedCodePoint == codePoint;

                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedCodePoint = codePoint);
                    },
                    child: Container(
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
                        size: 20,
                        color: isSelected
                            ? AppTheme.terminalGreen
                            : AppTheme.terminalGray,
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 24),

            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedColor = null;
                    });
                  },
                  child: const Text('Reset Color'),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, {
                      'codePoint': _selectedCodePoint,
                      'fontFamily': 'MaterialIcons',
                      'color': _selectedColor,
                    });
                  },
                  child: const Text('Select'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
