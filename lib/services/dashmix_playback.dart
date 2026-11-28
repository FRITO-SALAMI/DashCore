import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class DashMixTrack {
  const DashMixTrack({this.playing = false, this.title = ''});
  final bool playing;
  final String title;
}

/// Shared visible-only subscription; no notification listener or media scan.
class DashMixPlayback extends ValueNotifier<DashMixTrack> {
  DashMixPlayback._() : super(const DashMixTrack());
  static final instance = DashMixPlayback._();
  static const _events = EventChannel('io.dashcore.app/dashmix/events');
  static const _commands = MethodChannel('io.dashcore.app/dashmix');
  StreamSubscription<dynamic>? _subscription;
  int _clients = 0;
  void acquire() {
    if (++_clients != 1 || kIsWeb || !Platform.isAndroid) return;
    _subscription = _events.receiveBroadcastStream().listen(
      (dynamic event) {
        final map = event as Map;
        value = DashMixTrack(
          playing: map['playing'] == true,
          title: map['title'] as String? ?? '',
        );
      },
      onError: (Object _) {
        value = const DashMixTrack();
      },
    );
  }

  void release() {
    if (_clients == 0 || --_clients != 0) return;
    unawaited(_subscription?.cancel());
    _subscription = null;
    value = const DashMixTrack();
  }

  Future<void> command(String action) async {
    try {
      await _commands.invokeMethod<bool>(action);
    } on PlatformException catch (_) {
    } on MissingPluginException catch (_) {}
  }
}
