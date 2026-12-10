import 'dart:convert';

import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../models/models.dart';
import '../network/api_client.dart';

class PlatformRepository {
  PlatformRepository({String? baseUrl})
      : api = ApiClient(baseUrl: baseUrl ?? AppConfig.defaultApiBaseUrl);

  final ApiClient api;

  final Map<String, CollectionMeta> _metaCache = {};
  List<ModuleScreen>? _screenCache;

  String get baseUrl => api.baseUrl;

  void setBaseUrl(String value) => api.setBaseUrl(value);

  /// Reads the public tunnel discovery file. Returns null when offline.
  /// GitHub's Contents API is tried first because raw.githubusercontent can be
  /// cached for several minutes after the watchdog pushes a new URL.
  Future<String?> discoverBaseUrl() async {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 6),
        receiveTimeout: const Duration(seconds: 6),
        headers: {'User-Agent': 'thought-leadership-mobile'},
      ),
    );

    Future<String?> fromApi() async {
      try {
        final response = await dio.get(
          AppConfig.tunnelDiscoveryApi,
          options: Options(headers: {'Accept': 'application/vnd.github.raw'}),
        );
        final parsed = _parseDiscovery(response.data, base64Encoded: false);
        if (parsed != null) return parsed;
      } catch (_) {}
      return null;
    }

    Future<String?> fromRaw() async {
      try {
        final response = await dio.get(AppConfig.tunnelDiscoveryUrl);
        return _parseDiscovery(response.data, base64Encoded: true);
      } catch (_) {}
      return null;
    }

    return await fromApi() ?? await fromRaw();
  }

  String? _parseDiscovery(dynamic data, {required bool base64Encoded}) {
    try {
      if (data is Map) {
        if (data['base_url'] != null) {
          final value = normalizeBaseUrl(data['base_url'].toString());
          if (value.isNotEmpty) return value;
        }
        final content = data['content'];
        if (content is String && content.isNotEmpty) {
          final decoded = utf8.decode(base64Decode(content.replaceAll('\n', '')));
          final map = jsonDecode(decoded.replaceFirst(RegExp(r'^\uFEFF'), ''));
          if (map is Map && map['base_url'] != null) {
            final value = normalizeBaseUrl(map['base_url'].toString());
            if (value.isNotEmpty) return value;
          }
        }
        return null;
      }
      if (data is String) {
        final map = jsonDecode(data.replaceFirst(RegExp(r'^\uFEFF'), ''));
        if (map is Map && map['base_url'] != null) {
          final value = normalizeBaseUrl(map['base_url'].toString());
          if (value.isNotEmpty) return value;
        }
      }
    } catch (_) {
      // Malformed discovery payload — try the next source.
    }
    return null;
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final data = await api.post('/api/auth/login', data: {
      'email': email.trim(),
      'password': password,
    });
    final map = Map<String, dynamic>.from(data as Map);
    api.setToken(map['token']?.toString());
    return map;
  }

  Future<UserModel> me() async {
    final data = await api.get('/api/auth/me');
    return UserModel.fromJson(Map<String, dynamic>.from((data as Map)['user'] as Map));
  }

  Future<UserModel> updateMe(Map<String, dynamic> patch) async {
    final data = await api.patch('/api/auth/me', data: patch);
    return UserModel.fromJson(Map<String, dynamic>.from((data as Map)['user'] as Map));
  }

  Future<List<ModuleScreen>> screens({bool force = false}) async {
    if (!force && _screenCache != null) return _screenCache!;
    final data = await api.get('/api/meta/screens');
    final list = ((data as Map)['screens'] as List? ?? [])
        .whereType<Map>()
        .map((e) => ModuleScreen.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    _screenCache = list;
    return list;
  }

  Future<CollectionMeta> collectionMeta(String key, {bool force = false}) async {
    if (!force && _metaCache.containsKey(key)) return _metaCache[key]!;
    final data = await api.get('/api/meta/collections/$key');
    final meta = CollectionMeta.fromJson(
      Map<String, dynamic>.from((data as Map)['collection'] as Map),
    );
    _metaCache[key] = meta;
    return meta;
  }

  Future<PagedRecords> records(
    String collection, {
    String q = '',
    Map<String, String> filters = const {},
    String sort = 'updated',
    int limit = 30,
    int offset = 0,
  }) async {
    final query = <String, dynamic>{
      'q': q,
      'limit': limit,
      'offset': offset,
      'sort': sort,
      ...filters,
    };
    final data = await api.get('/api/records/$collection', query: query);
    return PagedRecords.fromJson(collection, Map<String, dynamic>.from(data as Map));
  }

  Future<RecordModel> record(String collection, String id) async {
    final data = await api.get('/api/records/$collection/$id');
    return RecordModel.fromJson(
      collection,
      Map<String, dynamic>.from((data as Map)['record'] as Map),
    );
  }

  Future<List<Map<String, dynamic>>> detail(String collection, String id) async {
    final data = await api.get('/api/records/$collection/$id');
    final map = Map<String, dynamic>.from(data as Map);
    final related = (map['related'] as List? ?? [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    return related;
  }

  Future<List<Map<String, dynamic>>> related(String collection, String id) async {
    final data = await api.get('/api/records/$collection/$id/related');
    return ((data as Map)['related'] as List? ?? [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<Map<String, dynamic>> activity(String collection, String id) async {
    final data = await api.get('/api/records/$collection/$id/activity');
    return Map<String, dynamic>.from(data as Map);
  }

  Future<RecordModel> create(String collection, Map<String, dynamic> data) async {
    final response = await api.post('/api/records/$collection', data: data);
    return RecordModel.fromJson(
      collection,
      Map<String, dynamic>.from((response as Map)['record'] as Map),
    );
  }

  Future<RecordModel> update(String collection, String id, Map<String, dynamic> data) async {
    final response = await api.patch('/api/records/$collection/$id', data: data);
    return RecordModel.fromJson(
      collection,
      Map<String, dynamic>.from((response as Map)['record'] as Map),
    );
  }

  Future<void> delete(String collection, String id) async {
    await api.delete('/api/records/$collection/$id');
  }

  Future<RecordModel> transition(String collection, String id, String stage) async {
    final response = await api.post(
      '/api/records/$collection/$id/transition',
      data: {'stage': stage},
    );
    return RecordModel.fromJson(
      collection,
      Map<String, dynamic>.from((response as Map)['record'] as Map),
    );
  }

  Future<void> comment(String collection, String id, String text) async {
    await api.post('/api/records/$collection/$id/comments', data: {'text': text});
  }

  Future<Map<String, dynamic>> home() async {
    final data = await api.get('/api/home');
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> insights() async {
    final data = await api.get('/api/insights');
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> workspace() async {
    final data = await api.get('/api/workspace');
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> notifications() async {
    final data = await api.get('/api/notifications');
    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> markNotificationRead(String id) async {
    await api.post('/api/notifications/$id/read');
  }

  Future<void> markAllNotificationsRead() async {
    await api.post('/api/notifications/read-all');
  }

  Future<Map<String, dynamic>> search(String q) async {
    final data = await api.get('/api/search', query: {'q': q});
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> ask(String question) async {
    final data = await api.post('/api/ask', data: {'question': question});
    return Map<String, dynamic>.from(data as Map);
  }

  Future<CoachResult> coach(String input) async {
    final data = await api.post('/api/ai/coach', data: {'input': input});
    return CoachResult.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<SimilarResult> similar(String ideaId) async {
    final data = await api.get('/api/ideas/$ideaId/similar');
    return SimilarResult.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<void> similarityDecision(
    String ideaId, {
    required String targetId,
    required String decision,
    int score = 0,
    String? reason,
  }) async {
    await api.post('/api/ideas/$ideaId/similarity-decision', data: {
      'target_id': targetId,
      'decision': decision,
      'score': score,
      'reason': reason,
    });
  }

  Future<List<UserModel>> demoUsers() async {
    final data = await api.get('/api/auth/demo-users');
    return ((data as Map)['users'] as List? ?? [])
        .whereType<Map>()
        .map((e) => UserModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> resetDemo() async {
    await api.post('/api/admin/reset');
  }
}
