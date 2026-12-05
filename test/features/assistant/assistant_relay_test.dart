import 'dart:async';
import 'dart:convert';

import 'package:bershama_mobile/features/assistant/assistant_relay.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const endpoint = 'https://relay.example/v1/assistant';

void main() {
  test(
    'an opted-in request sends the exact schema and returns plain text',
    () async {
      final relay = AssistantRelay(
        endpoint,
        client: MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.toString(), endpoint);
          expect(request.followRedirects, isFalse);
          expect(request.headers['authorization'], 'Bearer relay-test-token');
          expect(request.headers['content-type'], 'application/json');
          expect(jsonDecode(request.body), {
            'question': 'أين الطلب؟',
            'locale': 'ar',
          });
          return http.Response.bytes(
            utf8.encode(
              '{"answer":"اطّلع [هنا](/checkout).","route":"/checkout"}',
            ),
            200,
          );
        }),
      );
      addTearDown(relay.close);
      expect(
        await relay.ask(
          'أين الطلب؟',
          locale: 'ar',
          optedIn: true,
          token: 'relay-test-token',
        ),
        'اطّلع [هنا](/checkout).',
      );
    },
  );

  test('offline, missing auth, invalid endpoint and unsuitable input make no calls', () async {
    final client = MockClient((_) async => fail('Network must not be called'));
    for (final url in [
      '',
      'http://relay.example/v1/assistant',
      'https://@relay.example/v1/assistant',
      'https://me@relay.example/v1/assistant',
      '$endpoint?',
      '$endpoint#',
      '$endpoint?key=1',
      '$endpoint#one',
      'https://relay.example/another-path',
    ]) {
      final relay = AssistantRelay(url, client: client);
      expect(relay.isConfigured, isFalse, reason: url);
      expect(
        await relay.ask('Hello', locale: 'en', optedIn: true, token: 'token'),
        isNull,
      );
    }
    final relay = AssistantRelay(endpoint, client: client);
    addTearDown(relay.close);
    expect(
      await relay.ask('Hello', locale: 'en', optedIn: false, token: 'token'),
      isNull,
    );
    expect(
      await relay.ask('Hello', locale: 'en', optedIn: true, token: ''),
      isNull,
    );
    expect(
      await relay.ask(
        'Hello',
        locale: 'en',
        optedIn: true,
        token: 'bad\nvalue',
      ),
      isNull,
    );
    expect(
      await relay.ask('Hello', locale: 'fr', optedIn: true, token: 'token'),
      isNull,
    );
    expect(
      await relay.ask('😀' * 501, locale: 'en', optedIn: true, token: 'token'),
      isNull,
    );
  });

  test(
    'rejects auth errors, redirects, malformed and oversized responses',
    () async {
      for (final response in [
        http.Response(
          '{"answer":"redirect"}',
          302,
          headers: {'location': 'https://other.example/'},
        ),
        http.Response('{"answer":"unauthorized"}', 401),
        http.Response('not JSON', 200),
        http.Response('{"answer":[]}', 200),
        http.Response('{"answer":"   "}', 200),
        http.Response.bytes([255], 200),
        http.Response('{"answer":"${'a' * 40000}"}', 200),
      ]) {
        final relay = AssistantRelay(
          endpoint,
          client: MockClient((_) async => response),
        );
        addTearDown(relay.close);
        expect(
          await relay.ask('Hello', locale: 'en', optedIn: true, token: 'token'),
          isNull,
        );
      }
    },
  );

  test('total timeout covers a stalled response body', () async {
    final body = StreamController<List<int>>();
    final relay = AssistantRelay(
      endpoint,
      timeout: const Duration(milliseconds: 30),
      client: MockClient.streaming(
        (_, _) async => http.StreamedResponse(body.stream, 200),
      ),
    );
    addTearDown(relay.close);
    addTearDown(body.close);
    expect(
      await relay.ask('Hello', locale: 'en', optedIn: true, token: 'token'),
      isNull,
    );
    expect(body.hasListener, isFalse);
  });

  test('close cancels a pending reply and prevents more sends', () async {
    final relay = AssistantRelay(
      endpoint,
      client: MockClient((_) => Completer<http.Response>().future),
    );
    final reply = relay.ask(
      'Hello',
      locale: 'en',
      optedIn: true,
      token: 'token',
    );
    relay.close();
    expect(await reply, isNull);
    expect(
      await relay.ask('Hello', locale: 'en', optedIn: true, token: 'token'),
      isNull,
    );
  });
}
