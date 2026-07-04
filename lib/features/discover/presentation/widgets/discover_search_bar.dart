import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/discover_providers.dart';

class DiscoverSearchBar extends ConsumerWidget {
  const DiscoverSearchBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeFilters = ref.watch(filterNotifierProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Search Input Box matching mockup
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: AppPalette.shadowDeep,
                  blurRadius: 16,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppPalette.white.withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppPalette.white.withValues(alpha: 0.9),
                      width: 1.2,
                    ),
                  ),
                  child: TextField(
                    onChanged: (val) {
                      ref.read(searchNotifierProvider.notifier).setQuery(val);
                    },
                    style: const TextStyle(
                      color: AppPalette.primaryText,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Etkinlik, mekan veya kategori ara...',
                      hintStyle: TextStyle(
                        color: AppPalette.secondaryText,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w400,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      prefixIcon: Icon(Icons.search_rounded, color: AppPalette.secondaryText, size: 20),
                      suffixIcon: Icon(Icons.tune_rounded, color: AppPalette.primaryText, size: 18),
                      contentPadding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10.0),

          // Filters Row matching mockup
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChip(
                  label: 'Tümü',
                  filterKey: 'all',
                  isActive: activeFilters.isEmpty || activeFilters.contains('all'),
                ),
                const SizedBox(width: 6.0),
                _FilterChip(
                  label: 'Etkinlik',
                  filterKey: 'events',
                  isActive: activeFilters.contains('events'),
                ),
                const SizedBox(width: 6.0),
                _FilterChip(
                  label: 'İşletme',
                  filterKey: 'businesses',
                  isActive: activeFilters.contains('businesses'),
                ),
                const SizedBox(width: 6.0),
                _FilterChip(
                  label: 'Topluluk',
                  filterKey: 'community',
                  isActive: activeFilters.contains('community'),
                ),
                const SizedBox(width: 6.0),
                _FilterChip(
                  label: 'Kampüs',
                  filterKey: 'campus',
                  isActive: activeFilters.contains('campus'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends ConsumerWidget {
  final String label;
  final String filterKey;
  final bool isActive;

  const _FilterChip({
    required this.label,
    required this.filterKey,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () {
        if (filterKey == 'all') {
          ref.read(filterNotifierProvider.notifier).clearFilters();
        } else {
          ref.read(filterNotifierProvider.notifier).toggleFilter(filterKey);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 7.0),
        decoration: BoxDecoration(
          color: isActive ? AppPalette.primary : AppPalette.chipBackground,
          borderRadius: BorderRadius.circular(20.0),
          border: Border.all(
            color: isActive ? AppPalette.primary : AppPalette.chipBorder,
            width: 1.0,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            color: isActive ? AppPalette.white : AppPalette.primaryText,
            letterSpacing: -0.2,
          ),
        ),
      ),
    );
  }
}
