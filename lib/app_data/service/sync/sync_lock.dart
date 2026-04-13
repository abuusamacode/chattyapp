import 'dart:async';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

/// Cross-process file-based mutex to prevent overlapping foreground/background sync
class SyncLock {
  final String name;
  RandomAccessFile? _raf;

  SyncLock(this.name);

  Future<File> _lockFile() async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$name.lock');
    if (!await file.exists()) {
      await file.create(recursive: true);
    }
    return file;
  }

  Future<bool> tryAcquire(
      {Duration timeout = const Duration(seconds: 2)}) async {
    final file = await _lockFile();
    final deadline = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(deadline)) {
      try {
        _raf ??= await file.open(mode: FileMode.append);
        await _raf!.lock(FileLock.exclusive);
        return true;
      } catch (_) {
        await Future.delayed(const Duration(milliseconds: 50));
      }
    }
    return false;
  }

  Future<void> release() async {
    try {
      await _raf?.unlock();
      await _raf?.close();
    } catch (_) {}
    _raf = null;
  }
}
