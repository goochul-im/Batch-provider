import 'dart:io';
import '../models/batch_item.dart';
import '../models/execution_history.dart';
import 'package:uuid/uuid.dart';
import 'storage_service.dart';

class CommandResult {
  final bool success;
  final String? output;
  final String? error;
  final int exitCode;

  CommandResult({
    required this.success,
    this.output,
    this.error,
    required this.exitCode,
  });
}

class CommandService {
  static const _uuid = Uuid();

  static Future<CommandResult> execute(BatchItem item) async {
    try {
      ProcessResult result;

      if (item.itemType == ItemType.batchFile) {
        // Execute batch file
        final file = File(item.path);
        if (!await file.exists()) {
          return CommandResult(
            success: false,
            error: 'Batch file not found: ${item.path}',
            exitCode: -1,
          );
        }

        result = await Process.run(
          'cmd',
          ['/c', item.path],
          runInShell: true,
          stdoutEncoding: systemEncoding,
          stderrEncoding: systemEncoding,
        );
      } else {
        // Execute command directly
        result = await Process.run(
          'cmd',
          ['/c', item.path],
          runInShell: true,
          stdoutEncoding: systemEncoding,
          stderrEncoding: systemEncoding,
        );
      }

      final success = result.exitCode == 0;
      final commandResult = CommandResult(
        success: success,
        output: result.stdout.toString(),
        error: result.stderr.toString(),
        exitCode: result.exitCode,
      );

      // Update item stats
      item.lastRunAt = DateTime.now();
      item.runCount++;
      await StorageService.saveBatchItem(item);

      // Save to history
      await _saveHistory(item, commandResult);

      return commandResult;
    } catch (e) {
      final errorResult = CommandResult(
        success: false,
        error: e.toString(),
        exitCode: -1,
      );

      await _saveHistory(item, errorResult);

      return errorResult;
    }
  }

  static Future<CommandResult> executeInTerminal(BatchItem item) async {
    try {
      if (item.itemType == ItemType.batchFile) {
        // Open batch file in new terminal window
        await Process.start(
          'cmd',
          ['/c', 'start', 'cmd', '/k', item.path],
          runInShell: true,
        );
      } else {
        // Execute command in new terminal window
        await Process.start(
          'cmd',
          ['/c', 'start', 'cmd', '/k', item.path],
          runInShell: true,
        );
      }

      // Update item stats
      item.lastRunAt = DateTime.now();
      item.runCount++;
      await StorageService.saveBatchItem(item);

      return CommandResult(
        success: true,
        output: 'Opened in new terminal window',
        exitCode: 0,
      );
    } catch (e) {
      return CommandResult(
        success: false,
        error: e.toString(),
        exitCode: -1,
      );
    }
  }

  static Future<void> _saveHistory(BatchItem item, CommandResult result) async {
    final history = ExecutionHistory(
      id: _uuid.v4(),
      itemId: item.id,
      itemName: item.name,
      executedAt: DateTime.now(),
      success: result.success,
      output: result.output,
      errorMessage: result.error,
      exitCode: result.exitCode,
    );

    await StorageService.saveHistory(history);
  }

  static Future<bool> validateBatchFile(String path) async {
    try {
      final file = File(path);
      return await file.exists();
    } catch (e) {
      return false;
    }
  }

  static String? extractFileName(String path) {
    try {
      final file = File(path);
      final name = file.uri.pathSegments.last;
      // Remove extension
      final dotIndex = name.lastIndexOf('.');
      if (dotIndex > 0) {
        return name.substring(0, dotIndex);
      }
      return name;
    } catch (e) {
      return null;
    }
  }
}
