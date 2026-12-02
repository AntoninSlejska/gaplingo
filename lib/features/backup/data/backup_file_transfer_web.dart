import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'backup_file_transfer.dart';

BackupFileTransfer createBackupFileTransfer() => _WebBackupFileTransfer();

class _WebBackupFileTransfer implements BackupFileTransfer {
  @override
  Future<String?> saveJsonFile({
    required String fileName,
    required String content,
  }) async {
    final bytes = Uint8List.fromList(utf8.encode(content));
    final blob = web.Blob(
      [bytes.toJS].toJS,
      web.BlobPropertyBag(type: 'application/json'),
    );
    final url = web.URL.createObjectURL(blob);

    final anchor = web.document.createElement('a') as web.HTMLAnchorElement
      ..href = url
      ..download = fileName
      ..style.display = 'none';

    web.document.body?.append(anchor);
    anchor.click();
    anchor.remove();
    web.URL.revokeObjectURL(url);
    return null;
  }

  @override
  Future<String?> pickAndReadJsonFile() {
    final completer = Completer<String?>();
    final input = web.document.createElement('input') as web.HTMLInputElement
      ..type = 'file'
      ..accept = '.json,application/json';

    StreamSubscription<web.Event>? changeSub;
    StreamSubscription<web.Event>? cancelSub;

    void cleanup() {
      changeSub?.cancel();
      cancelSub?.cancel();
      input.remove();
    }

    cancelSub = const web.EventStreamProvider<web.Event>('cancel')
        .forTarget(input)
        .listen((_) {
      cleanup();
      if (!completer.isCompleted) completer.complete(null);
    });

    changeSub = input.onChange.listen((_) {
      final files = input.files;
      if (files == null || files.length == 0) {
        cleanup();
        if (!completer.isCompleted) completer.complete(null);
        return;
      }

      final file = files.item(0);
      if (file == null) {
        cleanup();
        if (!completer.isCompleted) completer.complete(null);
        return;
      }

      final reader = web.FileReader();
      reader.onLoadEnd.listen((_) {
        cleanup();
        if (completer.isCompleted) return;
        final result = reader.result?.dartify();
        completer.complete(result is String ? result : null);
      });
      reader.readAsText(file);
    });

    input.click();
    return completer.future;
  }
}
