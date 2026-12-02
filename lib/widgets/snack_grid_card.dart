import 'package:flutter/material.dart';

import '../models/snack_model.dart';
import '../theme/app_theme.dart';

/// Compact 3-column grid card displaying a memory-optimized snack thumbnail
/// and centered title matching the Home and Favorites screens.
class SnackGridCard extends StatelessWidget {
  const SnackGridCard({
    super.key,
    required this.snack,
    required this.onTap,
  });

  final SnackItem snack;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x10085457),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(14),
                    bottom: Radius.circular(10),
                  ),
                  child: Image.asset(
                    snack.imageAsset,
                    fit: BoxFit.cover,
                    // Constrain decoded bitmap size in RAM for low-range devices.
                    cacheWidth: 320,
                    cacheHeight: 260,
                    errorBuilder: (
                      BuildContext context,
                      Object error,
                      StackTrace? stackTrace,
                    ) {
                      return Container(
                        color: AppColors.surfaceLight,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.restaurant_rounded,
                          color: AppColors.primary,
                          size: 28,
                        ),
                      );
                    },
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                child: Text(
                  snack.name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
