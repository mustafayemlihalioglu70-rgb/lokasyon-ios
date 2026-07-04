enum AttachmentType { image, video, audio }

class FeedAttachment {
  final String url;
  final AttachmentType type;

  const FeedAttachment({
    required this.url,
    required this.type,
  });

  Map<String, dynamic> toJson() => {
        'url': url,
        'type': type.name,
      };

  factory FeedAttachment.fromJson(Map<String, dynamic> json) {
    return FeedAttachment(
      url: json['url'] as String,
      type: AttachmentType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => AttachmentType.image,
      ),
    );
  }
}
