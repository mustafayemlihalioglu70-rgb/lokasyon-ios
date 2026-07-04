import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/business_providers.dart';

class BusinessDashboardScreen extends ConsumerStatefulWidget {
  const BusinessDashboardScreen({super.key});

  @override
  ConsumerState<BusinessDashboardScreen> createState() => _BusinessDashboardScreenState();
}

class _BusinessDashboardScreenState extends ConsumerState<BusinessDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedReviewFilter = 'Tümü';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(authNotifierProvider);
    final user = userState.value;
    final isSubscribed = ref.watch(businessSubscriptionNotifierProvider);
    final isBusinessRole = user?.role == 'verified_business';
    final hasAccess = isSubscribed || isBusinessRole;

    return Scaffold(
      backgroundColor: AppPalette.background,
      appBar: AppBar(
        backgroundColor: AppPalette.background,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppPalette.primaryText, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Row(
          children: [
            const Icon(Icons.storefront_rounded, color: AppPalette.primary, size: 24),
            const SizedBox(width: 8),
            const Text(
              'İşletme Dashboard',
              style: TextStyle(
                color: AppPalette.primaryText,
                fontWeight: FontWeight.bold,
                fontSize: 19,
                letterSpacing: -0.3,
              ),
            ),
            if (hasAccess) ...[
              const SizedBox(width: 6),
              const Icon(Icons.verified_rounded, color: Color(0xFF1DA1F2), size: 18),
            ],
          ],
        ),
        actions: [
          IconButton(
            tooltip: hasAccess ? 'Üyeliği Değiştir (Demo)' : 'Demo Modu',
            icon: Icon(
              hasAccess ? Icons.swap_horiz_rounded : Icons.star_rounded,
              color: AppPalette.warmAccent,
            ),
            onPressed: () {
              ref.read(businessSubscriptionNotifierProvider.notifier).toggleSubscription();
              final nowSubbed = ref.read(businessSubscriptionNotifierProvider);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(nowSubbed ? 'İşletme Üyeliği Aktifleştirildi (Demo)' : 'Normal Kullanıcı Moduna Geçildi (Demo)'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
      body: hasAccess ? _buildDashboardContent(context) : _buildPaywallView(context),
    );
  }

  // ---------------------------------------------------------------------------
  // 1. PAYWALL & SUBSCRIPTION PURCHASE VIEW (If account lacks Business Membership)
  // ---------------------------------------------------------------------------
  Widget _buildPaywallView(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Banner Card
          Container(
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24.0),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD700),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.workspace_premium_rounded, color: Colors.black87, size: 16),
                      SizedBox(width: 6),
                      Text(
                        'İŞLETME ÜYELİĞİ',
                        style: TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'İşletmenizi Şehrin Merkezine Taşıyın',
                  style: TextStyle(
                    color: AppPalette.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Müşterilerinize doğrudan ulaşın, gelen yorumları yanıtlayın ve haritada en belirgin pin ile dikkat çekin.',
                  style: TextStyle(
                    color: AppPalette.white.withValues(alpha: 0.85),
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const Text(
            'İşletme Üyeliği Avantajları',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppPalette.primaryText,
            ),
          ),
          const SizedBox(height: 14),

          // Feature List Cards
          _buildFeatureTile(
            icon: Icons.verified_rounded,
            iconColor: const Color(0xFF1DA1F2),
            title: 'Mavi Tik & Kalın Font Nick',
            description: 'Tüm gönderilerinizde ve yorumlarınızda işletme unvanınız özel kalın font ve mavi onay rozeti ile görünür.',
          ),
          const SizedBox(height: 12),
          _buildFeatureTile(
            icon: Icons.push_pin_rounded,
            iconColor: const Color(0xFFFFD700),
            title: 'Haritada Belirgin Özel Pin',
            description: 'Kaydedilen işletme konumunuz harita üzerinde ışıltılı altın halkalı ve mağaza sembollü özel pinle gösterilir.',
          ),
          const SizedBox(height: 12),
          _buildFeatureTile(
            icon: Icons.rate_review_rounded,
            iconColor: const Color(0xFF4CAF50),
            title: 'Yorum Okuma & Yanıtlama Dashboard\'ı',
            description: 'Müşterilerinizin işletmenize bıraktığı tüm değerlendirmeleri anında inceleyin ve resmi olarak yanıtlayın.',
          ),
          const SizedBox(height: 12),
          _buildFeatureTile(
            icon: Icons.insights_rounded,
            iconColor: const Color(0xFFAB47BC),
            title: 'Detaylı İstatistikler & Etkileşim Analytics',
            description: 'Profilinizin haritada kaç kez görüntülendiğini ve kaç kişi tarafından kaydedildiğini takip edin.',
          ),
          const SizedBox(height: 28),

          // Pricing Box
          Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              color: AppPalette.white,
              borderRadius: BorderRadius.circular(20.0),
              border: Border.all(color: AppPalette.primary, width: 2.0),
              boxShadow: const [
                BoxShadow(
                  color: AppPalette.shadowColor,
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            '299 ₺',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppPalette.primary,
                            ),
                          ),
                          const Text(
                            ' / Ay',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppPalette.secondaryText,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Taahhütsüz, dilediğiniz zaman iptal edebilirsiniz.',
                        style: TextStyle(fontSize: 12, color: AppPalette.secondaryText),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppPalette.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    '%20 Yıllık İndirim',
                    style: TextStyle(color: AppPalette.primary, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Purchase Action Button
          ElevatedButton(
            onPressed: () {
              ref.read(businessSubscriptionNotifierProvider.notifier).subscribe();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Tebrikler! İşletme Üyeliğiniz Başarıyla Aktifleştirildi 🎉'),
                  backgroundColor: AppPalette.primary,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppPalette.primary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shopping_bag_rounded, color: AppPalette.white, size: 20),
                SizedBox(width: 8),
                Text(
                  'Satın Al (İşletme Üyeliğini Başlat)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppPalette.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildFeatureTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppPalette.white,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppPalette.borderSubtle),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppPalette.primaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppPalette.secondaryText,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. DASHBOARD CONTENT (Active Business Members)
  // ---------------------------------------------------------------------------
  Widget _buildDashboardContent(BuildContext context) {
    return Column(
      children: [
        // Business Header & Stats Overview
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            children: [
              // Stats Cards Grid
              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard(
                      title: 'Ortalama Puan',
                      value: '4.9 ⭐',
                      subtitle: '128 Yorum',
                      badgeColor: AppPalette.warmAccent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMetricCard(
                      title: 'Görüntülenme',
                      value: '14.2B',
                      subtitle: '+18% bu hafta',
                      badgeColor: const Color(0xFF0288D1),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMetricCard(
                      title: 'Kaydedilme',
                      value: '1.2K',
                      subtitle: 'Favorilerde',
                      badgeColor: const Color(0xFFAB47BC),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Tabs Bar
        Container(
          color: AppPalette.white,
          child: TabBar(
            controller: _tabController,
            labelColor: AppPalette.primary,
            unselectedLabelColor: AppPalette.secondaryText,
            indicatorColor: AppPalette.primary,
            indicatorWeight: 3,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
            unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, fontSize: 13.5),
            tabs: const [
              Tab(text: 'Yorumlar'),
              Tab(text: 'Gönderilerim'),
              Tab(text: 'Harita Pini'),
            ],
          ),
        ),

        // Tab Views
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildReviewsTab(context),
              _buildPostsTab(context),
              _buildMapPinPreviewTab(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required Color badgeColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppPalette.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppPalette.borderSubtle),
        boxShadow: const [
          BoxShadow(
            color: AppPalette.shadowColor,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 11, color: AppPalette.secondaryText, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: badgeColor),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 10, color: AppPalette.secondaryText),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 1: GELEN YORUMLARI OKUMA & YANITLAMA
  // ---------------------------------------------------------------------------
  Widget _buildReviewsTab(BuildContext context) {
    final reviews = ref.watch(businessReviewsNotifierProvider);

    final filteredReviews = reviews.where((r) {
      if (_selectedReviewFilter == '5 Yıldız') return r.rating >= 4.8;
      if (_selectedReviewFilter == 'Yanıt Bekleyenler') return r.businessReply == null;
      return true;
    }).toList();

    return Column(
      children: [
        // Filter Chips
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: AppPalette.background,
          child: Row(
            children: ['Tümü', 'Yanıt Bekleyenler', '5 Yıldız'].map((filter) {
              final isSelected = _selectedReviewFilter == filter;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: FilterChip(
                  label: Text(filter),
                  selected: isSelected,
                  selectedColor: AppPalette.primary.withValues(alpha: 0.15),
                  checkmarkColor: AppPalette.primary,
                  labelStyle: TextStyle(
                    color: isSelected ? AppPalette.primary : AppPalette.primaryText,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 12.5,
                  ),
                  backgroundColor: AppPalette.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isSelected ? AppPalette.primary : AppPalette.borderSubtle,
                    ),
                  ),
                  onSelected: (_) {
                    setState(() {
                      _selectedReviewFilter = filter;
                    });
                  },
                ),
              );
            }).toList(),
          ),
        ),

        // Reviews List
        Expanded(
          child: filteredReviews.isEmpty
              ? const Center(
                  child: Text(
                    'Seçilen filtrede yorum bulunmuyor.',
                    style: TextStyle(color: AppPalette.secondaryText),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: filteredReviews.length,
                  itemBuilder: (context, index) {
                    final review = filteredReviews[index];
                    return _buildReviewCard(context, review);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildReviewCard(BuildContext context, BusinessReview review) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppPalette.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppPalette.borderSubtle),
        boxShadow: const [
          BoxShadow(
            color: AppPalette.shadowColor,
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author & Rating Row
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundImage: review.authorAvatarUrl != null ? NetworkImage(review.authorAvatarUrl!) : null,
                child: review.authorAvatarUrl == null ? const Icon(Icons.person, size: 18) : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.authorName,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppPalette.primaryText),
                    ),
                    Text(
                      review.dateText,
                      style: const TextStyle(fontSize: 11, color: AppPalette.secondaryText),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppPalette.warmAccent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star_rounded, color: AppPalette.warmAccent, size: 15),
                    const SizedBox(width: 4),
                    Text(
                      review.rating.toStringAsFixed(1),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppPalette.primaryText),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Comment Body
          Text(
            review.comment,
            style: const TextStyle(fontSize: 13.5, color: AppPalette.primaryText, height: 1.4),
          ),

          // Attached Photos (if available)
          if (review.photos.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 70,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: review.photos.length,
                itemBuilder: (context, i) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        review.photos[i],
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],

          const SizedBox(height: 12),

          // Business Reply Section
          if (review.businessReply != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F7FF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFBBDEFB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Text(
                        'İşletme Yanıtınız',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0288D1)),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.verified_rounded, color: Color(0xFF1DA1F2), size: 14),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    review.businessReply!,
                    style: const TextStyle(fontSize: 12.5, color: AppPalette.primaryText),
                  ),
                ],
              ),
            )
          else
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: () => _showReplyDialog(context, review.id, review.authorName),
                icon: const Icon(Icons.reply_rounded, size: 16),
                label: const Text('Yanıtla'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppPalette.primary,
                  side: const BorderSide(color: AppPalette.primary),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showReplyDialog(BuildContext context, String reviewId, String authorName) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('$authorName Kullanıcısına Yanıt Yaz', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: controller,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Müşterinize vereceğiniz nazik yanıtı yazın...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),
              const SizedBox(height: 10),
              const Text('Hızlı Yanıtlar:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppPalette.secondaryText)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  'Güzel yorumunuz için teşekkür ederiz! ☕',
                  'Sizi tekrar ağırlamaktan mutluluk duyarız! ⭐',
                  'Geri bildiriminiz için teşekkürler! 🙏',
                ].map((quick) {
                  return ActionChip(
                    label: Text(quick, style: const TextStyle(fontSize: 11)),
                    onPressed: () {
                      controller.text = quick;
                    },
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('İptal', style: TextStyle(color: AppPalette.secondaryText)),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  ref.read(businessReviewsNotifierProvider.notifier).addReply(reviewId, controller.text.trim());
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Yanıtınız yayınlandı.')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppPalette.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Yanıtı Gönder', style: TextStyle(color: AppPalette.white)),
            ),
          ],
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 2: İŞLETME GÖNDERİLERİ (BOLD NICK & MAVİ TİK PREVIEW)
  // ---------------------------------------------------------------------------
  Widget _buildPostsTab(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE3F2FD),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF90CAF9)),
            ),
            child: const Row(
              children: [
                Icon(Icons.verified_rounded, color: Color(0xFF1DA1F2), size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'İşletme Rozeti Aktif',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppPalette.primaryText),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Paylaştığınız tüm gönderilerde isminiz kalın font ve mavi onay rozeti ile akışta sergilenir.',
                        style: TextStyle(fontSize: 12, color: AppPalette.secondaryText),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Yeni işletme postu oluşturma modülü açılıyor...')),
              );
            },
            icon: const Icon(Icons.add_photo_alternate_rounded, color: AppPalette.white),
            label: const Text('Yeni İşletme Postu Paylaş', style: TextStyle(color: AppPalette.white, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppPalette.primary,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Yayındaki Gönderileriniz', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppPalette.primaryText)),
          const SizedBox(height: 10),
          Expanded(
            child: ListView(
              children: [
                _buildPostPreviewCard(
                  title: 'Hafta Sonu Özel Artisan Kahve Atölyesi!',
                  date: '3 gün önce',
                  likes: '142 Beğeni',
                  comments: '28 Yorum',
                  imageUrl: 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?auto=format&fit=crop&w=400&q=80',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostPreviewCard({
    required String title,
    required String date,
    required String likes,
    required String comments,
    required String imageUrl,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppPalette.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppPalette.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFF0288D1),
              child: Icon(Icons.storefront_rounded, color: Colors.white, size: 20),
            ),
            title: const Row(
              children: [
                Text(
                  'Velvet Roastery',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                ),
                SizedBox(width: 4),
                Icon(Icons.verified_rounded, color: Color(0xFF1DA1F2), size: 16),
              ],
            ),
            subtitle: Text(date, style: const TextStyle(fontSize: 11)),
          ),
          ClipRRect(
            child: Image.network(
              imageUrl,
              height: 160,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(likes, style: const TextStyle(fontSize: 12, color: AppPalette.secondaryText)),
                    const SizedBox(width: 12),
                    Text(comments, style: const TextStyle(fontSize: 12, color: AppPalette.secondaryText)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 3: HARİTA GÖRÜNÜRLÜĞÜ & ÖZEL PİN PREVIEW
  // ---------------------------------------------------------------------------
  Widget _buildMapPinPreviewTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1A237E), Color(0xFF0288D1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFD700),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.storefront_rounded, color: Color(0xFF1A237E), size: 28),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Belirgin Harita Pini Aktif',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'İşletmeniz harita üzerinde altın ışıltılı halka ve onay rozetli özel pinle sergilenmektedir.',
                        style: TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Haritadaki Görünüm Önizlemesi',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppPalette.primaryText),
          ),
          const SizedBox(height: 12),
          Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppPalette.borderSubtle),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(Icons.map_rounded, size: 100, color: Colors.black12),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD700),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFFD700).withValues(alpha: 0.6),
                            blurRadius: 16,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.storefront_rounded, color: Color(0xFF1A237E), size: 32),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Velvet Roastery', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          SizedBox(width: 4),
                          Icon(Icons.verified_rounded, color: Color(0xFF1DA1F2), size: 14),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
