import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum StartupScene {
  current('Actual', Color(0xFF75D9EF)),
  off('Apagada', Colors.white),
  motorsport('Motorsport Edition', Color(0xFF39AFFF)),
  redline('Redline Racing', Color(0xFFFF283D)),
  night('Night Ignition', Color(0xFF92DAFF)),
  hyper('HyperSport', Color(0xFFFF8A28)),
  diamond('Black Diamond', Color(0xFFE3BD72)),
  velocity('Velocity', Color(0xFF18BFFF)),
  engineering('Engineering Mode', Color(0xFF66DDC7)),
  carbon('Carbon Edition', Color(0xFFBAC8D6)),
  track('Track Edition', Color(0xFFFF4A39)),
  phantom('Midnight Phantom', Color(0xFFA57CFF));

  const StartupScene(this.label, this.color);
  final String label;
  final Color color;
}

class StartupConfiguration {
  const StartupConfiguration({
    this.scene = StartupScene.current,
    this.seconds = 8,
    this.brand = 'dashcore',
    this.kiaLogo = 'modern',
    this.sound = false,
    this.customColor,
  });
  final StartupScene scene;
  final int seconds;
  final String brand, kiaLogo;
  final bool sound;
  final Color? customColor;
  Color get color => customColor ?? scene.color;
  Duration get duration => Duration(seconds: seconds.clamp(8, 20));
  StartupConfiguration copyWith({
    StartupScene? scene,
    int? seconds,
    String? brand,
    String? kiaLogo,
    bool? sound,
    Color? customColor,
    bool resetColor = false,
  }) => StartupConfiguration(
    scene: scene ?? this.scene,
    seconds: seconds ?? this.seconds,
    brand: brand ?? this.brand,
    kiaLogo: kiaLogo ?? this.kiaLogo,
    sound: sound ?? this.sound,
    customColor: resetColor ? null : customColor ?? this.customColor,
  );
  static StartupConfiguration load(SharedPreferences? prefs) {
    final name = prefs?.getString('startup_scene');
    final value = prefs?.getInt('startup_color');
    return StartupConfiguration(
      scene: StartupScene.values.firstWhere(
        (s) => s.name == name,
        orElse: () => StartupScene.current,
      ),
      seconds: (prefs?.getInt('startup_seconds') ?? 8).clamp(8, 20),
      brand: prefs?.getString('startup_brand') ?? 'dashcore',
      kiaLogo: prefs?.getString('startup_kia_logo') == 'classic'
          ? 'classic'
          : 'modern',
      sound: prefs?.getBool('startup_sound') ?? false,
      customColor: value == null ? null : Color(value),
    );
  }

  Future<void> save(SharedPreferences prefs) async {
    await prefs.setString('startup_scene', scene.name);
    await prefs.setInt('startup_seconds', seconds.clamp(8, 20));
    await prefs.setString('startup_brand', brand);
    await prefs.setString('startup_kia_logo', kiaLogo);
    await prefs.setBool('startup_sound', sound);
    if (customColor == null) {
      await prefs.remove('startup_color');
    } else {
      await prefs.setInt('startup_color', customColor!.toARGB32());
    }
  }
}
