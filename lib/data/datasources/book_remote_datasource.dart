import 'package:dio/dio.dart';

import '../../domain/entities/book.dart';
import '../models/book_detail_model.dart';
import '../models/book_model.dart';

class BookRemoteDataSource {
  BookRemoteDataSource({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://openlibrary.org',
                connectTimeout: const Duration(seconds: 12),
                receiveTimeout: const Duration(seconds: 12),
                headers: const {'Accept': 'application/json'},
              ),
            );

  final Dio _dio;

  Future<List<BookModel>> fetchBooks({
    String query = 'flutter',
    int limit = 30,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        '/search.json',
        queryParameters: {
          'q': query,
          'limit': limit,
        },
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw Exception('Некорректный формат ответа от сервера.');
      }

      final docs = data['docs'];
      if (docs is! List) {
        return const [];
      }

      return docs
          .whereType<Map<String, dynamic>>()
          .map(BookModel.fromSearchJson)
          .where((book) => book.id.isNotEmpty)
          .toList();
    } on DioException catch (e) {
      throw Exception(_mapDioError(e));
    }
  }

  Future<BookDetailModel> fetchBookDetail(Book book) async {
    if (book.id.trim().isEmpty) {
      throw Exception('Не указан идентификатор книги.');
    }

    try {
      final response = await _dio.get<dynamic>(
        '/works/${book.id}.json',
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw Exception('Сервер вернул некорректный ответ.');
      }

      return BookDetailModel.fromJson(data, book);
    } on DioException catch (e) {
      throw Exception(_mapDioError(e));
    }
  }

  String _mapDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return 'Превышено время ожидания ответа от сервера.';
      case DioExceptionType.connectionError:
        return 'Нет подключения к интернету. Проверьте сеть и попробуйте снова.';
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        return 'Ошибка сервера${status != null ? ' ($status)' : ''}.';
      case DioExceptionType.cancel:
        return 'Запрос был отменён.';
      case DioExceptionType.badCertificate:
        return 'Ошибка проверки сертификата безопасности.';
      case DioExceptionType.unknown:
        return 'Не удалось загрузить данные. Попробуйте ещё раз.';
    }
  }
}
