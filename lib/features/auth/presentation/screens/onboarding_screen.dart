import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/auth_providers.dart';
import '../../domain/validators/username_validator.dart';
import '../../domain/entities/user_profile.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const List<String> _turkeyCities = [
    'Adana', 'Adıyaman', 'Afyonkarahisar', 'Ağrı', 'Amasya', 'Ankara', 'Antalya', 'Artvin', 'Aydın', 'Balıkesir',
    'Bilecik', 'Bingöl', 'Bitlis', 'Bolu', 'Burdur', 'Bursa', 'Çanakkale', 'Çankırı', 'Çorum', 'Denizli',
    'Diyarbakır', 'Edirne', 'Elazığ', 'Erzincan', 'Erzurum', 'Eskişehir', 'Gaziantep', 'Giresun', 'Gümüşhane', 'Hakkari',
    'Hatay', 'Isparta', 'Mersin', 'İstanbul', 'İzmir', 'Kars', 'Kastamonu', 'Kayseri', 'Kırklareli', 'Kırşehir',
    'Kocaeli', 'Konya', 'Kütahya', 'Malatya', 'Manisa', 'Kahramanmaraş', 'Mardin', 'Muğla', 'Muş', 'Nevşehir',
    'Niğde', 'Ordu', 'Rize', 'Sakarya', 'Samsun', 'Siirt', 'Sinop', 'Sivas', 'Tekirdağ', 'Tokat',
    'Trabzon', 'Tunceli', 'Şanlıurfa', 'Uşak', 'Van', 'Yozgat', 'Zonguldak', 'Aksaray', 'Bayburt', 'Karaman',
    'Kırıkkale', 'Batman', 'Şırnak', 'Bartın', 'Ardahan', 'Iğdır', 'Yalova', 'Karabük', 'Kilis', 'Osmaniye', 'Düzce'
  ];

  final _formKey = GlobalKey<FormState>();
  final _displayNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _cityController = TextEditingController();
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();
  
  int _currentStep = 0;
  bool _acceptTerms = false;
  bool _isCheckingUsername = false;
  String? _usernameError;
  
  bool _isSendingCode = false;
  bool _codeSent = false;
  bool _isVerifyingCode = false;
  String? _verificationId;
  int? _resendToken;
  String? _phoneError;
  String? _codeError;

  @override
  void dispose() {
    _displayNameController.dispose();
    _usernameController.dispose();
    _cityController.dispose();
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _checkUsername(String username) async {
    if (username.isEmpty || username.length < 3) return;
    setState(() {
      _isCheckingUsername = true;
      _usernameError = null;
    });

    try {
      final result = await ref.read(authRepositoryProvider).isUsernameUnique(username);
      if (mounted) {
        result.fold(
          onSuccess: (isUnique) {
            setState(() {
              _isCheckingUsername = false;
              _usernameError = isUnique ? null : 'Bu kullanıcı adı zaten alınmış';
            });
          },
          onFailure: (failure) {
            setState(() {
              _isCheckingUsername = false;
              _usernameError = 'Doğrulama hatası: ${failure.toString()}';
            });
          },
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isCheckingUsername = false;
        });
      }
    }
  }

  void _goToStep1() {
    if (!_formKey.currentState!.validate()) return;
    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profilinizi oluşturmak için Kullanım Koşullarını kabul etmelisiniz'),
          backgroundColor: AppPalette.warmAccent,
        ),
      );
      return;
    }
    if (_usernameError != null) return;

    setState(() {
      _currentStep = 1;
    });
  }

  Future<void> _sendVerificationCode() async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty || phone.length < 10) {
      setState(() {
        _phoneError = 'Lütfen geçerli bir telefon numarası girin (örn. 5051234567)';
      });
      return;
    }

    setState(() {
      _isSendingCode = true;
      _phoneError = null;
    });

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: '+90$phone',
        verificationCompleted: (PhoneAuthCredential credential) async {
          try {
            await FirebaseAuth.instance.currentUser?.linkWithCredential(credential);
          } catch (_) {}
          if (mounted) {
            setState(() {
              _isSendingCode = false;
            });
            await _submitProfile(phone);
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          if (mounted) {
            setState(() {
              _isSendingCode = false;
              _phoneError = 'Doğrulama başarısız oldu: ${e.message}';
            });
          }
        },
        codeSent: (String verificationId, int? resendToken) {
          if (mounted) {
            setState(() {
              _verificationId = verificationId;
              _resendToken = resendToken;
              _isSendingCode = false;
              _codeSent = true;
            });
          }
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          if (mounted) {
            _verificationId = verificationId;
          }
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSendingCode = false;
          _phoneError = 'Kod gönderilirken hata oluştu: $e';
        });
      }
    }
  }

  Future<void> _verifyCodeAndSubmit() async {
    final code = _codeController.text.trim();
    if (code.isEmpty || code.length < 6) {
      setState(() {
        _codeError = 'Lütfen 6 haneli doğrulama kodunu girin';
      });
      return;
    }

    if (_verificationId == null) {
      setState(() {
        _codeError = 'Doğrulama oturumu bulunamadı. Lütfen tekrar kod isteyin.';
      });
      return;
    }

    setState(() {
      _isVerifyingCode = true;
      _codeError = null;
    });

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: code,
      );

      await FirebaseAuth.instance.currentUser?.linkWithCredential(credential);
      final phone = _phoneController.text.trim();
      await _submitProfile(phone);
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() {
          _isVerifyingCode = false;
          _codeError = 'Hatalı kod veya doğrulama hatası: ${e.message}';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isVerifyingCode = false;
          _codeError = 'Beklenmedik bir hata oluştu: $e';
        });
      }
    }
  }

  Future<void> _submitProfile([String phone = '']) async {
    await ref.read(authNotifierProvider.notifier).completeProfile(
      username: _usernameController.text,
      displayName: _displayNameController.text,
      city: _cityController.text,
      phoneNumber: phone.isNotEmpty ? '+90$phone' : null,
      phoneVerified: phone.isNotEmpty,
    );

    if (mounted) {
      setState(() {
        _isVerifyingCode = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);

    ref.listen<AsyncValue<UserProfile?>>(
      authNotifierProvider,
      (previous, next) {
        next.whenOrNull(
          error: (error, stackTrace) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(error.toString()),
                backgroundColor: Colors.redAccent,
              ),
            );
          },
        );
      },
    );

    return Scaffold(
      backgroundColor: AppPalette.background,
      appBar: AppBar(
        title: Text(_currentStep == 0 ? 'Profilini Tamamla' : 'Telefon Doğrulaması'),
        backgroundColor: AppPalette.background,
        automaticallyImplyLeading: false,
        leading: _currentStep == 1
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: AppPalette.primaryText),
                onPressed: () {
                  setState(() {
                    _currentStep = 0;
                  });
                },
              )
            : null,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Container(
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: AppPalette.white,
              borderRadius: BorderRadius.circular(24.0),
              border: Border.all(color: AppPalette.borderSubtle),
              boxShadow: const [
                BoxShadow(
                  color: AppPalette.shadowColor,
                  blurRadius: 20.0,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: _currentStep == 0
                ? _buildStep0(authState)
                : _buildStep1(authState),
          ),
        ),
      ),
    );
  }

  Widget _buildStep0(AsyncValue<UserProfile?> authState) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Profilinizi Tanımlayın',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppPalette.primaryText,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Diğer kullanıcıların sizi tanıması için bilgilerinizi girin.',
            style: TextStyle(
              color: AppPalette.secondaryText,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 24),

          // Display Name Field
          TextFormField(
            controller: _displayNameController,
            decoration: const InputDecoration(
              labelText: 'Ad Soyad',
              prefixIcon: Icon(Icons.person_outline_rounded, color: AppPalette.darkAccent),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Lütfen adınızı soyadınızı girin';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),

          // Username Field
          TextFormField(
            controller: _usernameController,
            decoration: InputDecoration(
              labelText: 'Kullanıcı Adı',
              prefixIcon: const Icon(Icons.alternate_email_rounded, color: AppPalette.darkAccent),
              suffixIcon: _isCheckingUsername
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: Padding(
                        padding: EdgeInsets.all(12.0),
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppPalette.primary),
                      ),
                    )
                  : null,
              errorText: _usernameError,
            ),
            onChanged: (val) {
              if (val.length >= 3) {
                _checkUsername(val);
              }
            },
            validator: (value) {
              final err = UsernameValidator.validate(value);
              if (err != null) return err;
              return _usernameError;
            },
          ),
          const SizedBox(height: 14),

          // City Autocomplete Field
          Autocomplete<String>(
            optionsBuilder: (TextEditingValue textEditingValue) {
              if (textEditingValue.text.isEmpty) {
                return const Iterable<String>.empty();
              }
              return _turkeyCities.where((String option) {
                final search = textEditingValue.text.toLowerCase()
                    .replaceAll('ı', 'i')
                    .replaceAll('ğ', 'g')
                    .replaceAll('ü', 'u')
                    .replaceAll('ş', 's')
                    .replaceAll('ö', 'o')
                    .replaceAll('ç', 'c');
                final opt = option.toLowerCase()
                    .replaceAll('ı', 'i')
                    .replaceAll('ğ', 'g')
                    .replaceAll('ü', 'u')
                    .replaceAll('ş', 's')
                    .replaceAll('ö', 'o')
                    .replaceAll('ç', 'c');
                return opt.contains(search);
              });
            },
            onSelected: (String selection) {
              _cityController.text = selection;
            },
            optionsViewBuilder: (context, onSelected, options) {
              return Align(
                alignment: Alignment.topLeft,
                child: Material(
                  elevation: 6.0,
                  borderRadius: BorderRadius.circular(16),
                  color: AppPalette.white,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width - 88,
                      maxHeight: 200,
                    ),
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: options.length,
                      itemBuilder: (BuildContext context, int index) {
                        final String option = options.elementAt(index);
                        return InkWell(
                          onTap: () => onSelected(option),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                            child: Text(
                              option,
                              style: const TextStyle(fontSize: 14.5, color: AppPalette.primaryText),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
            fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
              if (controller.text.isEmpty && _cityController.text.isNotEmpty) {
                controller.text = _cityController.text;
              }
              controller.addListener(() {
                _cityController.text = controller.text;
              });
              
              return TextFormField(
                controller: controller,
                focusNode: focusNode,
                decoration: const InputDecoration(
                  labelText: 'Yaşadığınız Şehir (İsteğe Bağlı)',
                  prefixIcon: Icon(Icons.location_city_outlined, color: AppPalette.darkAccent),
                ),
                validator: (value) {
                  if (value != null && value.trim().isNotEmpty) {
                    final match = _turkeyCities.any((element) => element.toLowerCase() == value.trim().toLowerCase());
                    if (!match) {
                      return 'Lütfen listeden geçerli bir Türkiye şehri seçin';
                    }
                  }
                  return null;
                },
              );
            },
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.0),
            child: Text(
              'Bu seçenek isteğe bağlıdır. Seçiminizi ayarlardan herkese görünür veya size özel yapabilirsiniz.',
              style: TextStyle(fontSize: 12, color: AppPalette.secondaryText, height: 1.3),
            ),
          ),
          const SizedBox(height: 20),

          // Accept Terms Checkbox
          CheckboxListTile(
            activeColor: AppPalette.primary,
            title: const Text(
              'Kullanım Koşullarını ve Gizlilik Sözleşmesini kabul ediyorum.',
              style: TextStyle(fontSize: 13.5, color: AppPalette.primaryText),
            ),
            value: _acceptTerms,
            onChanged: (val) => setState(() => _acceptTerms = val ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: 24),

          // Next Button
          ElevatedButton(
            onPressed: _isCheckingUsername ? null : _goToStep1,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text(
              'Devam Et',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep1(AsyncValue<UserProfile?> authState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Telefon Doğrulaması',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppPalette.primaryText,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Hesap güvenliğiniz için lütfen telefon numaranızı doğrulayın.',
          style: TextStyle(
            color: AppPalette.secondaryText,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 24),

        // Phone Number Input
        TextFormField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          enabled: !_codeSent && !_isSendingCode,
          decoration: InputDecoration(
            labelText: 'Telefon Numarası',
            prefixText: '+90 ',
            prefixStyle: const TextStyle(color: AppPalette.primaryText, fontWeight: FontWeight.bold),
            prefixIcon: const Icon(Icons.phone_android_rounded, color: AppPalette.darkAccent),
            errorText: _phoneError,
          ),
        ),
        const SizedBox(height: 14),

        if (_codeSent) ...[
          // SMS Code Input
          TextFormField(
            controller: _codeController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            enabled: !_isVerifyingCode,
            decoration: InputDecoration(
              labelText: 'Doğrulama Kodu',
              hintText: 'Gelen SMS kodunu giriniz',
              prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppPalette.darkAccent),
              errorText: _codeError,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Lütfen telefonunuza gelen 6 haneli doğrulama kodunu girin.',
            style: TextStyle(fontSize: 12, color: AppPalette.secondaryText),
          ),
          const SizedBox(height: 20),
        ],

        // Loading or buttons
        if (authState.isLoading || _isSendingCode || _isVerifyingCode)
          const Center(
            child: CircularProgressIndicator(color: AppPalette.primary),
          )
        else if (!_codeSent)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButton(
                onPressed: _sendVerificationCode,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  'SMS Kodu Gönder',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => _submitProfile(),
                child: const Text(
                  'Şimdilik Atla',
                  style: TextStyle(color: AppPalette.secondaryText, fontSize: 14),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Telefon numaranızı daha sonra ayarlardan ekleyebilirsiniz.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppPalette.secondaryText),
              ),
            ],
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButton(
                onPressed: _verifyCodeAndSubmit,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: AppPalette.primary,
                ),
                child: const Text(
                  'Doğrula ve Kaydı Tamamla',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  setState(() {
                    _codeSent = false;
                    _codeController.clear();
                  });
                },
                child: const Text(
                  'Numarayı Değiştir',
                  style: TextStyle(color: AppPalette.darkAccent, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => _submitProfile(),
                child: const Text(
                  'Doğrulamadan Devam Et',
                  style: TextStyle(color: AppPalette.secondaryText, fontSize: 13),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
