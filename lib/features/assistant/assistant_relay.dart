import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// One sheet-scoped transport. It does not store the token or know about app
/// profiles, orders, routes or recommendations.
final class AssistantRelay {
  AssistantRelay(
    String endpoint, {
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  }) : _endpoint = _validateEndpoint(endpoint),
       // ignore: prefer_initializing_formals
       _client = client;

  static const maxQuestionCharacters = 500;
  static const _maxResponseBytes = 32 * 1024;
  static final _bearer = RegExp(r'^[A-Za-z0-9._~+/-]+=*$');
  static final _endpointShape = RegExp(r'^https://[^/?#@\s\\]+/v1/assistant$');
  final Uri? _endpoint;
  final Duration timeout;
  http.Client? _client;
  _RelayCall? _call;
  bool _closed = false;

  bool get isConfigured => _endpoint != null;

  static Uri? _validateEndpoint(String value) {
    final uri = Uri.tryParse(value);
    if (_endpointShape.firstMatch(value)?.end != value.length ||
        uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.authority.contains('@') ||
        uri.hasQuery ||
        uri.hasFragment ||
        uri.path != '/v1/assistant') {
      return null;
    }
    return uri;
  }

  Future<String?> ask(
    String question, {
    required String locale,
    required bool optedIn,
    required String token,
  }) async {
    final endpoint = _endpoint;
    final text = question.trim();
    if (_closed ||
        !optedIn ||
        endpoint == null ||
        token.length > 512 ||
        _bearer.firstMatch(token)?.end != token.length ||
        (locale != 'en' && locale != 'ar') ||
        text.isEmpty ||
        text.runes.length > maxQuestionCharacters) {
      return null;
    }
    cancel();
    final call = _call = _RelayCall();
    final timer = Timer(timeout, call.cancel);
    final request =
        http.AbortableRequest(
            'POST',
            endpoint,
            abortTrigger: call.aborted.future,
          )
          ..followRedirects = false
          ..headers.addAll({
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          })
          ..bodyBytes = utf8.encode(
            jsonEncode({'question': text, 'locale': locale}),
          );
    try {
      return await Future.any([
        _readAnswer(_client ??= http.Client(), request, call),
        call.aborted.future.then<String?>((_) => null),
      ]);
    } finally {
      timer.cancel();
      if (identical(_call, call)) _call = null;
    }
  }

  Future<String?> _readAnswer(
    http.Client client,
    http.BaseRequest request,
    _RelayCall call,
  ) async {
    try {
      final response = await client.send(request);
      if (call.aborted.isCompleted ||
          response.statusCode != 200 ||
          response.isRedirect ||
          (response.contentLength ?? 0) > _maxResponseBytes) {
        unawaited(_discard(response.stream));
        return null;
      }
      final reader = call.body = StreamIterator(response.stream);
      final bytes = BytesBuilder();
      while (await reader.moveNext()) {
        final chunk = reader.current;
        if (call.aborted.isCompleted ||
            chunk.length > _maxResponseBytes - bytes.length) {
          return null;
        }
        bytes.add(chunk);
      }
      if (call.aborted.isCompleted) return null;
      final result = jsonDecode(utf8.decode(bytes.takeBytes()));
      final answer = result is Map ? result['answer'] : null;
      return answer is String && answer.trim().isNotEmpty
          ? answer.trim()
          : null;
    } on Exception {
      // Do not log credentials, the question, the response or a raw error.
      return null;
    } finally {
      // Cleanup must not delay the answer or extend the total timeout.
      unawaited(call.cancelBody());
    }
  }

  static Future<void> _discard(Stream<List<int>> stream) async {
    try {
      await stream.listen((_) {}).cancel();
    } on Exception {
      // Transport cleanup must not delay fallback.
    }
  }

  void cancel() => _call?.cancel();

  void close() {
    if (_closed) return;
    _closed = true;
    cancel();
    _client?.close();
  }
}

final class _RelayCall {
  final aborted = Completer<void>();
  StreamIterator<List<int>>? body;

  Future<void> cancelBody() async {
    final reader = body;
    body = null;
    try {
      await reader?.cancel();
    } on Exception {
      // The response is discarded, even if transport cleanup fails.
    }
  }

  void cancel() {
    if (aborted.isCompleted) return;
    unawaited(cancelBody());
    aborted.complete();
  }
}
