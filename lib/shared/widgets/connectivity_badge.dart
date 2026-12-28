/// Layer: Presentation (Shared widget)
/// Purpose: Visual Online / Offline pill with tooltip and screen-reader label.
///
/// Note: this widget renders whatever `online` value it is given. Wiring live
/// connectivity (`connectivity_plus` / `internet_connection_checker_plus`) into
/// a provider and passing it here is a planned follow-up.
library;

import 'package:flutter/material.dart';

import 'package:movie_showcase/core/theme/app_colors.dart';

class ConnectivityBadge extends StatelessWidget {
  const ConnectivityBadge({super.key, required this.online});

  final bool online;

  @override
  Widget build(BuildContext context) {
    final color = online ? AppColors.teal : AppColors.orange;
    final label = online ? 'Online' : 'Offline';

    return Semantics(
      label: online ? 'You are online' : 'You are offline',
      child: Tooltip(
        message: online
            ? 'Internet connection is available'
            : 'No internet connection — local catalog is available',
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: .16),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: color.withValues(alpha: .70)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                online ? Icons.cloud_done_rounded : Icons.wifi_off_rounded,
                size: 16,
                color: color,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(fontWeight: FontWeight.w800, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
