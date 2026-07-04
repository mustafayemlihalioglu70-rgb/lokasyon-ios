import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/discover_providers.dart';
import '../../domain/entities/discover_marker.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import 'package:go_router/go_router.dart';

class MarkerBottomSheet extends ConsumerWidget {
  const MarkerBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMarker = ref.watch(selectedMarkerNotifierProvider);
    if (selectedMarker == null) return const SizedBox.shrink();

    return Align(
      alignment: Alignment.bottomCenter,
      child: FractionallySizedBox(
        heightFactor: 0.48,
        child: Container(
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(28.0)),
            boxShadow: [
              BoxShadow(
                color: AppPalette.shadowDeep,
                blurRadius: 24.0,
                offset: Offset(0, -6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28.0)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                color: AppPalette.white.withValues(alpha: 0.92),
                child: ref.watch(authNotifierProvider).value != null
                    ? _buildContent(context, ref, selectedMarker)
                    : _buildGuestContent(context, ref),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, DiscoverMarker marker) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Apple Drag handle bar
        Center(
          child: Container(
            margin: const EdgeInsets.only(top: 12.0, bottom: 16.0),
            width: 38.0,
            height: 4.5,
            decoration: BoxDecoration(
              color: AppPalette.darkAccent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10.0),
            ),
          ),
        ),

        // Body scroll area
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title and Badge
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        marker.title,
                        style: const TextStyle(
                          fontSize: 20.0,
                          fontWeight: FontWeight.w700,
                          color: AppPalette.primaryText,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildTypeBadge(marker),
                  ],
                ),
                const SizedBox(height: 6.0),

                // Location Coordinate
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded, size: 15, color: AppPalette.primary),
                    const SizedBox(width: 4),
                    Text(
                      '${marker.latitude.toStringAsFixed(5)}, ${marker.longitude.toStringAsFixed(5)}',
                      style: const TextStyle(
                        fontSize: 12.0,
                        color: AppPalette.secondaryText,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16.0),

                // Marker Image Card
                if (marker.imageUrl != null && marker.imageUrl!.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16.0),
                    child: Image.network(
                      marker.imageUrl!,
                      height: 130,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _buildImagePlaceholder(),
                    ),
                  )
                else
                  _buildImagePlaceholder(),

                const SizedBox(height: 16.0),

                // Description
                Text(
                  marker.description,
                  style: const TextStyle(
                    fontSize: 14.0,
                    color: AppPalette.primaryText,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20.0),
              ],
            ),
          ),
        ),

        // Bottom Action Bar
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppPalette.borderSubtle),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ActionButton(
                  icon: Icons.navigation_rounded,
                  label: 'Yol Tarifi',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Yol tarifi başlatılıyor: ${marker.title}')),
                    );
                  },
                ),
                _ActionButton(
                  icon: Icons.bookmark_border_rounded,
                  label: 'Kaydet',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Konum kaydedildi.')),
                    );
                  },
                ),
                _ActionButton(
                  icon: Icons.share_rounded,
                  label: 'Paylaş',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Paylaşım bağlantısı kopyalandı.')),
                    );
                  },
                ),
                _ActionButton(
                  icon: Icons.close_rounded,
                  label: 'Kapat',
                  color: AppPalette.secondaryText,
                  onTap: () {
                    ref.read(selectedMarkerNotifierProvider.notifier).select(null);
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGuestContent(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppPalette.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.lock_person_rounded, color: AppPalette.primary, size: 24),
              ),
              const SizedBox(width: 12),
              const Text(
                'Giriş Yapmanız Gerekiyor',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppPalette.primaryText),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Bu konumdaki paylaşımları, anıları, etkinlikleri ve yorumları incelemek için giriş yapmanız gerekmektedir.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.5, color: AppPalette.secondaryText, height: 1.4),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    ref.read(selectedMarkerNotifierProvider.notifier).select(null);
                    context.push('/login');
                  },
                  child: const Text('Giriş Yap'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    ref.read(selectedMarkerNotifierProvider.notifier).select(null);
                    context.push('/register');
                  },
                  child: const Text('Kayıt Ol'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => ref.read(selectedMarkerNotifierProvider.notifier).select(null),
            child: const Text('Kapat', style: TextStyle(color: AppPalette.secondaryText)),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeBadge(DiscoverMarker marker) {
    Color badgeColor = AppPalette.primary;
    String badgeText = 'Hatıra';

    switch (marker.type) {
      case DiscoverMarkerType.memory:
        badgeColor = AppPalette.primary;
        badgeText = 'Hatıra';
        break;
      case DiscoverMarkerType.event:
        badgeColor = AppPalette.darkAccent;
        badgeText = 'Etkinlik';
        break;
      case DiscoverMarkerType.business:
        badgeColor = AppPalette.darkAccent;
        badgeText = 'Mekan';
        break;
      case DiscoverMarkerType.sponsoredBusiness:
        badgeColor = AppPalette.warmAccent;
        badgeText = 'Sponsorlu';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: badgeColor.withValues(alpha: 0.4), width: 1.0),
      ),
      child: Text(
        badgeText,
        style: TextStyle(
          color: badgeColor,
          fontWeight: FontWeight.w700,
          fontSize: 11.5,
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      height: 120,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppPalette.background,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppPalette.borderSubtle, width: 1.0),
      ),
      child: const Center(
        child: Icon(Icons.image_outlined, size: 36, color: AppPalette.darkAccent),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppPalette.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.0),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: activeColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: activeColor, size: 18),
            ),
            const SizedBox(height: 4.0),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.0,
                color: AppPalette.primaryText,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
