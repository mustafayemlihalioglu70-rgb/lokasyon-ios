import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/social_feed_providers.dart';
import '../../domain/entities/story.dart';
import 'story_viewer.dart';

class StoriesBar extends ConsumerWidget {
  const StoriesBar({super.key});

  void _openStoryViewer(BuildContext context, List<Story> stories, int initialIndex) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        opaque: false,
        pageBuilder: (context, _, __) => StoryViewer(stories: stories, initialStoryIndex: initialIndex),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storiesAsync = ref.watch(storiesNotifierProvider);

    return Container(
      height: 108.0,
      decoration: const BoxDecoration(
        color: Colors.transparent,
      ),
      child: storiesAsync.when(
        data: (stories) {
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
            itemCount: stories.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Hikaye özelliği yakında sizlerle!'),
                        backgroundColor: AppPalette.primary,
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(right: 14.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                color: AppPalette.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppPalette.shadowColor,
                                    blurRadius: 8,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: CircleAvatar(
                                radius: 28.0,
                                backgroundColor: AppPalette.background,
                                child: const Icon(Icons.person_rounded, color: AppPalette.darkAccent, size: 28.0),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                color: AppPalette.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.add_rounded,
                                color: AppPalette.white,
                                size: 16.0,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6.0),
                        const Text(
                          'Hikayen',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppPalette.primaryText,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final story = stories[index - 1];
              return GestureDetector(
                onTap: () => _openStoryViewer(context, stories, index - 1),
                child: Padding(
                  padding: const EdgeInsets.only(right: 14.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: _getStoryColors(story.type),
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: AppPalette.shadowColor,
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: CircleAvatar(
                          radius: 27.5,
                          backgroundColor: AppPalette.white,
                          backgroundImage: story.authorAvatarUrl != null
                              ? NetworkImage(story.authorAvatarUrl!)
                              : null,
                          child: story.authorAvatarUrl == null
                              ? const Icon(Icons.person_rounded, color: AppPalette.darkAccent)
                              : null,
                        ),
                      ),
                      const SizedBox(height: 6.0),
                      SizedBox(
                        width: 68,
                        child: Text(
                          story.authorName,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: AppPalette.primaryText,
                            letterSpacing: -0.2,
                          ),
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          itemCount: 5,
          itemBuilder: (context, index) => Padding(
            padding: const EdgeInsets.only(right: 14.0),
            child: CircleAvatar(
              radius: 30.0,
              backgroundColor: AppPalette.white.withValues(alpha: 0.6),
            ),
          ),
        ),
        error: (err, stack) => const SizedBox.shrink(),
      ),
    );
  }

  List<Color> _getStoryColors(StoryType type) {
    switch (type) {
      case StoryType.user:
        return const [AppPalette.warmAccent, Color(0xFFFFC107), AppPalette.primary];
      case StoryType.event:
        return const [AppPalette.primary, Color(0xFFFFC107), AppPalette.darkAccent];
      case StoryType.business:
        return const [AppPalette.darkAccent, AppPalette.warmAccent, AppPalette.primary];
    }
  }
}
