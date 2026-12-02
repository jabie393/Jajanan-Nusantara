import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../theme/app_theme.dart';

/// Memory-efficient media banner for the snack detail screen.
///
/// Always renders a lightweight local thumbnail first and only instantiates
/// [YoutubePlayerController] when the user explicitly taps the Play button on
/// the Video Edukasi tab. Disposes the player automatically when leaving the
/// video tab to keep RAM consumption minimal on low-range Android devices.
class LazyYoutubeBanner extends StatefulWidget {
  const LazyYoutubeBanner({
    super.key,
    required this.imageAsset,
    required this.youtubeVideoId,
    required this.isVideoTabActive,
  });

  final String imageAsset;
  final String youtubeVideoId;
  final bool isVideoTabActive;

  @override
  State<LazyYoutubeBanner> createState() => _LazyYoutubeBannerState();
}

class _LazyYoutubeBannerState extends State<LazyYoutubeBanner> {
  YoutubePlayerController? _youtubeController;
  bool _isCheckingConnection = false;
  bool _isOfflineError = false;

  @override
  void didUpdateWidget(covariant LazyYoutubeBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Immediately release WebView / YouTube player memory when leaving video tab.
    if (oldWidget.isVideoTabActive && !widget.isVideoTabActive) {
      _disposePlayer();
      _isOfflineError = false;
      _isCheckingConnection = false;
    }
  }

  @override
  void dispose() {
    _disposePlayer();
    super.dispose();
  }

  void _disposePlayer() {
    final YoutubePlayerController? controller = _youtubeController;
    _youtubeController = null;
    if (controller != null) {
      controller.close();
    }
  }

  Future<bool> _hasInternetConnection() async {
    if (kIsWeb) {
      return true;
    }
    try {
      final List<InternetAddress> result = await InternetAddress.lookup(
        'youtube.com',
      ).timeout(const Duration(seconds: 4));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<void> _onPlayPressed() async {
    if (_isCheckingConnection || widget.youtubeVideoId.trim().isEmpty) return;

    setState(() {
      _isCheckingConnection = true;
      _isOfflineError = false;
    });

    final bool isOnline = await _hasInternetConnection();
    if (!mounted || !widget.isVideoTabActive) return;

    if (!isOnline) {
      setState(() {
        _isCheckingConnection = false;
        _isOfflineError = true;
      });
      return;
    }

    final YoutubePlayerController controller =
        YoutubePlayerController.fromVideoId(
      videoId: widget.youtubeVideoId,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showFullscreenButton: true,
        enableCaption: false,
      ),
    );

    setState(() {
      _isCheckingConnection = false;
      _youtubeController = controller;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: _buildBannerContent(),
      ),
    );
  }

  Widget _buildBannerContent() {
    if (widget.isVideoTabActive && _youtubeController != null) {
      return YoutubePlayer(
        controller: _youtubeController!,
        aspectRatio: 16 / 10,
        backgroundColor: AppColors.primaryDark,
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Image.asset(
          widget.imageAsset,
          fit: BoxFit.cover,
          // Keep decoded hero bitmap bounded in RAM.
          cacheWidth: 800,
          cacheHeight: 500,
          errorBuilder: (
            BuildContext context,
            Object error,
            StackTrace? stackTrace,
          ) {
            return Container(
              color: AppColors.surfaceLight,
              alignment: Alignment.center,
              child: const Icon(
                Icons.image_not_supported_outlined,
                color: AppColors.primary,
                size: 40,
              ),
            );
          },
        ),
        if (widget.isVideoTabActive) _buildVideoOverlay(),
      ],
    );
  }

  Widget _buildVideoOverlay() {
    if (_isOfflineError) {
      return Container(
        color: const Color(0xCC082D30),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(
              Icons.wifi_off_rounded,
              color: AppColors.accentGold,
              size: 32,
            ),
            const SizedBox(height: 8),
            const Text(
              'Koneksi internet tidak tersedia',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.background,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Hubungkan ke internet untuk memutar video edukasi. Langkah pembuatan tetap bisa dibaca offline di bawah.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFFE0ECEC),
                fontSize: 11.5,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _isOfflineError = false;
                    });
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.background,
                    side: const BorderSide(color: Colors.white54),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('Tutup', style: TextStyle(fontSize: 12)),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _onPlayPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentGold,
                    foregroundColor: AppColors.primaryDark,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Coba Lagi',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return Material(
      color: const Color(0x40000000),
      child: InkWell(
        onTap: _onPlayPressed,
        child: Center(
          child: _isCheckingConnection
              ? const SizedBox(
                  width: 42,
                  height: 42,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: AppColors.background,
                  ),
                )
              : Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: const Color(0x991C2629),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.background,
                      width: 2.2,
                    ),
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: AppColors.background,
                    size: 36,
                  ),
                ),
        ),
      ),
    );
  }
}
