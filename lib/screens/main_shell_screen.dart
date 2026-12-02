import 'package:flutter/material.dart';

import '../controllers/snack_controller.dart';
import '../models/snack_model.dart';
import '../theme/app_theme.dart';
import '../widgets/floating_bottom_nav.dart';
import '../widgets/snack_grid_card.dart';
import 'snack_detail_screen.dart';

/// Main shell screen hosting the Home ("Koleksi Jajanan") and Favorites
/// ("Favorit") views with a shared deep teal search header and floating pill
/// bottom navigation bar (Screens 2 & 3).
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({
    super.key,
    required this.controller,
  });

  final SnackController controller;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _selectedTabIndex = 0;
  late final PageController _pageController;
  late final TextEditingController _homeSearchController;
  late final TextEditingController _favoriteSearchController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedTabIndex);
    _homeSearchController = TextEditingController(
      text: widget.controller.homeSearchQuery,
    );
    _favoriteSearchController = TextEditingController(
      text: widget.controller.favoriteSearchQuery,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _homeSearchController.dispose();
    _favoriteSearchController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (_selectedTabIndex == index) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _selectedTabIndex = index;
    });
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    }
  }

  TextEditingController get _activeSearchController =>
      _selectedTabIndex == 0 ? _homeSearchController : _favoriteSearchController;

  void _onSearchChanged(String value) {
    if (_selectedTabIndex == 0) {
      widget.controller.setHomeSearchQuery(value);
    } else {
      widget.controller.setFavoriteSearchQuery(value);
    }
  }

  void _clearActiveSearch() {
    _activeSearchController.clear();
    _onSearchChanged('');
  }

  void _openSnackDetail(SnackItem snack) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => SnackDetailScreen(
          snack: snack,
          controller: widget.controller,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String headerTitle =
        _selectedTabIndex == 0 ? 'Koleksi Jajanan' : 'Favorit';

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            // Deep teal header with title and search bar.
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Column(
                children: <Widget>[
                  Text(
                    headerTitle,
                    style: const TextStyle(
                      color: AppColors.background,
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SearchInputField(
                    controller: _activeSearchController,
                    onChanged: _onSearchChanged,
                    onClear: _clearActiveSearch,
                  ),
                ],
              ),
            ),
            // White rounded content body with floating bottom navigation.
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(26),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(26),
                  ),
                  child: Stack(
                    children: <Widget>[
                      ListenableBuilder(
                        listenable: widget.controller,
                        builder: (BuildContext context, Widget? child) {
                          if (widget.controller.isLoading) {
                            return const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primary,
                              ),
                            );
                          }

                          if (widget.controller.errorMessage != null) {
                            return _EmptyOrErrorState(
                              icon: Icons.error_outline_rounded,
                              title: 'Terjadi Kesalahan',
                              subtitle: widget.controller.errorMessage!,
                              actionLabel: 'Muat Ulang',
                              onAction: widget.controller.initialize,
                            );
                          }

                          return PageView(
                            controller: _pageController,
                            onPageChanged: (int index) {
                              if (_selectedTabIndex == index) return;
                              FocusScope.of(context).unfocus();
                              setState(() {
                                _selectedTabIndex = index;
                              });
                            },
                            children: <Widget>[
                              _buildSnackGrid(
                                snacks: widget.controller.filteredHomeSnacks,
                                isFavoritesTab: false,
                                hasActiveSearch: widget
                                    .controller.homeSearchQuery
                                    .trim()
                                    .isNotEmpty,
                              ),
                              _buildSnackGrid(
                                snacks:
                                    widget.controller.filteredFavoriteSnacks,
                                isFavoritesTab: true,
                                hasActiveSearch: widget
                                    .controller.favoriteSearchQuery
                                    .trim()
                                    .isNotEmpty,
                              ),
                            ],
                          );
                        },
                      ),
                      // Floating white capsule navigation bar.
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: MediaQuery.of(context).padding.bottom + 20,
                        child: Center(
                          child: FloatingBottomNav(
                            currentIndex: _selectedTabIndex,
                            onTabSelected: _selectTab,
                          ),
                        ),
                      ),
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

  Widget _buildSnackGrid({
    required List<SnackItem> snacks,
    required bool isFavoritesTab,
    required bool hasActiveSearch,
  }) {
    if (snacks.isEmpty) {
      if (hasActiveSearch) {
        return _EmptyOrErrorState(
          icon: Icons.search_off_rounded,
          title: 'Jajanan Tidak Ditemukan',
          subtitle:
              'Coba gunakan kata kunci lain, seperti Klepon, Onde-Onde, atau Gethuk.',
          actionLabel: 'Hapus Pencarian',
          onAction: _clearActiveSearch,
        );
      }

      if (isFavoritesTab) {
        return _EmptyOrErrorState(
          icon: Icons.favorite_border_rounded,
          title: 'Belum Ada Jajanan Favorit',
          subtitle:
              'Ketuk ikon hati pada halaman detail jajanan untuk menyimpannya ke daftar favoritmu.',
          actionLabel: 'Lihat Koleksi',
          onAction: () => _selectTab(0),
        );
      }

      return const _EmptyOrErrorState(
        icon: Icons.restaurant_menu_rounded,
        title: 'Koleksi Jajanan Kosong',
        subtitle: 'Data jajanan belum tersedia saat ini.',
      );
    }

    return GridView.builder(
      key: PageStorageKey<String>(
        isFavoritesTab ? 'favorites_grid' : 'home_grid',
      ),
      padding: EdgeInsets.fromLTRB(
        16,
        22,
        16,
        MediaQuery.of(context).padding.bottom + 104,
      ),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 16,
        childAspectRatio: 0.78,
      ),
      itemCount: snacks.length,
      itemBuilder: (BuildContext context, int index) {
        final SnackItem snack = snacks[index];
        return SnackGridCard(
          snack: snack,
          onTap: () => _openSnackDetail(snack),
        );
      },
    );
  }
}

class _SearchInputField extends StatelessWidget {
  const _SearchInputField({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (BuildContext context, TextEditingValue value, Widget? child) {
        return SizedBox(
          height: 44,
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            textInputAction: TextInputAction.search,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
            ),
            decoration: InputDecoration(
              hintText: 'Cari jajanan...',
              hintStyle: const TextStyle(
                color: AppColors.navInactive,
                fontSize: 13.5,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.navInactive,
                size: 20,
              ),
              suffixIcon: value.text.isNotEmpty
                  ? IconButton(
                      onPressed: onClear,
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.navInactive,
                        size: 18,
                      ),
                      tooltip: 'Hapus pencarian',
                    )
                  : null,
              filled: true,
              fillColor: AppColors.background,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EmptyOrErrorState extends StatelessWidget {
  const _EmptyOrErrorState({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 0, 32, 88),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: AppColors.primary,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
            if (actionLabel != null && onAction != null) ...<Widget>[
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                ),
                child: Text(
                  actionLabel!,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
