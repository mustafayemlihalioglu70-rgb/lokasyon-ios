import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../services/consent_service.dart';

class ConsentDialog extends ConsumerStatefulWidget {
  const ConsentDialog({super.key});

  static bool _isDialogShowing = false;

  static Future<void> showIfNeeded(BuildContext context, WidgetRef ref) async {
    final consentState = ref.read(consentNotifierProvider);
    if (consentState.isLoading || 
        consentState.value == null || 
        consentState.value!.hasDecided || 
        _isDialogShowing) {
      return;
    }

    _isDialogShowing = true;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const ConsentDialog(),
    );
    _isDialogShowing = false;
  }

  @override
  ConsumerState<ConsentDialog> createState() => _ConsentDialogState();
}

class _ConsentDialogState extends ConsumerState<ConsentDialog> {
  bool _analytics = false;
  bool _crashlytics = false;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AlertDialog(
        backgroundColor: AppPalette.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.0)),
        title: const Row(
          children: [
            Icon(Icons.privacy_tip_outlined, color: AppPalette.primary, size: 28.0),
            SizedBox(width: 10.0),
            Text(
              'Gizlilik ve KVKK',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18.0, color: AppPalette.primaryText),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Lokasyon uygulamasını daha stabil hale getirmek ve kullanıcı deneyimini iyileştirmek için isteğe bağlı analitik ve çökme raporları topluyoruz. Verileriniz tamamen anonim olarak saklanır.',
                style: TextStyle(fontSize: 13.5, color: AppPalette.primaryText, height: 1.45),
              ),
              const SizedBox(height: 16.0),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: AppPalette.white,
                activeTrackColor: AppPalette.primary,
                title: const Text(
                  'Kullanım Analitiği (Analytics)',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppPalette.primaryText),
                ),
                subtitle: const Text(
                  'Uygulama içi adımları ve ekranları anonim olarak analiz eder.',
                  style: TextStyle(fontSize: 11.5, color: AppPalette.secondaryText),
                ),
                value: _analytics,
                onChanged: (val) {
                  setState(() {
                    _analytics = val;
                  });
                },
              ),
              const Divider(),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: AppPalette.white,
                activeTrackColor: AppPalette.primary,
                title: const Text(
                  'Çökme Raporlama (Crashlytics)',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppPalette.primaryText),
                ),
                subtitle: const Text(
                  'Oluşan hataları ve çökme günlüklerini toplayarak hızla düzeltmemizi sağlar.',
                  style: TextStyle(fontSize: 11.5, color: AppPalette.secondaryText),
                ),
                value: _crashlytics,
                onChanged: (val) {
                  setState(() {
                    _crashlytics = val;
                  });
                },
              ),
              const SizedBox(height: 10.0),
              const Text(
                'Gizlilik tercihlerinizi dilediğiniz zaman Ayarlar > Gizlilik sayfasından güncelleyebilirsiniz.',
                style: TextStyle(fontSize: 11.0, color: AppPalette.secondaryText, fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    await ref.read(consentNotifierProvider.notifier).saveConsent(
                          analytics: _analytics,
                          crashlytics: _crashlytics,
                        );
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  child: const Text('Seçilenleri Kaydet', style: TextStyle(fontSize: 13.5)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    await ref.read(consentNotifierProvider.notifier).saveConsent(
                          analytics: true,
                          crashlytics: true,
                        );
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  child: const Text('Tümünü Kabul Et', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
