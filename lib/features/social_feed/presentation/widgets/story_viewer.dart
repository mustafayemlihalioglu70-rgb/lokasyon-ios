import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../domain/entities/story.dart';

class StoryViewer extends StatefulWidget {
  final List<Story> stories;
  final int initialStoryIndex;

  const StoryViewer({
    super.key,
    required this.stories,
    required this.initialStoryIndex,
  });

  @override
  State<StoryViewer> createState() => _StoryViewerState();
}

class _StoryViewerState extends State<StoryViewer> with SingleTickerProviderStateMixin {
  late int _storyIndex;
  late int _mediaIndex;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _storyIndex = widget.initialStoryIndex;
    _mediaIndex = 0;

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );

    _animationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _nextMedia();
      }
    });

    _startStory();
  }

  void _startStory() {
    _animationController.reset();
    _animationController.forward();
  }

  void _nextMedia() {
    final currentStory = widget.stories[_storyIndex];
    if (_mediaIndex < currentStory.mediaUrls.length - 1) {
      setState(() {
        _mediaIndex++;
      });
      _startStory();
    } else {
      if (_storyIndex < widget.stories.length - 1) {
        setState(() {
          _storyIndex++;
          _mediaIndex = 0;
        });
        _startStory();
      } else {
        Navigator.of(context).pop();
      }
    }
  }

  void _prevMedia() {
    if (_mediaIndex > 0) {
      setState(() {
        _mediaIndex--;
      });
      _startStory();
    } else {
      if (_storyIndex > 0) {
        setState(() {
          _storyIndex--;
          _mediaIndex = widget.stories[_storyIndex].mediaUrls.length - 1;
        });
        _startStory();
      } else {
        _startStory();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.stories.isEmpty || _storyIndex >= widget.stories.length) {
      return const SizedBox.shrink();
    }

    final story = widget.stories[_storyIndex];
    final mediaUrl = story.mediaUrls[_mediaIndex];

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          GestureDetector(
            onTapDown: (_) => _animationController.stop(),
            onTapUp: (_) => _animationController.forward(),
            onTapCancel: () => _animationController.forward(),
            onLongPressStart: (_) => _animationController.stop(),
            onLongPressEnd: (_) => _animationController.forward(),
            child: InteractiveViewer(
              child: Center(
                child: CachedNetworkImage(
                  imageUrl: mediaUrl,
                  fit: BoxFit.contain,
                  placeholder: (context, url) => const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                  errorWidget: (context, url, error) => const Center(
                    child: Icon(Icons.broken_image, color: Colors.grey, size: 50),
                  ),
                ),
              ),
            ),
          ),

          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: _prevMedia,
                  child: const SizedBox.expand(),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: _nextMedia,
                  child: const SizedBox.expand(),
                ),
              ),
            ],
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: List.generate(
                      story.mediaUrls.length,
                      (index) => Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2.0),
                          child: Stack(
                            children: [
                              Container(
                                height: 3.0,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.35),
                                  borderRadius: BorderRadius.circular(1.5),
                                ),
                              ),
                              if (index < _mediaIndex)
                                Container(
                                  height: 3.0,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(1.5),
                                  ),
                                )
                              else if (index == _mediaIndex)
                                AnimatedBuilder(
                                  animation: _animationController,
                                  builder: (context, child) {
                                    return FractionallySizedBox(
                                      alignment: Alignment.centerLeft,
                                      widthFactor: _animationController.value,
                                      child: Container(
                                        height: 3.0,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(1.5),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12.0),
                  
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 18.0,
                        backgroundImage: story.authorAvatarUrl != null
                            ? NetworkImage(story.authorAvatarUrl!)
                            : null,
                        child: story.authorAvatarUrl == null
                            ? const Icon(Icons.person)
                            : null,
                      ),
                      const SizedBox(width: 8.0),
                      Text(
                        story.authorName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14.0,
                          shadows: [Shadow(blurRadius: 4.0, color: Colors.black54)],
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
