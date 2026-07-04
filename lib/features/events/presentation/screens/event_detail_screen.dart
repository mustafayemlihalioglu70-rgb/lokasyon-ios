import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/event.dart';
import '../../domain/entities/event_comment.dart';
import '../../domain/entities/event_participant.dart';
import '../providers/event_providers.dart';

class EventDetailScreen extends ConsumerStatefulWidget {
  final String eventId;
  const EventDetailScreen({super.key, required this.eventId});

  @override
  ConsumerState<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends ConsumerState<EventDetailScreen> {
  final TextEditingController _commentController = TextEditingController();
  EventComment? _replyTarget;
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

    ref.read(eventCommentsNotifierProvider(widget.eventId).notifier).postComment(
          text,
          parentId: _replyTarget?.id,
        );

    _commentController.clear();
    setState(() {
      _replyTarget = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final eventAsync = ref.watch(eventDetailNotifierProvider(widget.eventId));
    final commentsAsync = ref.watch(eventCommentsNotifierProvider(widget.eventId));
    final participantsAsync = ref.watch(eventParticipantsNotifierProvider(widget.eventId));
    String? currentUserId;
    try {
      currentUserId = FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      currentUserId = 'test_user';
    }

    return Scaffold(
      backgroundColor: AppPalette.background,
      appBar: AppBar(
        title: const Text('Etkinlik Detayı'),
        backgroundColor: AppPalette.background,
        centerTitle: true,
      ),
      body: eventAsync.when(
        data: (event) {
          final isHost = event.hostId == currentUserId;
          final isPast = event.endAt.isBefore(DateTime.now());
          final isCancelled = event.status == 'cancelled';

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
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
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 1. Header
                        _buildHeader(event),
                        const Divider(height: 28),

                        // 2. Event Info Card
                        _buildEventInfo(event),
                        const SizedBox(height: 16),

                        // 3. Location Preview Card
                        _buildLocationPreview(event),
                        const SizedBox(height: 20),

                        // 4. Participants Section
                        Row(
                          children: [
                            const Text(
                              'Katılımcılar',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppPalette.primaryText),
                            ),
                            const Spacer(),
                            if (participantsAsync.value != null)
                              Text(
                                '${participantsAsync.value!.length} kişi',
                                style: const TextStyle(color: AppPalette.secondaryText, fontSize: 13),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        participantsAsync.when(
                          data: (participants) => _buildParticipantsList(participants, event),
                          loading: () => const SizedBox(height: 50, child: Center(child: CircularProgressIndicator(color: AppPalette.primary))),
                          error: (e, s) => Text('Katılımcılar yüklenemedi: $e'),
                        ),
                        const SizedBox(height: 20),

                        // 5. Join / Cancel Action Button
                        if (!isPast && !isCancelled)
                          _buildActionButtons(event, participantsAsync.value ?? [], isHost, currentUserId),

                        const SizedBox(height: 24),
                        const Divider(),
                        const SizedBox(height: 12),

                        // 6. Comments section
                        const Text(
                          'Etkinlik Sohbeti & Yorumlar',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppPalette.primaryText),
                        ),
                        const SizedBox(height: 12),

                        commentsAsync.when(
                          data: (comments) => _buildCommentsList(comments),
                          loading: () => const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator(color: AppPalette.primary))),
                          error: (e, s) => Text('Yorumlar yüklenemedi: $e'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // 7. Comment Bar
              _buildCommentInputBar(),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppPalette.primary)),
        error: (e, s) => Center(child: Text('Etkinlik detayları yüklenemedi: $e')),
      ),
    );
  }

  Widget _buildHeader(Event event) {
    final startStr = DateFormat('dd.MM.yyyy HH:mm').format(event.startAt);
    final endStr = DateFormat('HH:mm').format(event.endAt);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                event.title,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppPalette.primaryText, letterSpacing: -0.4),
              ),
            ),
            _buildStatusBadge(event),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.access_time_rounded, size: 16, color: AppPalette.primary),
            const SizedBox(width: 6),
            Text(
              '$startStr - $endStr',
              style: const TextStyle(color: AppPalette.primaryText, fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusBadge(Event event) {
    final isPast = event.endAt.isBefore(DateTime.now());
    String label = 'AKTİF';
    Color color = AppPalette.primary;

    if (event.status == 'cancelled') {
      label = 'İPTAL EDİLDİ';
      color = Colors.red;
    } else if (isPast) {
      label = 'BİTTİ';
      color = AppPalette.secondaryText;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildEventInfo(Event event) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppPalette.background.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppPalette.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildInfoColumn(
                Icons.people_outline_rounded,
                'Kapasite',
                event.capacity == 0 ? 'Sınırsız' : '${event.participantCount}/${event.capacity}',
              ),
              _buildInfoColumn(
                event.visibility == 'public' ? Icons.public_rounded : Icons.lock_outline_rounded,
                'Görünürlük',
                event.visibility == 'public' ? 'Açık' : 'Gizli',
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text('Açıklama', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppPalette.primaryText)),
          const SizedBox(height: 6),
          Text(
            event.description,
            style: const TextStyle(color: AppPalette.primaryText, fontSize: 14, height: 1.45),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoColumn(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: AppPalette.primary, size: 22),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: AppPalette.secondaryText, fontSize: 11)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppPalette.primaryText)),
      ],
    );
  }

  Widget _buildLocationPreview(Event event) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppPalette.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppPalette.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.location_on_rounded, color: AppPalette.primary, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${event.city}, ${event.country}',
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppPalette.primaryText, fontSize: 14),
                ),
                Text(
                  'Koordinat: ${event.latitude.toStringAsFixed(4)}, ${event.longitude.toStringAsFixed(4)}',
                  style: const TextStyle(color: AppPalette.secondaryText, fontSize: 12, fontFamily: 'monospace'),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildParticipantsList(List<EventParticipant> participants, Event event) {
    if (participants.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8.0),
        child: Text('Henüz kimse katılmadı. İlk katılan sen ol!', style: TextStyle(color: AppPalette.secondaryText, fontSize: 13)),
      );
    }

    return SizedBox(
      height: 50,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: participants.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final p = participants[index];
          return Tooltip(
            message: p.userName,
            child: CircleAvatar(
              backgroundColor: AppPalette.primary.withValues(alpha: 0.2),
              backgroundImage: p.userAvatarUrl != null ? NetworkImage(p.userAvatarUrl!) : null,
              child: p.userAvatarUrl == null ? Text(p.userName.characters.first.toUpperCase(), style: const TextStyle(color: AppPalette.primaryText)) : null,
            ),
          );
        },
      ),
    );
  }

  Widget _buildActionButtons(Event event, List<EventParticipant> participants, bool isHost, String? currentUserId) {
    final isJoined = participants.any((p) => p.userId == currentUserId);

    if (isHost) {
      return ElevatedButton.icon(
        onPressed: () async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: AppPalette.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('Etkinliği İptal Et'),
              content: const Text('Bu etkinliği iptal etmek istediğinize emin misiniz?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Vazgeç')),
                TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('İptal Et', style: TextStyle(color: Colors.red))),
              ],
            ),
          );
          if (confirm == true) {
            await ref.read(eventDetailNotifierProvider(widget.eventId).notifier).cancel();
          }
        },
        icon: const Icon(Icons.cancel_outlined, size: 18),
        label: const Text('Etkinliği İptal Et'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: AppPalette.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
      );
    }

    return ElevatedButton.icon(
      onPressed: () async {
        if (isJoined) {
          await ref.read(eventDetailNotifierProvider(widget.eventId).notifier).leave();
        } else {
          await ref.read(eventDetailNotifierProvider(widget.eventId).notifier).join();
        }
      },
      icon: Icon(isJoined ? Icons.exit_to_app_rounded : Icons.check_circle_outline_rounded, size: 18),
      label: Text(isJoined ? 'Etkinlikten Ayrıl' : 'Etkinliğe Katıl'),
      style: ElevatedButton.styleFrom(
        backgroundColor: isJoined ? AppPalette.white : AppPalette.primary,
        foregroundColor: isJoined ? AppPalette.primaryText : AppPalette.white,
        side: isJoined ? const BorderSide(color: AppPalette.borderSubtle) : BorderSide.none,
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
    );
  }

  Widget _buildCommentsList(List<EventComment> comments) {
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

  Widget _buildCommentTile(EventComment comment, {bool isReply = false}) {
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
