import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:wrattel/features/quran_reader/data/models/quran_data.dart';
import '../../../../core/cache/shared_pref.dart';

class QuranRepository {
  final Dio _dio = Dio();

  static const String _indexUrl = 'https://wartil.com/quran/quran_data.json';
  static const String _versionUrl = 'https://wartil.com/quran/version.json';
  static const String _cacheKey = 'quran_metadata_cache_v1';
  static const String _lastPageKey = 'quran_last_read_page';

  Future<QuranRemoteModel?> getQuranMetadata() async {
    try {
      // 1. Cache
      final cachedData = SharedPrefHelper.getData(key: _cacheKey);
      if (cachedData != null) {
        final model = QuranRemoteModel.fromJson(jsonDecode(cachedData));
        _checkForUpdates(model.version);
        return model;
      }

      // 2. Assets
      try {
        final assetData = await rootBundle.loadString('assets/data/quran_data.json');
        final model = QuranRemoteModel.fromJson(jsonDecode(assetData));
        _checkForUpdates(model.version);
        return model;
      } catch (_) {}

      // 3. Remote
      final response = await _dio.get(_indexUrl);
      if (response.statusCode == 200) {
        await SharedPrefHelper.saveData(key: _cacheKey, value: jsonEncode(response.data));
        return QuranRemoteModel.fromJson(response.data);
      }
    } catch (e) {
      print('QuranRepository error: $e');
    }
    return null;
  }

  void _checkForUpdates(String currentVersion) async {
    try {
      final response = await _dio.get(_versionUrl);
      if (response.statusCode == 200) {
        final serverVersion = response.data['version'] ?? '1.0.0';
        if (serverVersion != currentVersion) {
          final indexRes = await _dio.get(_indexUrl);
          if (indexRes.statusCode == 200) {
            await SharedPrefHelper.saveData(key: _cacheKey, value: jsonEncode(indexRes.data));
          }
        }
      }
    } catch (_) {}
  }

  String getPageImageUrl(QuranRemoteModel metadata, int page) {
    final pageStr = page.toString().padLeft(3, '0');
    return '${metadata.cdn.baseUrl}/${metadata.cdn.imagePath}/$pageStr.${metadata.cdn.imageFormat}';
  }

  Future<void> saveLastReadPage(int page) async {
    await SharedPrefHelper.saveData(key: _lastPageKey, value: page);
  }

  int getLastReadPage() => SharedPrefHelper.getData(key: _lastPageKey) ?? 1;
}