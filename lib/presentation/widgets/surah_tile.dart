import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/surah.dart';

/// A single row in the catalogue. The leading badge shows the surah number in
/// a rotated-square "ayah marker" motif, echoing Quranic manuscript styling.
class SurahTile extends StatelessWidget {
  const SurahTile({
    super.key,
    required this.surah,
    required this.onTap,
    this.isPlaying = false,
  });

  final Surah surah;
  final VoidCallback onTap;
  final bool isPlaying;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: Row(
            children: [
              _NumberBadge(number: surah.number, active: isPlaying),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      surah.englishName,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isPlaying
                            ? AppTheme.primary
                            : AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${surah.englishNameTranslation} · '
                      '${surah.numberOfAyahs} ayahs · ${surah.revelationType}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                surah.name,
                style: const TextStyle(
                  fontSize: 18,
                  color: AppTheme.accent,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rotated square containing the surah number — a nod to the diamond ayah
/// markers found in Mushaf typography.
class _NumberBadge extends StatelessWidget {
  const _NumberBadge({required this.number, required this.active});
  final int number;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: 0.785398, // 45°
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: active
                    ? AppTheme.primary.withValues(alpha: 0.18)
                    : AppTheme.surfaceAlt,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: active ? AppTheme.primary : AppTheme.surfaceAlt,
                  width: 1.2,
                ),
              ),
            ),
          ),
          Text(
            '$number',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: active ? AppTheme.primary : AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
