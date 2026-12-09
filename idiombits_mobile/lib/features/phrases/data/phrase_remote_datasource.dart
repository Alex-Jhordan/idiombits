import 'package:dio/dio.dart';

import '../../../core/config/app_env.dart';

class PhraseRemoteDatasource {
  PhraseRemoteDatasource({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: '${AppEnv.apiBaseUrl.replaceFirst(RegExp(r'/+$'), '')}/',
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
              sendTimeout: const Duration(seconds: 10),
            ),
          );

  final Dio _dio;

  Future<String> fetchIdiomaticEnglish(String spanishPhrase) async {
    final response = await _dio.post<Map<String, dynamic>>(
      'idiomize',
      data: {'spanish_phrase': spanishPhrase},
    );
    final englishPhrase = response.data?['english_phrase'];

    if (englishPhrase is! String || englishPhrase.trim().isEmpty) {
      throw const FormatException(
        'The translation service returned an invalid english_phrase.',
      );
    }

    return englishPhrase.trim();
  }
}
