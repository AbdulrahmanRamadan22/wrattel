import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/networking/api_constants.dart';
import '../../../../../core/networking/api_result.dart';
import '../data/models/sessions_log_response.dart';
import '../data/models/unified_session.dart';
import '../data/repo/calls_repo.dart';
import 'calls_state.dart';

class _SessionsTabBucket {
  final String apiType;
  final List<UnifiedSession> sessions = [];
  int totalSessions = 0;
  double averageRating = 0.0;
  int currentPage = 1;
  int totalPages = 1;
  bool hasMore = false;
  bool isLoadingMore = false;
  bool isFetching = false;
  bool isLoaded = false;
  int requestId = 0;

  _SessionsTabBucket(this.apiType);

  SessionsTabSnapshot toSnapshot() {
    return SessionsTabSnapshot(
      sessions: List<UnifiedSession>.unmodifiable(sessions),
      totalSessions: totalSessions,
      averageRating: averageRating,
      hasMore: hasMore,
      isLoadingMore: isLoadingMore,
      isLoaded: isLoaded,
    );
  }
}

class CallsCubit extends Cubit<CallsState> {
  final CallsRepo _callsRepo;

  CallsCubit(this._callsRepo) : super(const CallsInitial());

  static const int _perPage = 15;

  final Map<int, _SessionsTabBucket> _buckets = {
    0: _SessionsTabBucket('all'),
    1: _SessionsTabBucket('booked'),
    2: _SessionsTabBucket('private'),
  };

  int _activeTabIndex = 0;
  int _errorCounter = 0;

  /// Kept for backwards compatibility with `LayoutScreen._loadDataForTab`.
  List<UnifiedSession> get allSessions => _buckets[0]!.sessions;

  SessionsTabSnapshot snapshotForTab(int tabIndex) =>
      (_buckets[tabIndex] ?? _buckets[0]!).toSnapshot();

  void setActiveTab(int index) {
    if (_activeTabIndex == index) return;
    _activeTabIndex = index;
    final bucket = _buckets[index] ?? _buckets[0]!;
    if (!bucket.isLoaded && !bucket.isFetching) {
      getCalls(isRefresh: true, tabIndex: index);
    }
  }

  Future<void> getCalls({
    bool isRefresh = false,
    int? tabIndex,
  }) async {
    final int targetTab = tabIndex ?? _activeTabIndex;
    final bucket = _buckets[targetTab] ?? _buckets[0]!;

    if (!isRefresh && (bucket.isLoaded || bucket.isFetching)) return;

    final int requestId = ++bucket.requestId;
    bucket.isFetching = true;
    bucket.isLoadingMore = false;

    final bool shouldShowLoading = bucket.sessions.isEmpty ||
        state is CallsInitial ||
        (state is CallsError && (state as CallsError).tabIndex == targetTab);

    if (shouldShowLoading && !isClosed) {
      emit(CallsLoading(tabIndex: targetTab));
    }

    try {
      final result = await _callsRepo.getSessionsLog(
        type: bucket.apiType,
        page: 1,
        perPage: _perPage,
      );

      if (isClosed || requestId != bucket.requestId) return;

      switch (result) {
        case Success(data: final response):
          final data = response.data;
          final items = data?.sessions ?? const <SessionLogItem>[];
          final mapped = items.map(_mapSession).toList();

          bucket.isLoaded = true;
          bucket.sessions
            ..clear()
            ..addAll(mapped);

          bucket.totalSessions = data?.summary?.totalSessions ??
              (data?.pagination?.total ?? mapped.length);
          bucket.averageRating = data?.summary?.averageRating ?? 0.0;

          final pagination = data?.pagination;
          bucket.currentPage = pagination?.currentPage ?? 1;
          bucket.totalPages = pagination?.totalPages ?? 1;
          bucket.hasMore = _computeHasMore(
            itemsCount: items.length,
            pagination: pagination,
          );

          _emitSuccess();
        case Failure(error: final error):
          if (bucket.sessions.isEmpty) {
            emit(CallsError(error, tabIndex: targetTab));
          } else {
            _emitSuccess(
              loadMoreError: error.getErrorMessage(),
              loadMoreErrorId: ++_errorCounter,
            );
          }
      }
    } finally {
      if (requestId == bucket.requestId) {
        bucket.isFetching = false;
      }
    }
  }

  Future<void> loadMore({int? tabIndex}) async {
    final int targetTab = tabIndex ?? _activeTabIndex;
    final bucket = _buckets[targetTab] ?? _buckets[0]!;

    if (bucket.isLoadingMore || bucket.isFetching || !bucket.hasMore) return;

    final int requestId = bucket.requestId;
    bucket.isLoadingMore = true;
    _emitSuccess();

    try {
      final result = await _callsRepo.getSessionsLog(
        type: bucket.apiType,
        page: bucket.currentPage + 1,
        perPage: _perPage,
      );

      if (isClosed || requestId != bucket.requestId) return;
      bucket.isLoadingMore = false;

      switch (result) {
        case Success(data: final response):
          final data = response.data;
          final items = data?.sessions ?? const <SessionLogItem>[];
          final mapped = items.map(_mapSession).toList();

          final existingIds = bucket.sessions.map((s) => s.id).toSet();
          for (final item in mapped) {
            if (!existingIds.contains(item.id)) {
              bucket.sessions.add(item);
              existingIds.add(item.id);
            }
          }

          if (data?.summary != null) {
            bucket.totalSessions = data!.summary!.totalSessions;
            bucket.averageRating = data.summary!.averageRating;
          }

          final pagination = data?.pagination;
          if (pagination != null) {
            bucket.currentPage = pagination.currentPage;
            bucket.totalPages = pagination.totalPages;
          } else if (items.isNotEmpty) {
            bucket.currentPage++;
          }
          bucket.hasMore = _computeHasMore(
            itemsCount: items.length,
            pagination: pagination,
          );

          _emitSuccess();
        case Failure(error: final error):
          _emitSuccess(
            loadMoreError: error.getErrorMessage(),
            loadMoreErrorId: ++_errorCounter,
          );
      }
    } finally {
      if (requestId == bucket.requestId) {
        bucket.isLoadingMore = false;
      }
    }
  }

  void _emitSuccess({
    String? loadMoreError,
    int loadMoreErrorId = 0,
  }) {
    emit(
      CallsSuccess(
        tabs: {
          for (final entry in _buckets.entries)
            entry.key: entry.value.toSnapshot(),
        },
        loadMoreError: loadMoreError,
        loadMoreErrorId: loadMoreErrorId,
      ),
    );
  }

  bool _computeHasMore({
    required int itemsCount,
    required SessionsLogPagination? pagination,
  }) {
    if (itemsCount == 0 || pagination == null) return false;
    if (pagination.nextPageUrl != null &&
        pagination.nextPageUrl!.trim().isNotEmpty) {
      return true;
    }
    return pagination.currentPage < pagination.totalPages;
  }

  UnifiedSession _mapSession(SessionLogItem item) {
    final normalizedType = item.type?.trim().toLowerCase() ?? 'private';
    final sessionType = switch (normalizedType) {
      'booked' => SessionType.booked,
      'maqra' => SessionType.maqra,
      _ => SessionType.private,
    };

    final defaultTitle = switch (sessionType) {
      SessionType.booked => 'حجز موعد',
      SessionType.maqra => 'مقرأة جماعية',
      SessionType.private => 'مكالمة',
    };

    final rawDate = item.date?.trim();
    final int? validRating =
        (item.ratingStars != null && item.ratingStars! > 0)
            ? item.ratingStars
            : null;
    final bool isRated = item.isRated && validRating != null;

    return UnifiedSession(
      id: '${normalizedType}_${item.id ?? rawDate ?? ''}_${item.teacherName ?? ''}',
      rawId: item.id,
      title: (item.title != null && item.title!.trim().isNotEmpty)
          ? item.title!.trim()
          : defaultTitle,
      teacherName: item.teacherName,
      teacherPhoto: _normalizeUrl(item.teacherPhoto),
      date: (rawDate != null && rawDate.isNotEmpty) ? rawDate : null,
      parsedDate: _parseDate(rawDate),
      duration: item.durationMinutes,
      recordingUrl: _normalizeUrl(item.recordingUrl),
      type: sessionType,
      isRated: isRated,
      rating: validRating,
      status: item.status,
      isReported: item.isReported,
    );
  }

  String? _normalizeUrl(String? url) {
    if (url == null) return null;
    final trimmed = url.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return '${ApiConstant.storageBaseUrl}$trimmed';
  }

  DateTime? _parseDate(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    return DateTime.tryParse(trimmed) ??
        DateTime.tryParse(trimmed.replaceAll('/', '-'));
  }
}
