import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/safe_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../auth/domain/entities/user_profile.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/user_statistics.dart';
import '../providers/profile_providers.dart';
import '../../../../core/widgets/shimmer_widgets.dart';
import '../../../../core/widgets/guest_placeholder_widget.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  final String? userId;
  const ProfileScreen({super.key, this.userId});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late String profileUid;
  late bool isCurrentUser;
  String? _localAvatarPath;

  @override
  void initState() {
    super.initState();
    profileUid = '';
    isCurrentUser = false;
  }

  Future<void> _pickAvatar() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (image != null) {
        setState(() {
          _localAvatarPath = image.path;
        });

        final res = await ref.read(profileRepositoryProvider).uploadAvatar(uid: profileUid, filePath: image.path);

        setState(() {
          _localAvatarPath = null;
        });

        if (mounted) {
          res.fold(
            onSuccess: (url) {
              ref.invalidate(profileStateProvider(profileUid));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Profil resmi başarıyla güncellendi.'),
                  backgroundColor: AppPalette.primary,
                ),
              );
            },
            onFailure: (fail) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Profil resmi yüklenemedi: ${fail.message}'),
                  backgroundColor: Colors.red,
                ),
              );
            },
          );
        }
      }
    } catch (e) {
      setState(() {
        _localAvatarPath = null;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showEditProfileSheet(UserProfile profile) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditProfileSheet(
        profile: profile,
        profileUid: profileUid,
      ),
    );
  }

  void _showFollowersDialog(String title, bool isFollowers) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return FollowsListSheet(uid: profileUid, isFollowers: isFollowers, title: title);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = ref.watch(authNotifierProvider).value != null;
    if (!isLoggedIn) {
      return const Scaffold(
        backgroundColor: AppPalette.background,
        body: SafeArea(
          child: GuestPlaceholderWidget(
            message: 'Profilinizi ve diğer kullanıcıların profillerini görüntülemek için giriş yapmalısınız.',
          ),
        ),
      );
    }

    final currentUid = ref.watch(authNotifierProvider.select((s) => s.value?.uid)) ?? '';
    profileUid = widget.userId ?? currentUid;
    isCurrentUser = profileUid == currentUid;

    if (profileUid.isEmpty) {
      return const Scaffold(
        backgroundColor: AppPalette.background,
        body: Center(
          child: CircularProgressIndicator(color: AppPalette.primary),
        ),
      );
    }

    final profileAsync = ref.watch(profileStateProvider(profileUid));
    final statsAsync = ref.watch(profileStatisticsStateProvider(profileUid));

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: AppPalette.background,
        body: profileAsync.when(
          data: (profile) => statsAsync.when(
            data: (stats) => NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  SliverToBoxAdapter(
                    child: _buildProfileHeader(profile, stats),
                  ),
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _SliverAppBarDelegate(
                      Container(
                        color: AppPalette.background,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                        child: TabBar(
                          labelColor: AppPalette.primaryText,
                          unselectedLabelColor: AppPalette.secondaryText,
                          indicatorColor: AppPalette.primary,
                          indicatorWeight: 3,
                          indicatorSize: TabBarIndicatorSize.label,
                          labelPadding: const EdgeInsets.symmetric(horizontal: 2.0),
                          dividerColor: Colors.transparent,
                          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5),
                          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 11.5),
                          tabs: const [
                            Tab(icon: Icon(Icons.grid_on_rounded, size: 20), text: 'Gönderiler', iconMargin: EdgeInsets.only(bottom: 3)),
                            Tab(icon: Icon(Icons.push_pin_rounded, size: 20), text: 'Anılar', iconMargin: EdgeInsets.only(bottom: 3)),
                            Tab(icon: Icon(Icons.event_rounded, size: 20), text: 'Etkinlikler', iconMargin: EdgeInsets.only(bottom: 3)),
                            Tab(icon: Icon(Icons.bookmark_rounded, size: 20), text: 'Kaydedilenler', iconMargin: EdgeInsets.only(bottom: 3)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ];
              },
              body: Padding(
                padding: const EdgeInsets.only(bottom: 80.0),
                child: TabBarView(
                  children: [
                    ProfilePostsTab(uid: profileUid),
                    ProfileMemoriesTab(uid: profileUid),
                    ProfileEventsTab(uid: profileUid),
                    ProfileSavedTab(uid: profileUid),
                  ],
                ),
              ),
            ),
            loading: () => const ProfileDetailsShimmer(),
            error: (e, s) => Center(child: Text('İstatistik hatası: $e')),
          ),
          loading: () => const ProfileDetailsShimmer(),
          error: (e, s) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline_rounded, color: Colors.red, size: 48),
                const SizedBox(height: 12),
                Text(
                  'Profil yüklenemedi',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => ref.invalidate(profileStateProvider(profileUid)),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Tekrar Dene'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(UserProfile profile, UserStatistics stats) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Column(
          children: [
            // Top App Bar Icons (Settings left, Share right)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.settings_outlined, color: AppPalette.primaryText, size: 22),
                  onPressed: () => context.push('/settings'),
                ),
                IconButton(
                  icon: const Icon(Icons.ios_share_rounded, color: AppPalette.primaryText, size: 22),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Profil bağlantısı kopyalandı!'),
                        backgroundColor: AppPalette.primary,
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Large Centered Avatar with edit camera badge (Tap to change photo)
            GestureDetector(
              onTap: isCurrentUser ? _pickAvatar : null,
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppPalette.primary, width: 2.5),
                      boxShadow: const [
                        BoxShadow(
                          color: AppPalette.shadowColor,
                          blurRadius: 16,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 46,
                      backgroundColor: AppPalette.white,
                      child: CircleAvatar(
                        key: ValueKey(_localAvatarPath ?? profile.avatarUrlThumbnail ?? 'default'),
                        radius: 44,
                        backgroundImage: _localAvatarPath != null
                            ? FileImage(File(_localAvatarPath!)) as ImageProvider
                            : (profile.avatarUrlThumbnail != null && profile.avatarUrlThumbnail!.isNotEmpty
                                ? CachedNetworkImageProvider(profile.avatarUrlThumbnail!)
                                : const CachedNetworkImageProvider('https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=400&q=80') as ImageProvider),
                      ),
                    ),
                  ),
                  if (isCurrentUser)
                    Positioned(
                      bottom: 4,
                      right: 4,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                          color: AppPalette.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Colors.black12, blurRadius: 4),
                          ],
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          size: 14,
                          color: AppPalette.primaryText,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Name, Username & Location Centered
            Text(
              profile.displayName,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppPalette.primaryText,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '@${profile.username}',
              style: const TextStyle(
                color: AppPalette.secondaryText,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (profile.city.isNotEmpty) ...[
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.location_on_rounded, size: 14, color: AppPalette.secondaryText),
                  const SizedBox(width: 3),
                  Text(
                    '${profile.city}${profile.country != null && profile.country!.isNotEmpty ? ", ${profile.country}" : ""}',
                    style: const TextStyle(
                      color: AppPalette.secondaryText,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],

            if (profile.bio != null && profile.bio!.isNotEmpty) ...[
              const SizedBox(height: 10),
              GestureDetector(
                onTap: isCurrentUser ? () => _showEditProfileSheet(profile) : null,
                child: Text(
                  profile.bio!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppPalette.primaryText,
                    height: 1.35,
                  ),
                ),
              ),
            ],
            if (isCurrentUser) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () => _showEditProfileSheet(profile),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppPalette.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.edit_rounded, size: 14, color: AppPalette.primary),
                          SizedBox(width: 4),
                          Text(
                            'Profili Düzenle',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppPalette.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => context.push('/business-dashboard'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF0F2027), Color(0xFF2C5364)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.storefront_rounded, size: 14, color: Color(0xFFFFD700)),
                          SizedBox(width: 4),
                          Text(
                            'İşletme Dashboard',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 20),

            // Statistics Row matching mockup Screen 6 (3 columns)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
              decoration: BoxDecoration(
                color: AppPalette.inputFill,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  GestureDetector(
                    onTap: () => _showFollowersDialog('Etkinliklerim', false),
                    child: _buildStatItem('Etkinlik', stats.eventCount),
                  ),
                  _buildDivider(),
                  GestureDetector(
                    onTap: () => _showFollowersDialog('Katıldığım', false),
                    child: _buildStatItem('Katıldığım', stats.postCount + stats.memoryCount),
                  ),
                  _buildDivider(),
                  GestureDetector(
                    onTap: () => _showFollowersDialog('Kaydettiğim', true),
                    child: _buildStatItem('Kaydettiğim', stats.followerCount),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 24,
      width: 1,
      color: AppPalette.borderSubtle,
    );
  }

  Widget _buildStatItem(String label, int value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value.toString(),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppPalette.darkAccent,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppPalette.secondaryText,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  _SliverAppBarDelegate(this.child);

  @override
  double get minExtent => 64.0;
  @override
  double get maxExtent => 64.0;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) => false;
}

// Apple Style Edit Profile Sheet
class EditProfileSheet extends ConsumerStatefulWidget {
  final UserProfile profile;
  final String profileUid;
  const EditProfileSheet({super.key, required this.profile, required this.profileUid});

  @override
  ConsumerState<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends ConsumerState<EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _bioController;
  late final TextEditingController _cityController;
  late final TextEditingController _countryController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.displayName);
    _bioController = TextEditingController(text: widget.profile.bio ?? '');
    _cityController = TextEditingController(text: widget.profile.city);
    _countryController = TextEditingController(text: widget.profile.country ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    await ref.read(profileStateProvider(widget.profileUid).notifier).updateProfileBioAndDetails(
          displayName: _nameController.text.trim(),
          bio: _bioController.text.trim(),
          city: _cityController.text.trim(),
          country: _countryController.text.trim(),
        );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: EdgeInsets.only(
            top: 16,
            left: 20,
            right: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          decoration: BoxDecoration(
            color: AppPalette.white.withValues(alpha: 0.94),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: AppPalette.darkAccent.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(2.5),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Profili Düzenle',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppPalette.primaryText,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Görünen İsim'),
                  maxLength: 50,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'İsim boş olamaz';
                    if (val.trim().length < 2) return 'İsim en az 2 karakter olmalıdır';
                    if (val.trim().length > 50) return 'İsim en fazla 50 karakter olmalıdır';
                    if (RegExp(r'<[^>]*>').hasMatch(val)) return 'Geçersiz karakterler içeriyor';
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _bioController,
                  decoration: const InputDecoration(labelText: 'Biyografi'),
                  maxLength: 160,
                  maxLines: 2,
                  validator: (val) {
                    if (val != null && val.trim().length > 160) return 'Biyografi en fazla 160 karakter olmalıdır';
                    if (val != null && RegExp(r'<[^>]*>').hasMatch(val)) return 'Geçersiz karakterler içeriyor';
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _cityController,
                        decoration: const InputDecoration(labelText: 'Şehir'),
                        maxLength: 50,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Şehir boş olamaz';
                          if (val.trim().length < 2) return 'Şehir adı en az 2 karakter olmalıdır';
                          if (val.trim().length > 50) return 'Şehir adı en fazla 50 karakter olmalıdır';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _countryController,
                        decoration: const InputDecoration(labelText: 'Ülke'),
                        maxLength: 50,
                        validator: (val) {
                          if (val != null && val.trim().isNotEmpty) {
                            if (val.trim().length < 2) return 'Ülke adı en az 2 karakter olmalıdır';
                            if (val.trim().length > 50) return 'Ülke adı en fazla 50 karakter olmalıdır';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _save,
                    child: const Text('Kaydet'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FollowsListSheet extends ConsumerWidget {
  final String uid;
  final bool isFollowers;
  final String title;
  const FollowsListSheet({
    super.key,
    required this.uid,
    required this.isFollowers,
    required this.title,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listAsync = isFollowers
        ? ref.watch(profileFollowersProvider(uid))
        : ref.watch(profileFollowingProvider(uid));

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.all(20),
          color: AppPalette.white.withValues(alpha: 0.94),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: AppPalette.darkAccent.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(2.5),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppPalette.primaryText),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: listAsync.when(
                  data: (users) => users.isEmpty
                      ? const Center(child: Text('Liste boş.', style: TextStyle(color: AppPalette.secondaryText)))
                      : ListView.builder(
                          itemCount: users.length,
                          itemBuilder: (context, index) {
                            final u = users[index];
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: AppPalette.background,
                                backgroundImage: u.avatarUrl != null && u.avatarUrl!.isNotEmpty
                                    ? CachedNetworkImageProvider(u.avatarUrl!)
                                    : const CachedNetworkImageProvider('https://picsum.photos/100') as ImageProvider,
                              ),
                              title: Text(u.displayName, style: const TextStyle(fontWeight: FontWeight.w600, color: AppPalette.primaryText)),
                              subtitle: Text('@${u.username}', style: const TextStyle(color: AppPalette.secondaryText)),
                            );
                          },
                        ),
                  loading: () => const Center(child: CircularProgressIndicator(color: AppPalette.primary)),
                  error: (e, s) => Center(child: Text('Hata: $e')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfilePostsTab extends ConsumerWidget {
  final String uid;
  const ProfilePostsTab({super.key, required this.uid});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsAsync = ref.watch(profilePostsProvider(uid));

    return postsAsync.when(
      data: (posts) => posts.isEmpty
          ? const Center(child: Text('Henüz paylaşım yapılmadı.', style: TextStyle(color: AppPalette.secondaryText)))
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: posts.length,
              itemBuilder: (context, index) {
                final p = posts[index];
                return ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SafeImage(
                    imageUrl: p.attachments.isNotEmpty ? p.attachments[0].url : '',
                    fit: BoxFit.cover,
                  ),
                );
              },
            ),
      loading: () => const Center(child: CircularProgressIndicator(color: AppPalette.primary)),
      error: (e, s) => Center(child: Text('Gönderiler yüklenemedi: $e')),
    );
  }
}

class ProfileMemoriesTab extends ConsumerWidget {
  final String uid;
  const ProfileMemoriesTab({super.key, required this.uid});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memoriesAsync = ref.watch(profileMemoriesProvider(uid));

    return memoriesAsync.when(
      data: (memories) => memories.isEmpty
          ? const Center(child: Text('Henüz anı eklenmedi.', style: TextStyle(color: AppPalette.secondaryText)))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: memories.length,
              itemBuilder: (context, index) {
                final m = memories[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: AppPalette.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppPalette.borderSubtle),
                    boxShadow: const [
                      BoxShadow(
                        color: AppPalette.shadowColor,
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    leading: m.imageUrl != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: SafeImage(
                              imageUrl: m.imageUrl!,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppPalette.primary.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.push_pin_rounded, color: AppPalette.primary, size: 20),
                          ),
                    title: Text(m.title, style: const TextStyle(fontWeight: FontWeight.w700, color: AppPalette.primaryText)),
                    subtitle: Text(m.description, style: const TextStyle(color: AppPalette.secondaryText)),
                  ),
                ).animate().fade().slideY(begin: 0.1);
              },
            ),
      loading: () => const Center(child: CircularProgressIndicator(color: AppPalette.primary)),
      error: (e, s) => Center(child: Text('Anılar yüklenemedi: $e')),
    );
  }
}

class ProfileEventsTab extends ConsumerWidget {
  final String uid;
  const ProfileEventsTab({super.key, required this.uid});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(profileEventsProvider(uid));

    return eventsAsync.when(
      data: (events) => events.isEmpty
          ? const Center(child: Text('Katılınan etkinlik yok.', style: TextStyle(color: AppPalette.secondaryText)))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: events.length,
              itemBuilder: (context, index) {
                final e = events[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: AppPalette.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppPalette.borderSubtle),
                    boxShadow: const [
                      BoxShadow(
                        color: AppPalette.shadowColor,
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppPalette.darkAccent.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.event_rounded, color: AppPalette.darkAccent, size: 20),
                    ),
                    title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.w700, color: AppPalette.primaryText)),
                    subtitle: Text(e.description, style: const TextStyle(color: AppPalette.secondaryText)),
                  ),
                ).animate().fade().slideY(begin: 0.1);
              },
            ),
      loading: () => const Center(child: CircularProgressIndicator(color: AppPalette.primary)),
      error: (e, s) => Center(child: Text('Etkinlikler yüklenemedi: $e')),
    );
  }
}

class ProfileSavedTab extends ConsumerWidget {
  final String uid;
  const ProfileSavedTab({super.key, required this.uid});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedAsync = ref.watch(profileSavedProvider(uid));

    return savedAsync.when(
      data: (saved) => saved.isEmpty
          ? const Center(child: Text('Kaydedilen içerik yok.', style: TextStyle(color: AppPalette.secondaryText)))
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: saved.length,
              itemBuilder: (context, index) {
                final p = saved[index];
                return ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SafeImage(
                    imageUrl: p.attachments.isNotEmpty ? p.attachments[0].url : '',
                    fit: BoxFit.cover,
                  ),
                );
              },
            ),
      loading: () => const Center(child: CircularProgressIndicator(color: AppPalette.primary)),
      error: (e, s) => Center(child: Text('Kaydedilenler yüklenemedi: $e')),
    );
  }
}
