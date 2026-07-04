import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/social_feed_providers.dart';
import '../widgets/stories_bar.dart';
import '../widgets/feed_card.dart';
import '../../../../core/services/feature_flag_service.dart';
import '../../../../core/widgets/shimmer_widgets.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/guest_placeholder_widget.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

class HomeFeedScreen extends ConsumerStatefulWidget {
  const HomeFeedScreen({super.key});

  @override
  ConsumerState<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends ConsumerState<HomeFeedScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (maxScroll - currentScroll <= 300.0) {
      ref.read(feedNotifierProvider.notifier).fetchNextPage();
    }
  }

  Future<void> _onRefresh() async {
    await ref.read(feedNotifierProvider.notifier).refresh();
    await ref.read(storiesNotifierProvider.notifier).refreshStories();
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = ref.watch(authNotifierProvider).value != null;
    if (!isLoggedIn) {
      return const Scaffold(
        backgroundColor: AppPalette.background,
        body: SafeArea(
          child: GuestPlaceholderWidget(
            message: 'Sosyal akışı görüntülemek, hikayeleri izlemek ve diğer kullanıcıların paylaşımlarını beğenip yorum yapmak için giriş yapmalısınız.',
          ),
        ),
      );
    }

    final feedAsync = ref.watch(feedNotifierProvider);
    final showStories = ref.watch(featureFlagNotifierProvider.select((flags) => flags.enableStories));

    return Scaffold(
      backgroundColor: AppPalette.background,
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        color: AppPalette.primary,
        backgroundColor: AppPalette.white,
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverToBoxAdapter(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Row(
                    children: [
                      const Text(
                        'Akış',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppPalette.primaryText,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.notifications_none_rounded, color: AppPalette.primaryText, size: 24),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Bildirimleriniz yakında burada gösterilecek.'),
                              backgroundColor: AppPalette.primary,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // 1. Stories Bar header
            if (showStories)
              const SliverToBoxAdapter(
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 4.0, bottom: 8.0),
                      child: StoriesBar(),
                    ),
                  ],
                ),
              ),

            // 2. Feed Posts list
            feedAsync.when(
              data: (posts) {
                if (posts.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyStateWidget(
                      icon: Icons.dynamic_feed_outlined,
                      title: 'Gönderi Bulunmuyor',
                      description: 'Henüz paylaşılan akış gönderisi yok. İlk gönderiyi sen paylaş!',
                      actionLabel: 'Yenile',
                      onActionPressed: _onRefresh,
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.only(bottom: 100.0), // Padding for floating nav bar
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        if (index < posts.length) {
                          return FeedCard(post: posts[index]);
                        } else {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24.0),
                            child: Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: AppPalette.primary,
                                ),
                              ),
                            ),
                          );
                        }
                      },
                      childCount: posts.length + (feedAsync.isLoading ? 1 : 0),
                    ),
                  ),
                );
              },
              loading: () => SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => const PostCardShimmer(),
                  childCount: 3,
                ),
              ),
              error: (err, stack) => SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyStateWidget(
                  icon: Icons.error_outline_rounded,
                  title: 'Hata Oluştu',
                  description: 'Akış yüklenirken bir sorunla karşılaştık: $err',
                  actionLabel: 'Yenile',
                  onActionPressed: _onRefresh,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
