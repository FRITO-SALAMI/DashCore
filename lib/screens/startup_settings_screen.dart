import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/startup_configuration.dart';
import '../models/vehicle_model.dart';
import '../widget/animated_startup_splash.dart';
import '../widget/dashboard_brand_mark.dart';
import '../widget/native_startup_splash.dart';

class StartupSettingsScreen extends StatefulWidget {
  const StartupSettingsScreen({
    super.key,
    required this.vehicle,
    required this.colorHex,
    this.compact = false,
  });
  final Vehicle? vehicle;
  final String colorHex;
  final bool compact;
  @override
  State<StartupSettingsScreen> createState() => _StartupSettingsScreenState();
}

class _StartupSettingsScreenState extends State<StartupSettingsScreen> {
  StartupConfiguration _config = const StartupConfiguration();
  SharedPreferences? _prefs;
  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      if (mounted)
        setState(() {
          _prefs = prefs;
          _config = StartupConfiguration.load(prefs);
        });
    });
  }

  void _change(StartupConfiguration value) {
    setState(() => _config = value);
    final prefs = _prefs;
    if (prefs != null) value.save(prefs);
  }

  bool get _custom =>
      _config.scene != StartupScene.current &&
      _config.scene != StartupScene.off;
  Future<void> _preview() async {
    if (_config.scene == StartupScene.off) return;
    final config = _config;
    await showDialog<void>(
      context: context,
      useSafeArea: false,
      builder: (context) {
        var replay = 0;
        return StatefulBuilder(
          builder: (context, update) => Dialog.fullscreen(
            backgroundColor: Colors.black,
            child: Stack(
              fit: StackFit.expand,
              children: [
                config.scene == StartupScene.current
                    ? AnimatedStartupSplash(
                        key: ValueKey(replay),
                        profile: IgnitionProfile.forBrand(
                          config.brand == 'auto'
                              ? widget.vehicle?.brand
                              : config.brand,
                        ),
                        child: Center(
                          child: FilledButton.icon(
                            onPressed: () => update(() => replay++),
                            icon: const Icon(Icons.replay),
                            label: const Text('Volver a ver'),
                          ),
                        ),
                      )
                    : NativeStartupSplash(
                        key: ValueKey(replay),
                        config: config,
                        vehicle: widget.vehicle,
                        colorHex: widget.colorHex,
                        compact: widget.compact,
                        child: Center(
                          child: FilledButton.icon(
                            onPressed: () => update(() => replay++),
                            icon: const Icon(Icons.replay),
                            label: const Text('Volver a ver'),
                          ),
                        ),
                      ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: SafeArea(
                    child: IconButton.filledTonal(
                      tooltip: 'Cerrar vista previa',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF060D15),
    appBar: AppBar(title: const Text('Animaciones de arranque')),
    body: _prefs == null
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            padding: const EdgeInsets.all(20),
            children: [
              AspectRatio(
                aspectRatio: 2.8,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: RepaintBoundary(
                    child: _custom
                        ? StartupArtwork(
                            config: _config,
                            progress: .62,
                            vehicle: widget.vehicle,
                            colorHex: widget.colorHex,
                            compact: widget.compact,
                          )
                        : ColoredBox(
                            color: Colors.black,
                            child: Center(
                              child: _config.scene == StartupScene.off
                                  ? const Icon(
                                      Icons.power_settings_new,
                                      color: Colors.white24,
                                      size: 42,
                                    )
                                  : const DashboardBrandMark(width: 160),
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<StartupScene>(
                initialValue: _config.scene,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Diseño de arranque',
                ),
                items: StartupScene.values
                    .map(
                      (scene) => DropdownMenuItem(
                        value: scene,
                        child: Text(scene.label),
                      ),
                    )
                    .toList(),
                onChanged: (scene) {
                  if (scene != null)
                    _change(_config.copyWith(scene: scene, resetColor: true));
                },
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: _config.scene == StartupScene.off ? null : _preview,
                icon: const Icon(Icons.play_circle_outline),
                label: const Text('Vista previa con sonido seleccionado'),
              ),
              const SizedBox(height: 18),
              DropdownButtonFormField<String>(
                initialValue: _config.brand,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Logo'),
                items: const [
                  DropdownMenuItem(
                    value: 'dashcore',
                    child: Text('D de DashCore'),
                  ),
                  DropdownMenuItem(
                    value: 'auto',
                    child: Text('Según mi vehículo'),
                  ),
                  DropdownMenuItem(value: 'kia', child: Text('Kia')),
                  DropdownMenuItem(value: 'hyundai', child: Text('Hyundai')),
                  DropdownMenuItem(value: 'honda', child: Text('Honda')),
                ],
                onChanged: !_custom
                    ? null
                    : (value) {
                        if (value != null)
                          _change(_config.copyWith(brand: value));
                      },
              ),
              const SizedBox(height: 18),
              if (_config.brand == 'kia' ||
                  (_config.brand == 'auto' &&
                      widget.vehicle?.brand.toLowerCase() == 'kia')) ...[
                DropdownButtonFormField<String>(
                  initialValue: _config.kiaLogo,
                  decoration: const InputDecoration(labelText: 'Emblema Kia'),
                  items: const [
                    DropdownMenuItem(
                      value: 'modern',
                      child: Text('Logo moderno'),
                    ),
                    DropdownMenuItem(
                      value: 'classic',
                      child: Text('Logo clásico ovalado'),
                    ),
                  ],
                  onChanged: !_custom
                      ? null
                      : (value) {
                          if (value != null)
                            _change(_config.copyWith(kiaLogo: value));
                        },
                ),
                const SizedBox(height: 18),
              ],
              Text(
                _custom
                    ? 'Duración: ${_config.duration.inSeconds} segundos'
                    : 'El arranque actual conserva su duración breve.',
              ),
              Slider(
                min: 8,
                max: 20,
                divisions: 12,
                value: _config.duration.inSeconds.toDouble(),
                label: '${_config.duration.inSeconds} s',
                onChanged: !_custom
                    ? null
                    : (value) => setState(
                        () =>
                            _config = _config.copyWith(seconds: value.round()),
                      ),
                onChangeEnd: !_custom ? null : (_) => _change(_config),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Sonido de arranque'),
                subtitle: const Text(
                  'Apagado por defecto. Solo suena durante la introducción.',
                ),
                value: _config.sound,
                onChanged: !_custom
                    ? null
                    : (value) => _change(_config.copyWith(sound: value)),
              ),
              const SizedBox(height: 12),
              const Text('Color de iluminación'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final color in [
                    const Color(0xFF29C5FF),
                    const Color(0xFFFF354B),
                    const Color(0xFFFF922E),
                    const Color(0xFFE4C67D),
                    const Color(0xFFA781FF),
                    const Color(0xFF76E6C4),
                    Colors.white,
                  ])
                    InkWell(
                      onTap: !_custom
                          ? null
                          : () => _change(_config.copyWith(customColor: color)),
                      borderRadius: BorderRadius.circular(24),
                      child: Semantics(
                        button: true,
                        label: 'Color de arranque ${color.toARGB32()}',
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: color,
                            border: Border.all(
                              width: 3,
                              color: _config.color == color
                                  ? Colors.white
                                  : Colors.transparent,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: !_custom
                      ? null
                      : () => _change(_config.copyWith(resetColor: true)),
                  child: const Text('Usar colores del diseño'),
                ),
              ),
              const Text(
                'Se aplicará al abrir DashCore o al despertar el vehículo.',
                style: TextStyle(color: Colors.white54),
              ),
            ],
          ),
  );
}
