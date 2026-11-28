import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../services/dashmix_playback.dart';

class MusicHub extends StatefulWidget {
  const MusicHub({
    super.key,
    this.accentColor = AppColors.accent,
    this.width,
    this.compact = false,
  });
  final Color accentColor;
  final double? width;
  final bool compact;
  @override
  State<MusicHub> createState() => _MusicHubState();
}

class _MusicHubState extends State<MusicHub> with WidgetsBindingObserver {
  bool _listening = false, _foreground = true;
  final _player = DashMixPlayback.instance;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  void _sync() {
    final active =
        _foreground &&
        TickerMode.of(context) &&
        (ModalRoute.isCurrentOf(context) ?? true);
    if (active == _listening) return;
    _listening = active;
    if (active) {
      _player.acquire();
    } else {
      _player.release();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_listening) _player.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<DashMixTrack>(
    valueListenable: _player,
    builder: (context, track, _) {
      final disc = Tooltip(
        message: 'DashMix',
        child: SizedBox(
          width: 38,
          height: 38,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.album_rounded,
                size: 36,
                color: widget.accentColor.withValues(alpha: .32),
              ),
              Icon(
                Icons.music_note_rounded,
                color: widget.accentColor,
                size: 25,
                semanticLabel: 'DashMix',
              ),
            ],
          ),
        ),
      );
      if (!track.playing)
        return Align(
          alignment: Alignment.centerLeft,
          widthFactor: 1,
          heightFactor: 1,
          child: disc,
        );
      return ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: widget.width ?? (widget.compact ? 260 : 340),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            disc,
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                track.title.isEmpty ? 'DashMix' : track.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Pausar',
              onPressed: () => _player.command('pause'),
              icon: Icon(Icons.pause_rounded, color: widget.accentColor),
            ),
            IconButton(
              tooltip: 'Siguiente',
              onPressed: () => _player.command('next'),
              icon: Icon(Icons.skip_next_rounded, color: widget.accentColor),
            ),
          ],
        ),
      );
    },
  );
}
