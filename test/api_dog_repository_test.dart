import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kennel_club/core/api_client.dart';
import 'package:kennel_club/core/api_exceptions.dart';
import 'package:kennel_club/models/dog.dart';
import 'package:kennel_club/models/queries.dart';
import 'package:kennel_club/repositories/api_dog_repository.dart';

Dio _dioWithAdapter(HttpClientAdapter adapter) {
  final dio = buildDio();
  dio.httpClientAdapter = adapter;
  return dio;
}

Dog _dogStub() => Dog(
      id: 0,
      name: 'Тест',
      breedId: 1,
      birthDate: DateTime(2022, 1, 1),
      ownerId: 1,
    );

void main() {
  test('find разбирает успешный ответ', () async {
    final dio = _dioWithAdapter(_FakeAdapter(
      status: 200,
      body: {
        'items': [
          {
            'id': 1,
            'name': 'Рекс',
            'breedId': 1,
            'birthDate': '2020-03-12T00:00:00.000Z',
            'ownerId': 1,
            'notes': null,
          }
        ],
        'page': 1,
        'size': 10,
        'total': 1,
      },
    ));
    final repo = ApiDogRepository(dio);
    final result = await repo.find(const DogQuery());
    expect(result.total, 1);
    expect(result.items.first.name, 'Рекс');
  });

  test('422 превращается в ValidationException', () async {
    final dio = _dioWithAdapter(_FakeAdapter(
      status: 422,
      body: {
        'message': 'Ошибка валидации',
        'errors': {'name': 'Уже есть'},
      },
    ));
    final repo = ApiDogRepository(dio);
    expect(
      () => repo.create(_dogStub()),
      throwsA(isA<ValidationException>()
          .having((e) => e.errors['name'], 'errors', 'Уже есть')),
    );
  });

  test('404 превращается в NotFoundException', () async {
    final dio = _dioWithAdapter(_FakeAdapter(
      status: 404,
      body: {'message': 'Не найдено'},
    ));
    final repo = ApiDogRepository(dio);
    expect(
      () => repo.findById(999),
      throwsA(isA<NotFoundException>()),
    );
  });

  test('500 превращается в ServerException', () async {
    final dio = _dioWithAdapter(_FakeAdapter(
      status: 500,
      body: {'message': 'Внутренняя ошибка'},
    ));
    final repo = ApiDogRepository(dio);
    expect(
      () => repo.find(const DogQuery()),
      throwsA(isA<ServerException>()),
    );
  });

  test('сетевой сбой превращается в NetworkException', () async {
    final dio = _dioWithAdapter(_ThrowingAdapter());
    final repo = ApiDogRepository(dio);
    expect(
      () => repo.find(const DogQuery()),
      throwsA(isA<NetworkException>()),
    );
  });
}

class _FakeAdapter implements HttpClientAdapter {
  final int status;
  final Map<String, dynamic> body;
  _FakeAdapter({required this.status, required this.body});

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _ThrowingAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    throw DioException(
      requestOptions: options,
      type: DioExceptionType.connectionError,
    );
  }

  @override
  void close({bool force = false}) {}
}