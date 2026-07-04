import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/consent_dialog.dart';
import '../core/services/feature_flag_service.dart';
import '../core/services/consent_service.dart';
import '../features/auth/presentation/providers/auth_providers.dart';
import '../core/widgets/guest_placeholder_widget.dart';
import '../core/widgets/lokasyon_logo.dart';

class AppShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({
    super.key,
    required this.navigationShell,
  });

  void _onTabSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  void _showCreateBottomSheet(BuildContext context, WidgetRef ref) {
    final isLoggedIn = ref.read(authNotifierProvider).value != null;
    if (!isLoggedIn) {
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (context) {
          return ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                color: AppPalette.white.withValues(alpha: 0.9),
                padding: const EdgeInsets.only(top: 12),
                child: const SafeArea(
                  child: GuestPlaceholderWidget(
                    message: 'Paylaşım yapmak, anı eklemek ve etkinlik oluşturmak için giriş yapmalısınız.',
                  ),
                ),
              ),
            ),
          );
        },
      );
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              color: AppPalette.white.withValues(alpha: 0.92),
              child: DraggableScrollableSheet(
                initialChildSize: 0.42,
                maxChildSize: 0.65,
                minChildSize: 0.3,
                expand: false,
                builder: (context, scrollController) {
                  return Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: ListView(
                      controller: scrollController,
                      children: [
                        Center(
                          child: Container(
                            width: 36,
                            height: 5,
                            decoration: BoxDecoration(
                              color: AppPalette.darkAccent.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(2.5),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Yeni Paylaşım',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppPalette.primaryText,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 24),
                        _CreateOptionTile(
                          icon: Icons.push_pin_rounded,
                          iconBg: AppPalette.primary,
                          title: 'Anı Ekle (Pin)',
                          subtitle: 'Bulunduğun yere kalıcı bir anı bırak',
                          onTap: () {
                            Navigator.pop(context);
                            context.push('/create-memory');
                          },
                        ),
                        const SizedBox(height: 12),
                        _CreateOptionTile(
                          icon: Icons.event_rounded,
                          iconBg: AppPalette.darkAccent,
                          title: 'Etkinlik Oluştur',
                          subtitle: 'Arkadaşlarını veya insanları bir araya getir',
                          onTap: () {
                            Navigator.pop(context);
                            context.push('/create-event');
                          },
                        ),
                        const SizedBox(height: 12),
                        _CreateOptionTile(
                          icon: Icons.auto_awesome_rounded,
                          iconBg: AppPalette.warmAccent,
                          title: 'Hikaye Ekle',
                          subtitle: '24 saatlik anlık bir an paylaş',
                          onTap: () {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Hikaye özelliği yakında sizlerle!'),
                                backgroundColor: AppPalette.primary,
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        _CreateOptionTile(
                          icon: Icons.storefront_rounded,
                          iconBg: AppPalette.secondaryText,
                          title: 'İşletme Değerlendirmesi',
                          subtitle: 'İşletme hakkında düşüncelerini paylaş',
                          onTap: () {
                            Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  void _showChatComingSoon(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppPalette.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppPalette.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.chat_bubble_outline_rounded,
            color: AppPalette.primary,
            size: 36,
          ),
        ),
        title: const Text(
          'Sohbet',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppPalette.primaryText,
          ),
        ),
        content: const Text(
          'Sohbet özelliği yakında sizlerle! Harita üzerindeki diğer gezginlerle anlık mesajlaşma çok yakında açılıyor.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppPalette.secondaryText, fontSize: 14),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppPalette.primary,
              foregroundColor: AppPalette.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(consentNotifierProvider);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ConsentDialog.showIfNeeded(context, ref);
    });

    final businessEnabled = ref.watch(
      featureFlagNotifierProvider.select((f) => f.enableBusinessDirectory),
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.settings_outlined, color: AppPalette.darkAccent),
          onPressed: () => context.push('/settings'),
        ),
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            LokasyonLogo(
              size: 26,
              heroTag: 'app_logo',
            ),
            SizedBox(width: 8),
            Text(
              'Lokasyon',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                color: AppPalette.primaryText,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle_outlined, color: AppPalette.darkAccent),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Main content screen
          navigationShell,

          // ── Apple Liquid Glass Floating Navigation Bar ──────────────────
          Positioned(
            left: 18,
            right: 18,
            bottom: 24,
            child: _LiquidGlassBottomNav(
              currentIndex: navigationShell.currentIndex,
              businessEnabled: businessEnabled,
              onTabSelected: _onTabSelected,
              onCreateTap: () => _showCreateBottomSheet(context, ref),
              onChatTap: () => _showChatComingSoon(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _CreateOptionTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _CreateOptionTile({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppPalette.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: AppPalette.shadowColor,
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconBg,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppPalette.white, size: 20),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppPalette.primaryText,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color: AppPalette.secondaryText,
            fontSize: 12,
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppPalette.secondaryText),
        onTap: onTap,
      ),
    );
  }
}

// ── Liquid Glass Bottom Navigation Bar ────────────────────────────────────────
class _LiquidGlassBottomNav extends StatelessWidget {
  final int currentIndex;
  final bool businessEnabled;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onCreateTap;
  final VoidCallback onChatTap;

  const _LiquidGlassBottomNav({
    required this.currentIndex,
    required this.businessEnabled,
    required this.onTabSelected,
    required this.onCreateTap,
    required this.onChatTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(36),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A827148), // Warm soft shadow
            blurRadius: 24,
            spreadRadius: 2,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(36),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppPalette.white.withValues(alpha: 0.72), // 72% opacity Liquid Glass
              borderRadius: BorderRadius.circular(36),
              border: Border.all(
                color: AppPalette.white.withValues(alpha: 0.6),
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // 1. Keşfet
                _GlassNavItem(
                  icon: Icons.map_outlined,
                  activeIcon: Icons.map_rounded,
                  label: 'Keşfet',
                  isSelected: currentIndex == 0,
                  onTap: () => onTabSelected(0),
                ),

                // 2. Akış
                _GlassNavItem(
                  icon: Icons.dynamic_feed_outlined,
                  activeIcon: Icons.dynamic_feed_rounded,
                  label: 'Akış',
                  isSelected: currentIndex == 1,
                  onTap: () => onTabSelected(1),
                ),

                // 3. Center FAB (+)
                _GlassCenterButton(onTap: onCreateTap),

                // 4. Sohbet
                _GlassNavItem(
                  icon: Icons.chat_bubble_outline_rounded,
                  activeIcon: Icons.chat_bubble_rounded,
                  label: 'Sohbet',
                  isSelected: false,
                  onTap: onChatTap,
                  comingSoon: true,
                ),

                // 5. İşletmeler
                _GlassNavItem(
                  icon: Icons.storefront_outlined,
                  activeIcon: Icons.storefront_rounded,
                  label: 'İşletmeler',
                  isSelected: currentIndex == 2 && businessEnabled,
                  onTap: businessEnabled ? () => onTabSelected(2) : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassNavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  final bool comingSoon;

  const _GlassNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.comingSoon = false,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = AppPalette.primary;
    final inactiveColor = AppPalette.secondaryText;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: isSelected ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? activeColor.withValues(alpha: 0.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isSelected ? activeIcon : icon,
                    color: isSelected ? activeColor : inactiveColor,
                    size: 22,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? activeColor : inactiveColor,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
              if (comingSoon)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppPalette.warmAccent,
                      shape: BoxShape.circle,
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

class _GlassCenterButton extends StatefulWidget {
  final VoidCallback onTap;

  const _GlassCenterButton({required this.onTap});

  @override
  State<_GlassCenterButton> createState() => _GlassCenterButtonState();
}

class _GlassCenterButtonState extends State<_GlassCenterButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 150),
        child: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: AppPalette.primary,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppPalette.primary.withValues(alpha: 0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: AppPalette.white.withValues(alpha: 0.5),
              width: 1.5,
            ),
          ),
          child: const Icon(
            Icons.add_rounded,
            color: AppPalette.white,
            size: 28,
          ),
        ),
      ),
    );
  }
}
