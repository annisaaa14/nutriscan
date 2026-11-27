import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nutriscan/core/constants/api_constants.dart';

/// Shared Dio instance. Not used by any screen yet; it is ready for the
/// Laravel REST API in a later stage (interceptors, auth token, etc.).
final dioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      headers: const {'Accept': 'application/json'},
    ),
  );
});