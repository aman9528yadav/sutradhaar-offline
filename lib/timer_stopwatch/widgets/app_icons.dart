import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum AppGlyph {
  arrowLeft,
  play,
  pause,
  reset,
  flag,
  expand,
  minimize,
  settings,
  sun,
  moon,
  volumeOn,
  volumeOff,
  keypad,
  repeat,
  bookmark,
  trash,
  copy,
  download,
  share,
  close,
  rotate,
  plus,
  check,
  target,
  tag,
  sliders,
  layers,
  clock,
  stopwatch,
}

class AppIcon extends StatelessWidget {
  final AppGlyph glyph;
  final double size;
  final Color color;

  const AppIcon(
    this.glyph, {
    super.key,
    this.size = 16,
    required this.color,
  });

  IconData _lucideData() {
    switch (glyph) {
      case AppGlyph.arrowLeft:
        return LucideIcons.arrowLeft;
      case AppGlyph.play:
        return LucideIcons.play;
      case AppGlyph.pause:
        return LucideIcons.pause;
      case AppGlyph.reset:
        return LucideIcons.rotateCcw;
      case AppGlyph.flag:
        return LucideIcons.flag;
      case AppGlyph.expand:
        return LucideIcons.maximize2;
      case AppGlyph.minimize:
        return LucideIcons.minimize2;
      case AppGlyph.settings:
        return LucideIcons.settings;
      case AppGlyph.sun:
        return LucideIcons.sun;
      case AppGlyph.moon:
        return LucideIcons.moon;
      case AppGlyph.volumeOn:
        return LucideIcons.volume2;
      case AppGlyph.volumeOff:
        return LucideIcons.volumeX;
      case AppGlyph.keypad:
        return LucideIcons.calculator;
      case AppGlyph.repeat:
        return LucideIcons.repeat;
      case AppGlyph.bookmark:
        return LucideIcons.bookmark;
      case AppGlyph.trash:
        return LucideIcons.trash2;
      case AppGlyph.copy:
        return LucideIcons.copy;
      case AppGlyph.download:
        return LucideIcons.download;
      case AppGlyph.share:
        return LucideIcons.share2;
      case AppGlyph.close:
        return LucideIcons.x;
      case AppGlyph.rotate:
        return LucideIcons.refreshCw;
      case AppGlyph.plus:
        return LucideIcons.plus;
      case AppGlyph.check:
        return LucideIcons.check;
      case AppGlyph.target:
        return LucideIcons.target;
      case AppGlyph.tag:
        return LucideIcons.tag;
      case AppGlyph.sliders:
        return LucideIcons.slidersHorizontal;
      case AppGlyph.layers:
        return LucideIcons.layers;
      case AppGlyph.clock:
        return LucideIcons.clock;
      case AppGlyph.stopwatch:
        return LucideIcons.timer;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Icon(
      _lucideData(),
      size: size,
      color: color,
    );
  }
}
