import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/consent_service.dart';

class PrivacySettingsScreen extends ConsumerWidget {
  const PrivacySettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final consentStateAsync = ref.watch(consentNotifierProvider);

    return Scaffold(
      backgroundColor: AppPalette.background,
      appBar: AppBar(
        title: const Text('Gizlilik ve KVKK Tercihleri'),
        backgroundColor: AppPalette.background,
      ),
      body: consentStateAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppPalette.primary)),
        error: (err, stack) => Center(child: Text('Tercihler yüklenirken hata oluştu: $err')),
        data: (consent) {
          return ListView(
            padding: const EdgeInsets.all(18.0),
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppPalette.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppPalette.primary.withValues(alpha: 0.3)),
                ),
                padding: const EdgeInsets.all(16.0),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline_rounded, color: AppPalette.darkAccent),
                        SizedBox(width: 8.0),
                        Text(
                          'Bilgilendirme',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5, color: AppPalette.darkAccent),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.0),
                    Text(
                      'Seçimleriniz anında cihazınızda işlenir ve Firebase SDK\'larına bildirilir. İzniniz olmadığı sürece herhangi bir telemetri verisi toplanmaz.',
                      style: TextStyle(fontSize: 12.5, color: AppPalette.primaryText, height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20.0),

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
                    SwitchListTile(
                      activeThumbColor: AppPalette.white,
                      activeTrackColor: AppPalette.primary,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      title: const Text(
                        'Kullanım Analitiği (Analytics)',
                        style: TextStyle(fontWeight: FontWeight.w600, color: AppPalette.primaryText, fontSize: 14.5),
                      ),
                      subtitle: const Text(
                        'Uygulamayı nasıl kullandığınızı analiz etmemizi sağlar.',
                        style: TextStyle(color: AppPalette.secondaryText, fontSize: 12),
                      ),
                      value: consent.analyticsConsent,
                      onChanged: (val) async {
                        await ref.read(consentNotifierProvider.notifier).saveConsent(
                              analytics: val,
                              crashlytics: consent.crashlyticsConsent,
                            );
                      },
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    SwitchListTile(
                      activeThumbColor: AppPalette.white,
                      activeTrackColor: AppPalette.primary,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
                      ),
                      title: const Text(
                        'Hata ve Çökme Raporları (Crashlytics)',
                        style: TextStyle(fontWeight: FontWeight.w600, color: AppPalette.primaryText, fontSize: 14.5),
                      ),
                      subtitle: const Text(
                        'Çökmeleri ve hataları otomatik olarak bize iletir.',
                        style: TextStyle(color: AppPalette.secondaryText, fontSize: 12),
                      ),
                      value: consent.crashlyticsConsent,
                      onChanged: (val) async {
                        await ref.read(consentNotifierProvider.notifier).saveConsent(
                              analytics: consent.analyticsConsent,
                              crashlytics: val,
                            );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24.0),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sözleşme Versiyonu: v${consent.consentVersion}',
                      style: const TextStyle(fontSize: 12.0, color: AppPalette.secondaryText),
                    ),
                    const SizedBox(height: 4.0),
                    if (consent.acceptedAt != null)
                      Text(
                        'Kabul Edilme Tarihi: ${DateFormat('dd.MM.yyyy HH:mm').format(consent.acceptedAt!)}',
                        style: const TextStyle(fontSize: 12.0, color: AppPalette.secondaryText),
                      ),
                    const SizedBox(height: 4.0),
                    Text(
                      'Uygulama Sürümü: ${consent.appVersion.isEmpty ? "1.0.0" : consent.appVersion}',
                      style: const TextStyle(fontSize: 12.0, color: AppPalette.secondaryText),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
