import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// Uses a separate player so the optional introduction never stops an OBD alert.
class IgnitionSound {
  static const _channel = MethodChannel('io.dashcore.app/ignition_audio');
  int _generation = 0;
  Future<void> play() async {
    final generation = ++_generation;
    try {
      final folder = await getTemporaryDirectory();
      final file = File('${folder.path}/dashcore-ignition-v1.wav');
      if (!await file.exists()) {
        final data = await rootBundle.load('assets/audio/ignition.wav');
        await file.writeAsBytes(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
          flush: true,
        );
      }
      if (generation != _generation) return;
      await _channel.invokeMethod<void>('play', {'path': file.path});
    } catch (_) {
      /* Sound is optional; the dashboard must still open. */
    }
  }

  Future<void> stop() async {
    ++_generation;
    try {
      await _channel.invokeMethod<void>('stop');
    } catch (_) {}
  }
}
