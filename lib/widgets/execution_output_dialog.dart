import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/command_service.dart';
import '../theme/app_theme.dart';

class ExecutionOutputDialog extends StatelessWidget {
  final String itemName;
  final CommandResult result;

  const ExecutionOutputDialog({
    super.key,
    required this.itemName,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 600,
        height: 500,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  result.success ? Icons.check_circle : Icons.error,
                  color: result.success
                      ? AppTheme.terminalGreen
                      : AppTheme.terminalRed,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        itemName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        result.success
                            ? 'Completed successfully (exit code: ${result.exitCode})'
                            : 'Failed (exit code: ${result.exitCode})',
                        style: TextStyle(
                          fontSize: 12,
                          color: result.success
                              ? AppTheme.terminalGreen
                              : AppTheme.terminalRed,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy, size: 18),
                  onPressed: () {
                    final text = _getAllOutput();
                    Clipboard.setData(ClipboardData(text: text));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Output copied to clipboard'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  tooltip: 'Copy output',
                ),
              ],
            ),

            const SizedBox(height: 16),
            const Divider(color: AppTheme.terminalBorder),
            const SizedBox(height: 16),

            // Output
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.terminalBackground,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.terminalBorder),
                ),
                child: SingleChildScrollView(
                  child: SelectableText.rich(
                    TextSpan(
                      children: [
                        if (result.output != null &&
                            result.output!.isNotEmpty) ...[
                          const TextSpan(
                            text: '> stdout:\n',
                            style: TextStyle(
                              color: AppTheme.terminalGray,
                              fontSize: 11,
                            ),
                          ),
                          TextSpan(
                            text: result.output!,
                            style: const TextStyle(
                              color: AppTheme.terminalWhite,
                              fontSize: 12,
                              fontFamily: 'Consolas',
                              height: 1.5,
                            ),
                          ),
                        ],
                        if (result.error != null &&
                            result.error!.isNotEmpty) ...[
                          if (result.output != null && result.output!.isNotEmpty)
                            const TextSpan(text: '\n\n'),
                          const TextSpan(
                            text: '> stderr:\n',
                            style: TextStyle(
                              color: AppTheme.terminalRed,
                              fontSize: 11,
                            ),
                          ),
                          TextSpan(
                            text: result.error!,
                            style: const TextStyle(
                              color: AppTheme.terminalRed,
                              fontSize: 12,
                              fontFamily: 'Consolas',
                              height: 1.5,
                            ),
                          ),
                        ],
                        if ((result.output == null || result.output!.isEmpty) &&
                            (result.error == null || result.error!.isEmpty))
                          const TextSpan(
                            text: '(No output)',
                            style: TextStyle(
                              color: AppTheme.terminalGray,
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getAllOutput() {
    final buffer = StringBuffer();

    if (result.output != null && result.output!.isNotEmpty) {
      buffer.writeln('=== STDOUT ===');
      buffer.writeln(result.output);
    }

    if (result.error != null && result.error!.isNotEmpty) {
      if (buffer.isNotEmpty) buffer.writeln();
      buffer.writeln('=== STDERR ===');
      buffer.writeln(result.error);
    }

    buffer.writeln();
    buffer.writeln('Exit code: ${result.exitCode}');

    return buffer.toString();
  }
}
