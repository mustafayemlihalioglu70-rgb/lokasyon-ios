import 'package:flutter/material.dart';

class FeedCaption extends StatefulWidget {
  final String authorName;
  final String caption;

  const FeedCaption({
    super.key,
    required this.authorName,
    required this.caption,
  });

  @override
  State<FeedCaption> createState() => _FeedCaptionState();
}

class _FeedCaptionState extends State<FeedCaption> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final canExpand = widget.caption.length > 80;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  style: Theme.of(context).textTheme.bodyMedium,
                  children: [
                    TextSpan(
                      text: '${widget.authorName} ',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text: _isExpanded || !canExpand
                          ? widget.caption
                          : '${widget.caption.substring(0, 80)}...',
                    ),
                  ],
                ),
                textAlign: TextAlign.start,
              ),
              if (canExpand && !_isExpanded)
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isExpanded = true;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      'Devamını gör',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13.0,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
