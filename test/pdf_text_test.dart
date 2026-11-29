import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_text/pdf_text.dart';

void main() {
  const MethodChannel channel = MethodChannel('pdf_text');
  final List<MethodCall> calls = <MethodCall>[];

  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      calls.add(methodCall);
      final args = methodCall.arguments as Map;
      switch (methodCall.method) {
        case 'initDoc':
          if (args['password'] == 'wrong') {
            throw PlatformException(code: 'INVALID_PASSWORD');
          }
          return {
            'length': 3,
            'info': {
              'author': 'Alice; Bob & Carol',
              'creationDate': '2024-05-01T10:20:30Z',
              'modificationDate': null,
              'creator': 'Creator',
              'producer': 'Producer',
              'keywords': ['a', 'b'],
              'title': 'Title',
              'subject': 'Subject',
            },
          };
        case 'getDocPageText':
          return 'page ${args['number']} ';
        case 'getDocText':
          return [
            for (final n in args['missingPagesNumbers'] as List) 'page $n ',
          ];
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('fromPath reads page count and document info', () async {
    final doc = await PDFDoc.fromPath('/tmp/doc.pdf', password: 'secret');

    expect(doc.length, 3);
    expect(doc.pages.map((p) => p.number), [1, 2, 3]);
    expect(doc.info.title, 'Title');
    expect(doc.info.authors, ['Alice', 'Bob', 'Carol']);
    expect(doc.info.creationDate, DateTime.utc(2024, 5, 1, 10, 20, 30).toLocal());
    expect(doc.info.creationDate!.isUtc, isFalse);
    expect(doc.info.modificationDate, isNull);
    expect(doc.info.keywords, ['a', 'b']);
    expect(calls.single.arguments,
        {'path': '/tmp/doc.pdf', 'password': 'secret'});
  });

  test('fromFile propagates platform errors', () async {
    expect(PDFDoc.fromFile(File('/tmp/doc.pdf'), password: 'wrong'),
        throwsA(isA<PlatformException>()));
  });

  test('text only fetches pages that were not loaded yet', () async {
    final doc = await PDFDoc.fromPath('/tmp/doc.pdf');

    expect(await doc.pageAt(2).text, 'page 2 ');
    expect(await doc.text, 'page 1 page 2 page 3 ');

    final getDocText = calls.singleWhere((c) => c.method == 'getDocText');
    expect((getDocText.arguments as Map)['missingPagesNumbers'], [1, 3]);

    // Everything is cached now, so no further platform calls are made.
    final callCount = calls.length;
    expect(await doc.text, 'page 1 page 2 page 3 ');
    expect(calls.length, callCount);
  });
}
