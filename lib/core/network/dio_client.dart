import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

Dio createAppDio() {
  return Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 15),
      headers: kIsWeb
          ? const <String, dynamic>{}
          : const <String, dynamic>{
              'User-Agent':
                  'GapLingo/1.0 (https://github.com/AntoninSlejska/gaplingo)',
            },
    ),
  );
}

final dioProvider = Provider<Dio>((ref) {
  final dio = createAppDio();
  ref.onDispose(dio.close);
  return dio;
});
