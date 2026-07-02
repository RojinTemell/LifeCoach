sealed class AnalyticsEvent {
  const AnalyticsEvent();
  String get name;
  Map<String, Object?> get parameters;
}

final class RecommendationShownEvent extends AnalyticsEvent {
  const RecommendationShownEvent({required this.type});
  final String type;

  @override
  String get name => 'recommendation_shown';
  @override
  Map<String, Object?> get parameters => {'type': type};
}

final class RecommendationFeedbackEvent extends AnalyticsEvent {
  const RecommendationFeedbackEvent({
    required this.type,
    required this.feedback,
  });
  final String type;
  final String feedback;

  @override
  String get name => 'recommendation_feedback';
  @override
  Map<String, Object?> get parameters => {'type': type, 'feedback': feedback};
}
