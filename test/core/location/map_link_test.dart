import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/location/map_link.dart';
import 'package:mocktail/mocktail.dart';

class MockDio extends Mock implements Dio {}

Response<void> redirect(String to) => Response<void>(
  requestOptions: RequestOptions(),
  statusCode: 302,
  headers: Headers.fromMap({
    'location': [to],
  }),
);

void main() {
  test('reads full Google Maps links and a bare point', () {
    expect(MapLink.parse('https://maps.google.com/?q=29.8414,31.3008'), (
      29.8414,
      31.3008,
    ));
    expect(
      MapLink.parse(
        'https://www.google.com/maps/place/X/@30.0444,31.2357,17z/data=!3d30.05!4d31.24',
      ),
      (30.05, 31.24),
    );
    expect(MapLink.parse('29.84، 31.30'), (29.84, 31.30));
    expect(MapLink.parse('ملعب حلوان'), isNull);
  });

  test('tells a pasted link from words to search for', () {
    expect(MapLink.looksLikeLink('https://maps.app.goo.gl/abc'), isTrue);
    expect(MapLink.looksLikeLink('29.84, 31.30'), isTrue);
    expect(MapLink.looksLikeLink('مركز شباب حلوان'), isFalse);
  });

  test('follows a WhatsApp short link to the point and place name', () async {
    final dio = MockDio();
    when(() => dio.head<void>('https://maps.app.goo.gl/AbC123')).thenAnswer(
      (_) async => redirect(
        'https://www.google.com/maps/place/%D9%85%D9%84%D8%B9%D8%A8+%D8%AD%D9%84%D9%88%D8%A7%D9%86/@29.84,31.30,17z/data=!3d29.8414!4d31.3008',
      ),
    );

    final found = await MapLink.resolve(
      'شوف المكان ده https://maps.app.goo.gl/AbC123',
      dio: dio,
    );

    expect(found!.point.latitude, 29.8414);
    expect(found.point.longitude, 31.3008);
    expect(found.placeName, 'ملعب حلوان');
  });

  test('a short link that leads nowhere gives nothing', () async {
    final dio = MockDio();
    when(
      () => dio.head<void>(any()),
    ).thenThrow(DioException(requestOptions: RequestOptions()));

    expect(
      await MapLink.resolve('https://maps.app.goo.gl/x', dio: dio),
      isNull,
    );
    expect(await MapLink.resolve('https://example.com/page'), isNull);
  });
}
