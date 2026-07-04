import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/safe_image.dart';

class BusinessDirectoryScreen extends StatefulWidget {
  const BusinessDirectoryScreen({super.key});

  @override
  State<BusinessDirectoryScreen> createState() => _BusinessDirectoryScreenState();
}

class _BusinessDirectoryScreenState extends State<BusinessDirectoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'Tümü';
  String _searchQuery = '';

  static const List<String> _categories = [
    'Tümü',
    'Kafe',
    'Restoran',
    'Alışveriş',
    'Hizmet',
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.background,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            // Top Header: İşletmeler title
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  children: [
                    const Text(
                      'İşletmeler',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppPalette.primaryText,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppPalette.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.verified_rounded, size: 16, color: AppPalette.primary),
                          SizedBox(width: 4),
                          Text(
                            'Onaylı',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppPalette.primary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Search input box
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 4.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppPalette.inputFill,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Onaylı işletme ara...',
                      hintStyle: TextStyle(color: AppPalette.secondaryText, fontSize: 13.5),
                      border: InputBorder.none,
                      prefixIcon: Icon(Icons.search_rounded, color: AppPalette.secondaryText, size: 20),
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
              ),
            ),

            // Category Chips Row
            SliverToBoxAdapter(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                child: Row(
                  children: _categories.map((cat) {
                    final isSelected = _selectedCategory == cat;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCategory = cat),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8.0),
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        decoration: BoxDecoration(
                          color: isSelected ? AppPalette.primary : AppPalette.chipBackground,
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                        child: Text(
                          cat,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected ? AppPalette.white : AppPalette.primaryText,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            // Real Firestore Stream Builder for Businesses
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('businesses').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(40.0),
                      child: Center(child: CircularProgressIndicator(color: AppPalette.primary)),
                    ),
                  );
                }

                final docs = snapshot.data?.docs ?? [];
                var filtered = docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final name = (data['title'] ?? data['name'] ?? '').toString().toLowerCase();
                  final category = (data['category'] ?? '').toString();

                  if (_searchQuery.isNotEmpty && !name.contains(_searchQuery)) {
                    return false;
                  }
                  if (_selectedCategory != 'Tümü' && !category.contains(_selectedCategory)) {
                    return false;
                  }
                  return true;
                }).toList();

                if (filtered.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 32.0),
                      child: Container(
                        padding: const EdgeInsets.all(24.0),
                        decoration: BoxDecoration(
                          color: AppPalette.white,
                          borderRadius: BorderRadius.circular(20.0),
                          border: Border.all(color: AppPalette.chipBorder),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppPalette.primary.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.storefront_rounded, size: 40, color: AppPalette.primary),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Henüz İşletme Bulunmuyor',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppPalette.primaryText),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Sahte ve demo işletmeler kaldırılmıştır. Yalnızca yönetici tarafından onaylanan gerçek işletmeler burada listelenir.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12.5, color: AppPalette.secondaryText, height: 1.4),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final doc = filtered[index];
                        final data = doc.data() as Map<String, dynamic>;
                        final title = (data['title'] ?? data['name'] ?? 'İşletme').toString();
                        final category = (data['category'] ?? 'Genel Hizmet').toString();
                        final rating = (data['rating'] as num?)?.toDouble() ?? 5.0;
                        final reviews = (data['reviewCount'] as num?)?.toInt() ?? 0;
                        final rawImages = data['imageUrls'];
                        final String? imageUrl = data['imageUrl'] is String
                            ? data['imageUrl'] as String
                            : (rawImages is List && rawImages.isNotEmpty ? rawImages.first.toString() : null);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: InkWell(
                            onTap: () {
                              context.push('/business-detail/${doc.id}');
                            },
                            borderRadius: BorderRadius.circular(18.0),
                            child: Container(
                              padding: const EdgeInsets.all(12.0),
                              decoration: BoxDecoration(
                                color: AppPalette.white,
                                borderRadius: BorderRadius.circular(18.0),
                                border: Border.all(color: AppPalette.chipBorder),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12.0),
                                    child: SizedBox(
                                      width: 64,
                                      height: 64,
                                      child: imageUrl != null && imageUrl.isNotEmpty
                                          ? SafeImage(imageUrl: imageUrl, fit: BoxFit.cover)
                                          : Container(
                                              color: AppPalette.primary.withValues(alpha: 0.12),
                                              child: const Icon(Icons.storefront_rounded, color: AppPalette.primary, size: 28),
                                            ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                title,
                                                style: const TextStyle(
                                                  fontSize: 14.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppPalette.primaryText,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            const Icon(Icons.verified_rounded, color: AppPalette.primary, size: 16),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          category,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppPalette.secondaryText,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                                            const SizedBox(width: 3),
                                            Text(
                                              '$rating ($reviews değerlendirme)',
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w600,
                                                color: AppPalette.primaryText,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                      childCount: filtered.length,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
