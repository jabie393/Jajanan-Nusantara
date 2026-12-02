import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../controllers/snack_controller.dart';
import '../models/snack_model.dart';
import '../theme/app_theme.dart';
import '../widgets/lazy_youtube_banner.dart';

/// Detail screen showcasing a snack with 3 internal pill sub-tabs:
/// 0 -> Profil ("Sejarah & Budaya", Screen 4)
/// 1 -> Bahan ("Bahan", Screen 5)
/// 2 -> Video Edukasi ("Video Edukasi", Screen 6)
class SnackDetailScreen extends StatefulWidget {
  const SnackDetailScreen({
    super.key,
    required this.snack,
    required this.controller,
  });

  final SnackItem snack;
  final SnackController controller;

  @override
  State<SnackDetailScreen> createState() => _SnackDetailScreenState();
}

class _SnackDetailScreenState extends State<SnackDetailScreen> {
  int _activeTabIndex = 0;
  bool _isHistoryExpanded = false;

  String get _headerTitle {
    switch (_activeTabIndex) {
      case 0:
        return 'Sejarah & Budaya';
      case 1:
        return 'Bahan';
      case 2:
        return 'Video Edukasi';
      default:
        return 'Sejarah & Budaya';
    }
  }

  Future<void> _onSharePressed() async {
    final SnackItem snack = widget.snack;
    final String shareContent =
        'Kenali ${snack.name} dari ${snack.origin}!\n\n'
        'Jenis: ${snack.category}\n'
        'Cita Rasa: ${snack.taste}\n\n'
        '${snack.shortHistory}\n\n'
        'Dibagikan dari Ensiklopedia Digital Jajanan Nusantara (Jawa Timur - Se-Blitar Raya).';

    try {
      await SharePlus.instance.share(
        ShareParams(
          text: shareContent,
          subject: 'Jajanan Nusantara: ${snack.name}',
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal membuka menu bagikan di perangkat ini.'),
        ),
      );
    }
  }

  Future<void> _onToggleFavorite() async {
    final bool wasFavorite = widget.controller.isFavorite(widget.snack.id);
    await widget.controller.toggleFavorite(widget.snack.id);
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(
            wasFavorite
                ? '${widget.snack.name} dihapus dari favorit.'
                : '${widget.snack.name} ditambahkan ke favorit.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final SnackItem snack = widget.snack;

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            // Deep teal header with back arrow and dynamic sub-tab title.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: SizedBox(
                height: 44,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          Navigator.of(context).pop();
                        },
                        icon: const Icon(
                          Icons.chevron_left_rounded,
                          color: AppColors.background,
                          size: 30,
                        ),
                        tooltip: 'Kembali',
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 48),
                      child: Text(
                        _headerTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.background,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Rounded white sheet containing media banner, tabs, and content.
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    18,
                    18,
                    18,
                    MediaQuery.of(context).padding.bottom + 28,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      // Media banner with lazy YouTube initialization.
                      LazyYoutubeBanner(
                        imageAsset: snack.imageAsset,
                        youtubeVideoId: snack.youtubeVideoId,
                        isVideoTabActive: _activeTabIndex == 2,
                      ),
                      const SizedBox(height: 16),
                      // Title row with Favorite & Share action buttons.
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              snack.name,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          ListenableBuilder(
                            listenable: widget.controller,
                            builder: (BuildContext context, Widget? child) {
                              final bool isFav =
                                  widget.controller.isFavorite(snack.id);
                              return IconButton(
                                onPressed: _onToggleFavorite,
                                visualDensity: VisualDensity.compact,
                                tooltip: isFav
                                    ? 'Hapus dari favorit'
                                    : 'Tambah ke favorit',
                                icon: Icon(
                                  isFav
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  color: isFav
                                      ? AppColors.favoriteAccent
                                      : AppColors.textPrimary,
                                  size: 25,
                                ),
                              );
                            },
                          ),
                          IconButton(
                            onPressed: _onSharePressed,
                            visualDensity: VisualDensity.compact,
                            tooltip: 'Bagikan jajanan',
                            icon: const Icon(
                              Icons.share_outlined,
                              color: AppColors.textPrimary,
                              size: 23,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // 3 Pill Tabs: Profil | Bahan | Video Edukasi.
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _PillTabButton(
                              label: 'Profil',
                              isSelected: _activeTabIndex == 0,
                              onTap: () => setState(() => _activeTabIndex = 0),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _PillTabButton(
                              label: 'Bahan',
                              isSelected: _activeTabIndex == 1,
                              onTap: () => setState(() => _activeTabIndex = 1),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _PillTabButton(
                              label: 'Video Edukasi',
                              isSelected: _activeTabIndex == 2,
                              onTap: () => setState(() => _activeTabIndex = 2),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Dynamic sub-tab content.
                      _buildActiveTabContent(snack),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveTabContent(SnackItem snack) {
    switch (_activeTabIndex) {
      case 0:
        return _buildProfileTab(snack);
      case 1:
        return _buildIngredientsTab(snack);
      case 2:
        return _buildVideoStepsTab(snack);
      default:
        return _buildProfileTab(snack);
    }
  }

  /// Sub-tab 1: Metadata & expandable cultural history (Screen 4).
  Widget _buildProfileTab(SnackItem snack) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _MetadataRow(
          icon: Icons.location_on_outlined,
          label: 'Asal Daerah',
          value: snack.origin,
        ),
        const SizedBox(height: 10),
        _MetadataRow(
          icon: Icons.bakery_dining_outlined,
          label: 'Jenis',
          value: snack.category,
        ),
        const SizedBox(height: 10),
        _MetadataRow(
          icon: Icons.restaurant_outlined,
          label: 'Cita Rasa',
          value: snack.taste,
        ),
        const SizedBox(height: 18),
        const Divider(color: AppColors.borderLight, height: 1),
        const SizedBox(height: 16),
        const _SectionHeading(
          icon: Icons.article_outlined,
          title: 'Sejarah Singkat',
        ),
        if (snack.shortHistory.isNotEmpty ||
            snack.fullHistory.isNotEmpty) ...<Widget>[
          const SizedBox(height: 10),
          Text(
            _isHistoryExpanded ? snack.fullHistory : snack.shortHistory,
            textAlign: TextAlign.left,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
        if (snack.fullHistory.isNotEmpty &&
            snack.fullHistory != snack.shortHistory) ...<Widget>[
          const SizedBox(height: 10),
          InkWell(
            onTap: () {
              setState(() {
                _isHistoryExpanded = !_isHistoryExpanded;
              });
            },
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                _isHistoryExpanded
                    ? 'Tampilkan lebih sedikit'
                    : 'Baca selengkapnya',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// Sub-tab 2: Numbered list of ingredients (Screen 5).
  Widget _buildIngredientsTab(SnackItem snack) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _SectionHeading(
          icon: Icons.receipt_long_outlined,
          title: 'Bahan',
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snack.ingredients.length,
          itemBuilder: (BuildContext context, int index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    width: 24,
                    child: Text(
                      '${index + 1}.',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.5,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      snack.ingredients[index],
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  /// Sub-tab 3: Preparation summary bar, numbered steps, and tips box (Screen 6).
  Widget _buildVideoStepsTab(SnackItem snack) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const _SectionHeading(
          icon: Icons.menu_book_outlined,
          title: 'Langkah Pembuatan',
        ),
        const SizedBox(height: 12),
        // Compact single-row quick-info strip (time, cooking method, difficulty).
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              return FittedBox(
                fit: BoxFit.scaleDown,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      _CookingMetaChip(
                        icon: Icons.schedule_rounded,
                        label: 'Estimasi: ${snack.cookingTime}',
                      ),
                      const SizedBox(width: 10),
                      _CookingMetaChip(
                        icon: Icons.local_fire_department_outlined,
                        label: 'Teknik: ${snack.cookingMethod}',
                      ),
                      const SizedBox(width: 10),
                      _CookingMetaChip(
                        icon: Icons.bar_chart_rounded,
                        label: 'Kesulitan: ${snack.difficulty}',
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        // Numbered steps with deep teal circular badges.
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snack.steps.length,
          itemBuilder: (BuildContext context, int index) {
            final CookingStep step = snack.steps[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 28,
                    height: 28,
                    margin: const EdgeInsets.only(top: 1),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: AppColors.background,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          step.title,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          step.description,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12.5,
                height: 1.45,
              ),
              children: <InlineSpan>[
                const TextSpan(
                  text: 'Tips: ',
                  style: TextStyle(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                TextSpan(text: snack.tips),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PillTabButton extends StatelessWidget {
  const _PillTabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.primary : AppColors.pillInactive,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 36,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isSelected ? AppColors.background : AppColors.textPrimary,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _MetadataRow extends StatelessWidget {
  const _MetadataRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, color: AppColors.textPrimary, size: 20),
        const SizedBox(width: 10),
        SizedBox(
          width: 92,
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const Text(
          ': ',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.icon,
    required this.title,
  });

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, color: AppColors.textPrimary, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _CookingMetaChip extends StatelessWidget {
  const _CookingMetaChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 14, color: AppColors.primary),
        const SizedBox(width: 4),
        Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
