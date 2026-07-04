import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/location_service.dart';
import '../../../discover/presentation/providers/discover_providers.dart';
import '../providers/event_providers.dart';

class CreateEventScreen extends ConsumerStatefulWidget {
  final double? preSelectedLat;
  final double? preSelectedLng;

  const CreateEventScreen({
    super.key,
    this.preSelectedLat,
    this.preSelectedLng,
  });

  @override
  ConsumerState<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends ConsumerState<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _capacityController = TextEditingController();
  
  DateTime? _startAt;
  DateTime? _endAt;
  String _visibility = 'public';

  Position? _verifiedPosition;
  bool _isVerifyingGps = false;
  String? _gpsError;
  bool _isMockLocation = false;

  @override
  void initState() {
    super.initState();
    if (widget.preSelectedLat != null && widget.preSelectedLng != null) {
      _verifiedPosition = Position(
        latitude: widget.preSelectedLat!,
        longitude: widget.preSelectedLng!,
        timestamp: DateTime.now(),
        accuracy: 5.0,
        altitude: 0.0,
        altitudeAccuracy: 0.0,
        heading: 0.0,
        headingAccuracy: 0.0,
        speed: 0.0,
        speedAccuracy: 0.0,
      );
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _verifyGps();
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(minutes: 5)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null) return;

    if (!mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null) return;

    final selectedDateTime = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    setState(() {
      if (isStart) {
        _startAt = selectedDateTime;
      } else {
        _endAt = selectedDateTime;
      }
    });
  }

  Future<void> _verifyGps() async {
    setState(() {
      _isVerifyingGps = true;
      _gpsError = null;
      _verifiedPosition = null;
      _isMockLocation = false;
    });

    try {
      final position = await LocationService.getBestAccuracyPosition(
        attempts: 3,
        interval: const Duration(milliseconds: 1500),
      );

      if (!mounted) return;

      if (position == null) {
        setState(() {
          _isVerifyingGps = false;
          _gpsError = 'GPS konum bilgisi alınamadı. Lütfen cihaz konum servislerini açın.';
        });
        return;
      }

      final accurate = LocationService.verifyGPSAccuracy(position, maxAccuracyMeters: 30.0);
      if (!accurate) {
        setState(() {
          _isVerifyingGps = false;
          _gpsError = 'GPS doğruluğu yetersiz (${position.accuracy.toStringAsFixed(1)}m). Açık alanda tekrar deneyin.';
        });
        return;
      }

      setState(() {
        _verifiedPosition = position;
        _isMockLocation = position.isMocked;
        _isVerifyingGps = false;
      });

      if (_isMockLocation) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Uyarı: Sahte konum kullanımı tespit edildi! Gönderiniz işaretlenecektir.'),
            backgroundColor: AppPalette.warmAccent,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Konum başarıyla doğrulandı.'),
            backgroundColor: AppPalette.primary,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isVerifyingGps = false;
        _gpsError = 'GPS doğrulaması başarısız: $e';
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_verifiedPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen etkinlik oluşturmadan önce konumunuzu doğrulayın.'),
          backgroundColor: AppPalette.warmAccent,
        ),
      );
      return;
    }

    if (_startAt == null || _endAt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen başlangıç ve bitiş tarihlerini seçin.'),
          backgroundColor: AppPalette.warmAccent,
        ),
      );
      return;
    }

    if (_endAt!.isBefore(_startAt!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bitiş tarihi başlangıç tarihinden önce olamaz.'),
          backgroundColor: AppPalette.warmAccent,
        ),
      );
      return;
    }

    final capacity = int.tryParse(_capacityController.text.trim()) ?? 0;

    final result = await ref.read(eventCreationNotifierProvider.notifier).create(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          latitude: _verifiedPosition!.latitude,
          longitude: _verifiedPosition!.longitude,
          startAt: _startAt!,
          endAt: _endAt!,
          capacity: capacity,
          visibility: _visibility,
          city: 'İstanbul',
          country: 'Türkiye',
        );

    if (mounted && result.isSuccess) {
      ref.invalidate(markerNotifierProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Etkinliğiniz başarıyla oluşturuldu!'),
          backgroundColor: AppPalette.primary,
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(eventCreationNotifierProvider);

    return Scaffold(
      backgroundColor: AppPalette.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: AppPalette.primaryText, size: 22),
          onPressed: () => context.pop(),
        ),
        title: const Text('Etkinlik Oluştur'),
        backgroundColor: AppPalette.background,
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppPalette.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Image Picker Container matching mockup Screen 3
                    Container(
                      height: 140,
                      decoration: BoxDecoration(
                        color: AppPalette.inputFill,
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: AppPalette.chipBorder, style: BorderStyle.solid),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.camera_alt_outlined, size: 36, color: AppPalette.secondaryText),
                          SizedBox(height: 8),
                          Text(
                            'Etkinlik görseli ekle',
                            style: TextStyle(fontSize: 13, color: AppPalette.secondaryText, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // GPS Card
                    _buildGpsCard(),
                    const SizedBox(height: 20),

                    // Etkinlik adı
                    const Text('Etkinlik adı', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppPalette.primaryText)),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        hintText: 'Örn. Akustik Müzik Gecesi',
                      ),
                      validator: (val) => (val == null || val.trim().isEmpty) ? 'Lütfen bir başlık girin.' : null,
                    ),
                    const SizedBox(height: 16),

                    // Tarih ve saat
                    const Text('Tarih ve saat', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppPalette.primaryText)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _pickDateTime(isStart: true),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: AppPalette.inputFill,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    _startAt == null
                                        ? 'Tarih seçiniz'
                                        : DateFormat('dd MMMM yyyy').format(_startAt!),
                                    style: const TextStyle(fontSize: 13, color: AppPalette.primaryText),
                                  ),
                                  const Spacer(),
                                  const Icon(Icons.calendar_today_rounded, size: 16, color: AppPalette.secondaryText),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _pickDateTime(isStart: false),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: AppPalette.inputFill,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                _endAt == null
                                    ? 'Saat'
                                    : DateFormat('HH:mm').format(_endAt!),
                                style: const TextStyle(fontSize: 13, color: AppPalette.primaryText),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Konum / Kapasite
                    const Text('Konum ve Kapasite', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppPalette.primaryText)),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _capacityController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        hintText: 'Kapasite (Örn: 50 veya sınırsız için 0)',
                        suffixIcon: Icon(Icons.location_on_outlined, color: AppPalette.secondaryText, size: 20),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Açıklama
                    const Text('Açıklama', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppPalette.primaryText)),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Etkinliğin hakkında bilgi ver...',
                      ),
                      validator: (val) => (val == null || val.trim().isEmpty) ? 'Lütfen bir açıklama yazın.' : null,
                    ),
                    const SizedBox(height: 28),

                    // Submit Action Button matching mockup (#7E8B52 Olive Green)
                    ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppPalette.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                      child: const Text('Oluştur ve Paylaş', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildGpsCard() {
    final Color cardColor = _verifiedPosition == null
        ? (_gpsError != null ? Colors.red.shade50 : AppPalette.primary.withValues(alpha: 0.1))
        : (_isMockLocation ? Colors.orange.shade50 : AppPalette.primary.withValues(alpha: 0.12));

    final Color borderColor = _verifiedPosition == null
        ? (_gpsError != null ? Colors.red : AppPalette.primary)
        : (_isMockLocation ? Colors.orange : AppPalette.primary);

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor.withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _verifiedPosition == null
                    ? (_gpsError != null ? Icons.error_outline_rounded : Icons.gps_fixed_rounded)
                    : (_isMockLocation ? Icons.warning_amber_rounded : Icons.check_circle_outline_rounded),
                color: borderColor,
              ),
              const SizedBox(width: 8),
              Text(
                _verifiedPosition == null
                    ? (_gpsError != null ? 'GPS Doğrulama Hatası' : 'GPS Doğrulaması Gerekli')
                    : (_isMockLocation ? 'Konum Doğrulandı (Şüpheli)' : 'Konum Doğrulandı'),
                style: TextStyle(fontWeight: FontWeight.w700, color: borderColor, fontSize: 14.5),
              ),
            ],
          ),
          if (!_isVerifyingGps && _verifiedPosition == null) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _verifyGps,
              icon: const Icon(Icons.security_rounded, size: 16),
              label: const Text('Konumu Doğrula'),
              style: OutlinedButton.styleFrom(
                foregroundColor: borderColor,
                side: BorderSide(color: borderColor),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ]
        ],
      ),
    );
  }
}
