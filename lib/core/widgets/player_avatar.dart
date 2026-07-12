import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

const List<List<Color>> _avatarPalettes = [
  [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
  [Color(0xFF2DD4BF), Color(0xFF0D9488)],
  [Color(0xFFFBBF24), Color(0xFFB45309)],
  [Color(0xFF60A5FA), Color(0xFF2563EB)],
  [Color(0xFFF472B6), Color(0xFFBE185D)],
  [Color(0xFF34D399), Color(0xFF047857)],
];

/// Circular initial badge with a gradient derived from the player's name.
class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar({
    super.key,
    required this.name,
    this.size = 44,
    this.highlighted = false,
  });

  final String name;
  final double size;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final List<Color> palette =
        _avatarPalettes[name.hashCode.abs() % _avatarPalettes.length];
    final String initial = name.trim().isEmpty
        ? '?'
        : name.trim().characters.first.toUpperCase();

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette,
        ),
        border: Border.all(
          color: highlighted ? AppColors.textPrimary : Colors.transparent,
          width: 2,
        ),
        boxShadow: highlighted
            ? [
                BoxShadow(
                  color: palette.first.withValues(alpha: 0.5),
                  blurRadius: 14,
                ),
              ]
            : null,
      ),
      child: Text(
        initial,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: size * 0.42,
            ),
      ),
    );
  }
}
