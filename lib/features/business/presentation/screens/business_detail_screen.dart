import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';

class BusinessDetailScreen extends StatelessWidget {
  final String businessId;

  const BusinessDetailScreen({super.key, required this.businessId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.background,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // Hero Image Header
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                backgroundColor: AppPalette.background,
                leading: const SizedBox.shrink(), // Custom floating button below
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?auto=format&fit=crop&w=1200&q=80',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: AppPalette.darkAccent,
                          child: const Center(
                            child: Icon(Icons.storefront_rounded, size: 64, color: AppPalette.white),
                          ),
                        ),
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.black54, Colors.transparent, Colors.black87],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: [0.0, 0.4, 1.0],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 20,
                        left: 20,
                        right: 20,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppPalette.primary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Kahve & Kafe',
                                style: TextStyle(color: AppPalette.white, fontSize: 11, fontWeight: FontWeight.w700),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Velvet Roastery & Artisan Coffee',
                              style: TextStyle(
                                color: AppPalette.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Content Body
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Rating and Location Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppPalette.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppPalette.borderSubtle),
                          boxShadow: const [
                            BoxShadow(
                              color: AppPalette.shadowColor,
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppPalette.warmAccent.withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.star_rounded, color: AppPalette.warmAccent, size: 24),
                            ),
                            const SizedBox(width: 12),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '4.9 Puan',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppPalette.primaryText),
                                ),
                                Text(
                                  '128 Değerlendirme',
                                  style: TextStyle(fontSize: 12, color: AppPalette.secondaryText),
                                ),
                              ],
                            ),
                            const Spacer(),
                            Container(
                              height: 36,
                              width: 1,
                              color: AppPalette.borderSubtle,
                            ),
                            const Spacer(),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'Moda, Kadıköy',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppPalette.primary),
                                ),
                                Text(
                                  'İstanbul',
                                  style: TextStyle(fontSize: 12, color: AppPalette.secondaryText),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Description Section
                      const Text(
                        'Hakkında',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppPalette.primaryText),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Taze kavrulmuş nitelikli kahve çeşitleri, huzurlu bahçe atmosferi ve leziz artisan tatlılar sunan konsept roastery kafe. Gün boyu huzurla çalışabileceğiniz ve dostlarınızla vakit geçirebileceğiniz bir buluşma noktası.',
                        style: TextStyle(fontSize: 14, color: AppPalette.primaryText, height: 1.5),
                      ),
                      const SizedBox(height: 24),

                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Yol tarifi başlatılıyor...')),
                                );
                              },
                              icon: const Icon(Icons.navigation_rounded, size: 18),
                              label: const Text('Yol Tarifi'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('İşletme kaydedildi.')),
                                );
                              },
                              icon: const Icon(Icons.bookmark_border_rounded, size: 18),
                              label: const Text('Kaydet'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Floating Glass Back Button
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 16,
            child: ClipOval(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppPalette.white.withValues(alpha: 0.8),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: AppPalette.primaryText),
                    onPressed: () => context.pop(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
