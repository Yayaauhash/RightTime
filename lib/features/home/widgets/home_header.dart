import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({required this.onPreferences, super.key});

  final VoidCallback onPreferences;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final date = MaterialLocalizations.of(context).formatMediumDate(now);

    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.bolt_rounded,
            color: Colors.white,
            size: 29,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'RightTime',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$date  ·  Jakarta, Indonesia',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
        IconButton(
          tooltip: context.tr('Atur preferensi'),
          onPressed: onPreferences,
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: theme.colorScheme.onSurface,
          ),
          icon: const Icon(Icons.tune_rounded),
        ),
      ],
    );
  }
}
