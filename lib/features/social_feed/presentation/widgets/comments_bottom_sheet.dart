import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/social_feed_providers.dart';
import '../../domain/entities/comment.dart';

class CommentsBottomSheet extends ConsumerStatefulWidget {
  final String postId;

  const CommentsBottomSheet({
    super.key,
    required this.postId,
  });

  @override
  ConsumerState<CommentsBottomSheet> createState() => _CommentsBottomSheetState();
}

class _CommentsBottomSheetState extends ConsumerState<CommentsBottomSheet> {
  final TextEditingController _controller = TextEditingController();
  Comment? _replyTarget;
  DateTime? _lastSubmitTime;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submitComment() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    if (text.length > 200) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Yorum en fazla 200 karakter olmalıdır.'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    if (RegExp(r'<[^>]*>').hasMatch(text)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Yorum geçersiz karakterler içeriyor.'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final now = DateTime.now();
    if (_lastSubmitTime != null && now.difference(_lastSubmitTime!) < const Duration(seconds: 2)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lütfen çok hızlı yorum göndermeyin.'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }
    _lastSubmitTime = now;

    ref
        .read(commentsNotifierProvider(widget.postId).notifier)
        .addComment(text, parentId: _replyTarget?.commentId);

    _controller.clear();
    setState(() {
      _replyTarget = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final commentsAsync = ref.watch(commentsNotifierProvider(widget.postId));
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28.0)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              color: AppPalette.white.withValues(alpha: 0.94),
              child: Column(
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 12.0, bottom: 10.0),
                    width: 38.0,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: AppPalette.darkAccent.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(2.5),
                    ),
                  ),
                  
                  const Text(
                    'Yorumlar',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16.0,
                      color: AppPalette.primaryText,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Divider(height: 1),

                  Expanded(
                    child: commentsAsync.when(
                      data: (comments) {
                        if (comments.isEmpty) {
                          return const Center(
                            child: Text(
                              'Henüz yorum yapılmamış.\nİlk yorumu sen yaz!',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppPalette.secondaryText, fontSize: 14),
                            ),
                          );
                        }
                        return ListView.builder(
                          controller: scrollController,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: comments.length,
                          itemBuilder: (context, index) {
                            final comment = comments[index];
                            return _buildCommentNode(comment, currentUserId);
                          },
                        );
                      },
                      loading: () => const Center(
                        child: CircularProgressIndicator(color: AppPalette.primary, strokeWidth: 2),
                      ),
                      error: (err, stack) => Center(child: Text('Hata: $err')),
                    ),
                  ),

                  if (_replyTarget != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      color: AppPalette.primary.withValues(alpha: 0.1),
                      child: Row(
                        children: [
                          Text(
                            '${_replyTarget!.authorName} kullanıcısına yanıt veriliyor',
                            style: const TextStyle(
                              fontSize: 12.0,
                              color: AppPalette.darkAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _replyTarget = null;
                              });
                            },
                            child: const Icon(Icons.close_rounded, size: 16.0, color: AppPalette.darkAccent),
                          ),
                        ],
                      ),
                    ),

                  SafeArea(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: 14.0,
                        right: 14.0,
                        top: 8.0,
                        bottom: MediaQuery.of(context).viewInsets.bottom + 8.0,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              style: const TextStyle(fontSize: 14.0, color: AppPalette.primaryText),
                              decoration: InputDecoration(
                                hintText: _replyTarget != null ? 'Yanıtınızı yazın...' : 'Yorum yazın...',
                                hintStyle: const TextStyle(fontSize: 14.0, color: AppPalette.secondaryText),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
                                filled: true,
                                fillColor: AppPalette.background.withValues(alpha: 0.7),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24.0),
                                  borderSide: const BorderSide(color: AppPalette.borderSubtle),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24.0),
                                  borderSide: const BorderSide(color: AppPalette.borderSubtle),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24.0),
                                  borderSide: const BorderSide(color: AppPalette.primary, width: 1.5),
                                ),
                              ),
                              maxLines: null,
                              maxLength: 200,
                              buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null,
                            ),
                          ),
                          const SizedBox(width: 8.0),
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
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCommentNode(Comment comment, String? currentUserId) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 16.0,
                backgroundColor: AppPalette.background,
                backgroundImage: comment.authorAvatarUrl != null ? NetworkImage(comment.authorAvatarUrl!) : null,
                child: comment.authorAvatarUrl == null ? const Icon(Icons.person_rounded, size: 16.0, color: AppPalette.darkAccent) : null,
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppPalette.background.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            comment.authorName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.0,
                              color: AppPalette.primaryText,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            comment.content,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: AppPalette.primaryText,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4.0),
                    Padding(
                      padding: const EdgeInsets.only(left: 6.0),
                      child: Row(
                        children: [
                          Text(
                            _timeLabel(comment.createdAt),
                            style: const TextStyle(color: AppPalette.secondaryText, fontSize: 11.0),
                          ),
                          const SizedBox(width: 16.0),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _replyTarget = comment;
                              });
                            },
                            child: const Text(
                              'Yanıtla',
                              style: TextStyle(color: AppPalette.darkAccent, fontSize: 11.0, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (comment.replies.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 42.0, top: 6.0),
              child: Column(
                children: comment.replies.map((reply) => _buildReplyNode(reply)).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildReplyNode(Comment reply) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12.0,
            backgroundColor: AppPalette.background,
            backgroundImage: reply.authorAvatarUrl != null ? NetworkImage(reply.authorAvatarUrl!) : null,
            child: reply.authorAvatarUrl == null ? const Icon(Icons.person_rounded, size: 12.0, color: AppPalette.darkAccent) : null,
          ),
          const SizedBox(width: 8.0),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppPalette.background.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reply.authorName,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.0, color: AppPalette.primaryText),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    reply.content,
                    style: const TextStyle(fontSize: 12.5, color: AppPalette.primaryText),
                  ),
                  const SizedBox(height: 2.0),
                  Text(
                    _timeLabel(reply.createdAt),
                    style: const TextStyle(color: AppPalette.secondaryText, fontSize: 10.5),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _timeLabel(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'şimdi';
    if (diff.inMinutes < 60) return '${diff.inMinutes}d';
    if (diff.inHours < 24) return '${diff.inHours}sa';
    return '${diff.inDays}g';
  }
}
