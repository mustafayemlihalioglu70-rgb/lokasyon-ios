enum MemoryReportReason {
  inappropriateContent,
  wrongLocation,
  spam,
  copyrightViolation,
  other;

  String get value => name;

  static MemoryReportReason fromString(String val) {
    return MemoryReportReason.values.firstWhere(
      (e) => e.name == val,
      orElse: () => MemoryReportReason.other,
    );
  }

  String get localizedName {
    switch (this) {
      case MemoryReportReason.inappropriateContent:
        return 'Uygunsuz İçerik';
      case MemoryReportReason.wrongLocation:
        return 'Hatalı Konum';
      case MemoryReportReason.spam:
        return 'Spam';
      case MemoryReportReason.copyrightViolation:
        return 'Telif Hakkı İhlali';
      case MemoryReportReason.other:
        return 'Diğer';
    }
  }
}
