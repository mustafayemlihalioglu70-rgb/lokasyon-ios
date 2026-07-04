import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/services/logger_service.dart';
import '../../../discover/presentation/providers/discover_providers.dart';
import '../providers/memory_providers.dart';

class CreateMemoryScreen extends ConsumerStatefulWidget {
  final double? preSelectedLat;
  final double? preSelectedLng;

  const CreateMemoryScreen({
    super.key,
    this.preSelectedLat,
    this.preSelectedLng,
  });

  @override
  ConsumerState<CreateMemoryScreen> createState() => _CreateMemoryScreenState();
}

class _CreateMemoryScreenState extends ConsumerState<CreateMemoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  
  final List<String> _selectedImagePaths = [];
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
    super.dispose();
  }

  Future<void> _pickImages() async {
    if (_selectedImagePaths.length >= 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maksimum 10 adet fotoğraf ekleyebilirsiniz.')),
      );
      return;
    }

    try {
      final List<XFile> images = await _imagePicker.pickMultiImage();
      if (images.isEmpty) return;

      int skippedLarge = 0;
      for (final img in images) {
        if (_selectedImagePaths.length >= 10) break;
        
        final size = await File(img.path).length();
        if (size > 10 * 1024 * 1024) {
          skippedLarge++;
          continue;
        }

        if (!_selectedImagePaths.contains(img.path)) {
          setState(() {
            _selectedImagePaths.add(img.path);
          });
        }
      }

      if (skippedLarge > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$skippedLarge fotoğraf 10MB limitini aştığı için eklenemedi.')),
        );
      }
    } catch (e) {
      LoggerService.e('Error picking images', e);
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImagePaths.removeAt(index);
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
            content: Text('Uyarı: Cihazda sahte konum (mock location) kullanıldığı tespit edildi.'),
            backgroundColor: Colors.orange,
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
          content: Text('Lütfen anı eklemeden önce bulunduğunuz konumu doğrulayın.'),
          backgroundColor: AppPalette.warmAccent,
        ),
      );
      return;
    }

    final result = await ref.read(memoryCreationNotifierProvider.notifier).create(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          localImagePaths: _selectedImagePaths,
          latitude: _verifiedPosition!.latitude,
          longitude: _verifiedPosition!.longitude,
          city: 'İstanbul',
          country: 'Türkiye',
        );

    if (mounted && result.isSuccess) {
      ref.invalidate(markerNotifierProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Anınız kalıcı olarak haritaya bırakıldı!'),
          backgroundColor: AppPalette.primary,
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(memoryCreationNotifierProvider);

    return Scaffold(
      backgroundColor: AppPalette.background,
      appBar: AppBar(
        title: const Text('Anı Ekle (Pin)'),
        backgroundColor: AppPalette.background,
      ),
      body: state.isLoading
          ? _buildProgressIndicator()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  color: AppPalette.white,
                  borderRadius: BorderRadius.circular(24.0),
                  border: Border.all(color: AppPalette.borderSubtle),
                  boxShadow: const [
                    BoxShadow(
                      color: AppPalette.shadowColor,
                      blurRadius: 16.0,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildGpsCard(),
                      const SizedBox(height: 20),

                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Başlık',
                          hintText: 'Anına bir başlık ver...',
                          prefixIcon: Icon(Icons.title_rounded, color: AppPalette.darkAccent),
                        ),
                        validator: (val) => (val == null || val.trim().isEmpty) ? 'Lütfen bir başlık girin.' : null,
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Açıklama',
                          hintText: 'Neler oldu? Buranın hikayesi nedir...',
                          prefixIcon: Icon(Icons.description_outlined, color: AppPalette.darkAccent),
                        ),
                        validator: (val) => (val == null || val.trim().isEmpty) ? 'Lütfen bir açıklama yazın.' : null,
                      ),
                      const SizedBox(height: 20),

                      const Text(
                        'Fotoğraflar (En fazla 10 adet, her biri max 10MB)',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: AppPalette.primaryText),
                      ),
                      const SizedBox(height: 10),
                      _buildImagePickerGrid(),
                      const SizedBox(height: 28),

                      ElevatedButton(
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Anıyı Paylaş', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildProgressIndicator() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppPalette.primary),
          SizedBox(height: 20),
          Text(
            'Görseller sıkıştırılıyor ve EXIF bilgileri temizleniyor...',
            style: TextStyle(fontWeight: FontWeight.bold, color: AppPalette.primaryText),
          ),
          SizedBox(height: 8),
          Text(
            'Lütfen işlem tamamlanana kadar uygulamayı kapatmayın.',
            style: TextStyle(color: AppPalette.secondaryText, fontSize: 12),
          ),
        ],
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
        borderRadius: BorderRadius.circular(20),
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
                style: TextStyle(fontWeight: FontWeight.w700, color: borderColor, fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_isVerifyingGps)
            const Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2.0, color: AppPalette.primary),
                ),
                SizedBox(width: 8),
                Text('En doğru GPS sinyali taranıyor (3 ölçüm yapılıyor)...', style: TextStyle(fontSize: 12.5, color: AppPalette.primaryText)),
              ],
            )
          else if (_verifiedPosition != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Koordinat: ${_verifiedPosition!.latitude.toStringAsFixed(5)}, ${_verifiedPosition!.longitude.toStringAsFixed(5)}',
                  style: const TextStyle(fontSize: 12.5, fontFamily: 'monospace', color: AppPalette.primaryText),
                ),
                Text(
                  'Hassasiyet: ${_verifiedPosition!.accuracy.toStringAsFixed(1)}m (İstenen: <= 30m)',
                  style: const TextStyle(fontSize: 12.5, color: AppPalette.secondaryText),
                ),
                if (_isMockLocation)
                  const Text(
                    'Uyarı: Cihazda sahte konum (mock location) açık olduğu tespit edildi.',
                    style: TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.w600, fontSize: 12),
                  ),
              ],
            )
          else if (_gpsError != null)
            Text(_gpsError!, style: TextStyle(color: Colors.red.shade800, fontSize: 12.5))
          else
            const Text(
              'Anılarınızı paylaşabilmek için gerçek konumunuzda olduğunuzu doğrulamanız gerekmektedir.',
              style: TextStyle(fontSize: 12.5, color: AppPalette.secondaryText),
            ),
          if (!_isVerifyingGps) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _verifyGps,
              icon: Icon(_verifiedPosition != null ? Icons.refresh_rounded : Icons.security_rounded, size: 18),
              label: Text(_verifiedPosition != null ? 'Yeniden Doğrula' : 'Konumu Doğrula'),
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

  Widget _buildImagePickerGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _selectedImagePaths.length + 1,
      itemBuilder: (context, index) {
        if (index == _selectedImagePaths.length) {
          return InkWell(
            onTap: _pickImages,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              decoration: BoxDecoration(
                color: AppPalette.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppPalette.borderSubtle, style: BorderStyle.solid),
              ),
              child: const Icon(Icons.add_photo_alternate_outlined, color: AppPalette.darkAccent, size: 26),
            ),
          );
        }

        final path = _selectedImagePaths[index];
        return Stack(
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.file(
                  File(path),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: InkWell(
                onTap: () => _removeImage(index),
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close_rounded, color: AppPalette.white, size: 14),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
