import 'package:firebase_analytics/firebase_analytics.dart';

abstract class AnalyticsService {
  Future<void> logJobViewed(String jobId);
  Future<void> logJobApplied(String jobId);
  Future<void> logSearch(String query);
}

class FirebaseAnalyticsService implements AnalyticsService {
  final FirebaseAnalytics _analytics;
  FirebaseAnalyticsService(this._analytics);

  @override
  Future<void> logJobViewed(String jobId) =>
      _analytics.logEvent(name: 'job_viewed', parameters: {'job_id': jobId});

  @override
  Future<void> logJobApplied(String jobId) => _analytics.logEvent(
        name: 'job_applied',
        parameters: {'job_id': jobId},
      );

  @override
  Future<void> logSearch(String query) =>
      _analytics.logSearch(searchTerm: query);
}
