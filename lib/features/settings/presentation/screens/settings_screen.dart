import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppPalette.background,
      appBar: AppBar(
        title: const Text('Ayarlar'),
        backgroundColor: AppPalette.background,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          // Group 1: General & Privacy
          Container(
            decoration: BoxDecoration(
              color: AppPalette.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppPalette.borderSubtle),
              boxShadow: const [
                BoxShadow(
                  color: AppPalette.shadowColor,
                  blurRadius: 12,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              children: [
                ListTile(
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppPalette.primary.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.privacy_tip_outlined, color: AppPalette.primary, size: 20),
                  ),
                  title: const Text(
                    'Gizlilik ve KVKK',
                    style: TextStyle(fontWeight: FontWeight.w600, color: AppPalette.primaryText, fontSize: 15),
                  ),
                  subtitle: const Text(
                    'Analitik ve çökme tercihlerini yönetin',
                    style: TextStyle(color: AppPalette.secondaryText, fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded, color: AppPalette.secondaryText),
                  onTap: () => context.push('/settings/privacy'),
                ),
                const Divider(height: 1, indent: 60, endIndent: 16),
                ListTile(
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
                  ),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppPalette.darkAccent.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.info_outline_rounded, color: AppPalette.darkAccent, size: 20),
                  ),
                  title: const Text(
                    'Uygulama Sürümü',
                    style: TextStyle(fontWeight: FontWeight.w600, color: AppPalette.primaryText, fontSize: 15),
                  ),
                  trailing: const Text(
                    'v1.0.0 (RC)',
                    style: TextStyle(color: AppPalette.secondaryText, fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Group 2: Account Logout
          Container(
            decoration: BoxDecoration(
              color: AppPalette.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppPalette.borderSubtle),
              boxShadow: const [
                BoxShadow(
                  color: AppPalette.shadowColor,
                  blurRadius: 12,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.logout_rounded, color: Colors.red, size: 20),
              ),
              title: const Text(
                'Çıkış Yap',
                style: TextStyle(fontWeight: FontWeight.w600, color: Colors.red, fontSize: 15),
              ),
              subtitle: const Text(
                'Hesabınızdan güvenli bir şekilde çıkış yapın',
                style: TextStyle(color: AppPalette.secondaryText, fontSize: 12),
              ),
              onTap: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    backgroundColor: AppPalette.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    title: const Text(
                      'Çıkış Yap',
                      style: TextStyle(fontWeight: FontWeight.bold, color: AppPalette.primaryText),
                    ),
                    content: const Text(
                      'Hesabınızdan çıkış yapmak istediğinize emin misiniz?',
                      style: TextStyle(color: AppPalette.secondaryText),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Vazgeç', style: TextStyle(color: AppPalette.secondaryText)),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Çıkış Yap', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  await ref.read(authNotifierProvider.notifier).logout();
                  if (context.mounted) {
                    context.go('/app/discover');
                  }
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
