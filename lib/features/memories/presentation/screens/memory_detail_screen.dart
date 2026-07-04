import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/safe_image.dart';
import '../../domain/entities/memory.dart';
import '../../domain/entities/memory_comment.dart';
import '../../domain/entities/memory_report_reason.dart';
import '../providers/memory_providers.dart';

class MemoryDetailScreen extends ConsumerStatefulWidget {
  final String memoryId;

  const MemoryDetailScreen({
    super.key,
    required this.memoryId,
  });

  @override
  ConsumerState<MemoryDetailScreen> createState() => _MemoryDetailScreenState();
}

class _MemoryDetailScreenState extends ConsumerState<MemoryDetailScreen> {
  final TextEditingController _commentController = TextEditingController();
  MemoryComment? _replyTarget;
  DateTime? _lastCommentSubmitTime;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _submitComment() {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    if (text.length > 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Yorum en fazla 200 karakter olmalıdır.'), backgroundColor: Colors.red),
      );
      return;
    }

    if (RegExp(r'<[^>]*>').hasMatch(text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Yorum geçersiz karakterler içeriyor.'), backgroundColor: Colors.red),
      );
      return;
    }

    final now = DateTime.now();
    if (_lastCommentSubmitTime != null && now.difference(_lastCommentSubmitTime!) < const Duration(seconds: 2)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen çok hızlı yorum göndermeyin.'), backgroundColor: Colors.red),
      );
      return;
    }
    _lastCommentSubmitTime = now;

    ref.read(memoryCommentsNotifierProvider(widget.memoryId).notifier).postComment(
          text,
          parentId: _replyTarget?.id,
        );

    _commentController.clear();
    setState(() {
      _replyTarget = null;
    });
  }

  void _showReportDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) {
        MemoryReportReason selectedReason = MemoryReportReason.spam;
        final detailsController = TextEditingController();

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppPalette.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: const Text(
                'Anıyı Rapor Et',
                style: TextStyle(fontWeight: FontWeight.w700, color: AppPalette.primaryText),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Raporlama nedeninizi seçiniz:', style: TextStyle(color: AppPalette.secondaryText)),
                  const SizedBox(height: 12),
                  DropdownButton<MemoryReportReason>(
                    value: selectedReason,
                    isExpanded: true,
                    items: MemoryReportReason.values.map((reason) {
                      return DropdownMenuItem<MemoryReportReason>(
                        value: reason,
                        child: Text(reason.localizedName),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() {
                          selectedReason = val;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: detailsController,
                    decoration: const InputDecoration(
                      hintText: 'Açıklama (isteğe bağlı)...',
                    ),
                    maxLines: 2,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Vazgeç', style: TextStyle(color: AppPalette.secondaryText)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    final result = await ref.read(memoryRepositoryProvider).reportMemory(
                          memoryId: widget.memoryId,
                          reason: selectedReason,
                          details: detailsController.text.trim(),
                        );
                    if (context.mounted) {
                      final success = result.isSuccess;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(success ? 'Raporunuz başarıyla iletildi.' : 'Rapor iletilemedi.'),
                          backgroundColor: success ? AppPalette.primary : Colors.red,
                        ),
                      );
                    }
                  },
                  child: const Text('Gönder'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final memoryAsync = ref.watch(memoryDetailNotifierProvider(widget.memoryId));
    final commentsAsync = ref.watch(memoryCommentsNotifierProvider(widget.memoryId));

    return Scaffold(
      backgroundColor: AppPalette.background,
      appBar: AppBar(
        title: const Text('Anı Detayı'),
        backgroundColor: AppPalette.background,
        actions: [
          IconButton(
            icon: const Icon(Icons.report_problem_outlined, color: AppPalette.darkAccent),
            onPressed: () => _showReportDialog(context),
          ),
        ],
      ),
      body: memoryAsync.when(
        data: (memory) {
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. Image Gallery
                      _buildGallery(memory),

                      Padding(
                        padding: const EdgeInsets.all(18.0),
                        child: Container(
                          padding: const EdgeInsets.all(20.0),
                          decoration: BoxDecoration(
                            color: AppPalette.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: AppPalette.borderSubtle),
                            boxShadow: const [
                              BoxShadow(
                                color: AppPalette.shadowColor,
                                blurRadius: 16,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 2. Creator Info and Date
                              _buildHeader(memory),
                              const Divider(height: 28),

                              // 3. Immutability Info
                              _buildImmutabilityBanner(memory),
                              const SizedBox(height: 14),

                              // 4. Mock location warning
                              if (memory.isMockLocation) _buildMockLocationBanner(),

                              // 5. Title & Description
                              Text(
                                memory.title,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: AppPalette.primaryText,
                                  letterSpacing: -0.4,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                memory.description,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  height: 1.5,
                                  color: AppPalette.primaryText,
                                ),
                              ),
                              const SizedBox(height: 24),

                              // 6. Comments section title
                              const Text(
                                'Yorumlar',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: AppPalette.primaryText,
                                ),
                              ),
                              const SizedBox(height: 12),

                              // 7. Comments List
                              commentsAsync.when(
                                data: (comments) => _buildCommentsList(comments),
                                loading: () => const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(16),
                                    child: CircularProgressIndicator(color: AppPalette.primary),
                                  ),
                                ),
                                error: (e, s) => Text('Yorumlar yüklenemedi: $e'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // 8. Bottom Comment Input Bar
              _buildCommentInputBar(),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppPalette.primary)),
        error: (e, s) => Center(child: Text('Anı detayları yüklenemedi: $e')),
      ),
    );
  }

  Widget _buildGallery(Memory memory) {
    if (memory.imageUrls.isEmpty) {
      return Container(
        height: 220,
        color: AppPalette.primary.withValues(alpha: 0.1),
        child: const Center(
          child: Icon(Icons.image_not_supported_outlined, size: 48, color: AppPalette.darkAccent),
        ),
      );
    }

    return SizedBox(
      height: 240,
      child: PageView.builder(
        itemCount: memory.imageUrls.length,
        itemBuilder: (context, index) {
          final url = memory.imageUrls[index];
          return SafeImage(
            imageUrl: url,
            fit: BoxFit.cover,
          );
        },
      ),
    );
  }

  Widget _buildHeader(Memory memory) {
    final dateStr = DateFormat('dd.MM.yyyy HH:mm').format(memory.createdAt);
    return Row(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: AppPalette.background,
          backgroundImage: memory.ownerAvatarUrl != null ? NetworkImage(memory.ownerAvatarUrl!) : null,
          child: memory.ownerAvatarUrl == null ? const Icon(Icons.person_rounded, color: AppPalette.darkAccent) : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                memory.ownerName,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppPalette.primaryText),
              ),
              Text(
                '${memory.city}, ${memory.country}',
                style: const TextStyle(color: AppPalette.secondaryText, fontSize: 12),
              ),
            ],
          ),
        ),
        Text(
          dateStr,
          style: const TextStyle(color: AppPalette.secondaryText, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildImmutabilityBanner(Memory memory) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppPalette.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppPalette.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_outline_rounded, color: AppPalette.primary, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Konum (${memory.latitude.toStringAsFixed(4)}, ${memory.longitude.toStringAsFixed(4)}) ve Zaman bilgisi değiştirilemez şekilde mühürlenmiştir.',
              style: const TextStyle(color: AppPalette.primaryText, fontSize: 11.5, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMockLocationBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppPalette.warmAccent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppPalette.warmAccent.withValues(alpha: 0.4)),
      ),
      child: const Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: AppPalette.warmAccent, size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Bu anı oluşturulurken sahte konum kullanımı şüphesi algılanmıştır.',
              style: TextStyle(color: AppPalette.primaryText, fontSize: 11.5, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentsList(List<MemoryComment> comments) {
    if (comments.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20.0),
        child: Center(
          child: Text(
            'Henüz yorum yapılmamış. İlk yorumu sen yap!',
            style: TextStyle(color: AppPalette.secondaryText, fontSize: 13),
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: comments.length,
      separatorBuilder: (context, index) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final comment = comments[index];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCommentTile(comment),
            
            if (comment.replies.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 32.0, top: 10.0),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: comment.replies.length,
                  separatorBuilder: (context, idx) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    return _buildCommentTile(comment.replies[idx], isReply: true);
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildCommentTile(MemoryComment comment, {bool isReply = false}) {
    final timeStr = DateFormat('dd.MM HH:mm').format(comment.createdAt);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: isReply ? 12 : 16,
          backgroundColor: AppPalette.background,
          backgroundImage: comment.authorAvatarUrl != null ? NetworkImage(comment.authorAvatarUrl!) : null,
          child: comment.authorAvatarUrl == null ? Icon(Icons.person_rounded, size: isReply ? 12 : 16, color: AppPalette.darkAccent) : null,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    comment.authorName,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppPalette.primaryText),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    timeStr,
                    style: const TextStyle(color: AppPalette.secondaryText, fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                comment.content,
                style: const TextStyle(fontSize: 13, color: AppPalette.primaryText),
              ),
              if (!isReply) ...[
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _replyTarget = comment;
                    });
                  },
                  child: const Text(
                    'Cevapla',
                    style: TextStyle(color: AppPalette.primary, fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ]
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCommentInputBar() {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        top: 12,
      ),
      decoration: const BoxDecoration(
        color: AppPalette.white,
        border: Border(top: BorderSide(color: AppPalette.borderSubtle)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_replyTarget != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${_replyTarget!.authorName} kullanıcısına yanıt veriyorsunuz...',
                      style: const TextStyle(color: AppPalette.darkAccent, fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _replyTarget = null),
                    child: const Icon(Icons.close_rounded, size: 16, color: AppPalette.darkAccent),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _commentController,
                  style: const TextStyle(fontSize: 14, color: AppPalette.primaryText),
                  decoration: InputDecoration(
                    hintText: _replyTarget != null ? 'Yanıtınızı yazın...' : 'Yorum yazın...',
                    hintStyle: const TextStyle(fontSize: 14, color: AppPalette.secondaryText),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    fillColor: AppPalette.background.withValues(alpha: 0.7),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                decoration: const BoxDecoration(
                  color: AppPalette.primary,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.send_rounded, color: AppPalette.white, size: 20),
                  onPressed: _submitComment,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
