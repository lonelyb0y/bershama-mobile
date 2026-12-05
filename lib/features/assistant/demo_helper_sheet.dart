import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/order_repository.dart';
import '../../l10n/app_strings.dart';
import '../../models/app_user.dart';
import '../../state/session_notifier.dart';
import 'assistant_relay.dart';
import 'demo_helper.dart';

/// Opens the bilingual, offline-first helper for the active demo profile.
Future<void> showDemoHelper(BuildContext context) => showDemoHelperSheet(
  context,
  relay: AssistantRelay(const String.fromEnvironment('BERSHAMA_AI_ENDPOINT')),
);

/// Opens the helper with a sheet-owned transport, including a fake in tests.
Future<void> showDemoHelperSheet(
  BuildContext context, {
  required AssistantRelay relay,
}) async {
  final session = context.read<SessionNotifier?>();
  final helper = DemoHelper(
    orders: context.read<OrderRepository?>(),
    bundle: DefaultAssetBundle.of(context),
  );
  final navigator = Navigator.of(context);
  final originalUser = session?.user;
  try {
    final suggestion = await showModalBottomSheet<HelperSuggestion>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      enableDrag: false,
      showDragHandle: false,
      builder: (_) =>
          _HelperSheet(session: session, helper: helper, relay: relay),
    );
    if (context.mounted &&
        navigator.mounted &&
        identical(session?.user, originalUser) &&
        suggestion != null &&
        helper.canOpen(suggestion, session?.role)) {
      // The sheet can return a destination only from a local suggestion tap.
      navigator.pushNamed(suggestion.route, arguments: suggestion.arguments);
    }
  } finally {
    relay.close();
  }
}

class _HelperSheet extends StatefulWidget {
  const _HelperSheet({
    required this.session,
    required this.helper,
    required this.relay,
  });

  final SessionNotifier? session;
  final DemoHelper helper;
  final AssistantRelay relay;

  @override
  State<_HelperSheet> createState() => _HelperSheetState();
}

class _HelperSheetState extends State<_HelperSheet> {
  final _question = TextEditingController();
  final _token = TextEditingController();
  AppUser? _user;
  HelperReply? _local;
  String? _onlineAnswer;
  Future<List<String>>? _prompts;
  String? _promptLocale;
  int _generation = 0;
  bool _optedIn = false;
  bool _busy = false;
  bool _offlineFallback = false;
  bool _tooLong = false;
  bool _knowledgeUnavailable = false;

  @override
  void initState() {
    super.initState();
    _user = widget.session?.user;
    widget.session?.addListener(_onSessionChange);
  }

  @override
  void dispose() {
    widget.session?.removeListener(_onSessionChange);
    widget.relay.close();
    _question.dispose();
    _token.dispose();
    super.dispose();
  }

  String get _locale => context.isArabic ? 'ar' : 'en';
  String _copy(String en, String ar) => context.isArabic ? ar : en;

  void _onSessionChange() {
    final user = widget.session?.user;
    if (identical(_user, user)) return;
    setState(() {
      _user = user;
      _prompts = null;
      _reset();
    });
  }

  void _reset() {
    _generation++;
    widget.relay.cancel();
    _question.clear();
    _token.clear();
    _optedIn = false;
    _busy = false;
    _local = null;
    _onlineAnswer = null;
    _offlineFallback = false;
    _tooLong = false;
    _knowledgeUnavailable = false;
  }

  void _setOnline(bool? enabled) {
    setState(() {
      _generation++;
      widget.relay.cancel();
      _busy = false;
      _optedIn = enabled == true;
      _onlineAnswer = null;
      _offlineFallback = false;
      if (!_optedIn) _token.clear();
    });
  }

  bool _isCurrent(int generation) =>
      mounted &&
      generation == _generation &&
      ModalRoute.of(context)?.isCurrent == true;

  Future<void> _ask() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    final generation = ++_generation;
    final text = _question.text.trim();
    final locale = _locale;
    final tooLong = text.runes.length > AssistantRelay.maxQuestionCharacters;
    setState(() {
      _tooLong = tooLong;
      _busy = !tooLong;
      _local = null;
      _onlineAnswer = null;
      _offlineFallback = false;
      _knowledgeUnavailable = false;
    });
    if (tooLong) return;

    final HelperReply local;
    try {
      local = await widget.helper.reply(text, _user?.role, locale: locale);
    } on Exception {
      if (!_isCurrent(generation)) return;
      setState(() {
        _busy = false;
        _knowledgeUnavailable = true;
      });
      return;
    }
    if (!_isCurrent(generation)) return;
    final useRelay = _optedIn && local.allowOnline;
    setState(() {
      _local = local;
      _busy = useRelay;
    });
    if (!useRelay) return;
    final token = _token.text.trim();
    final answer = token.isEmpty || text.contains(token)
        ? null
        : await widget.relay.ask(
            text,
            locale: locale,
            optedIn: _optedIn,
            token: token,
          );
    if (!_isCurrent(generation)) return;
    setState(() {
      _busy = false;
      _onlineAnswer = answer;
      _offlineFallback = answer == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final locale = _locale;
    if (_prompts == null || _promptLocale != locale) {
      _promptLocale = locale;
      _prompts = widget.helper.prompts(_user?.role, locale: locale);
    }
    final local = _local;
    final answer = _onlineAnswer;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        _copy('Demo helper', 'المساعد التجريبي'),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: _copy('Close helper', 'أغلق المساعد'),
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              Text(
                _copy(
                  'Ask about demo stock or where to find a screen. The helper does not take actions or give medical advice.',
                  'اسأل عن المخزون التجريبي أو مكان إحدى الصفحات. لا ينفّذ المساعد إجراءات ولا يقدّم نصائح طبية.',
                ),
              ),
              if (widget.relay.isConfigured && _user != null) ...[
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _optedIn,
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: _setOnline,
                  title: Text(
                    _copy(
                      'Enable online AI',
                      'فعّل الذكاء الاصطناعي عبر الإنترنت',
                    ),
                  ),
                  subtitle: Text(
                    _copy(
                      'If enabled, your question and language may be sent to the AI service. Do not enter personal data.',
                      'عند التفعيل قد يُرسل سؤالك ولغته إلى خدمة الذكاء الاصطناعي. لا تُدخل بيانات شخصية.',
                    ),
                  ),
                ),
                if (_optedIn) ...[
                  TextField(
                    controller: _token,
                    obscureText: true,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      labelText: _copy(
                        'Relay access token',
                        'رمز الوصول إلى خدمة الوساطة',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ] else ...[
                const SizedBox(height: 8),
                Text(_copy('Offline mode', 'وضع عدم الاتصال')),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: _question,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _ask(),
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: _copy('Question', 'السؤال'),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  FilledButton(
                    onPressed: _busy ? null : _ask,
                    child: Text(_copy('Ask', 'اسأل')),
                  ),
                  TextButton(
                    onPressed: () => setState(_reset),
                    child: Text(_copy('Clear', 'مسح')),
                  ),
                ],
              ),
              Semantics(
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_tooLong)
                      Text(
                        _copy(
                          'Use 500 characters or fewer.',
                          'استخدم ٥٠٠ حرف أو أقل.',
                        ),
                      ),
                    if (_knowledgeUnavailable)
                      Text(
                        _copy(
                          'Demo help could not load.',
                          'تعذّر تحميل المساعدة التجريبية.',
                        ),
                      ),
                    if (_busy)
                      Text(_copy('Getting help…', 'جارٍ تجهيز المساعدة…')),
                    if (_offlineFallback)
                      Text(
                        _copy(
                          'Online help is unavailable. Showing offline help.',
                          'المساعدة عبر الإنترنت غير متاحة. نعرض المساعدة دون اتصال.',
                        ),
                      ),
                    if (local != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _copy('Offline help', 'مساعدة دون اتصال'),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(local.message),
                    ],
                    if (answer != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _copy(
                          'Online AI answer',
                          'إجابة الذكاء الاصطناعي عبر الإنترنت',
                        ),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(answer),
                    ],
                  ],
                ),
              ),
              if (local != null)
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final suggestion in local.suggestions)
                      OutlinedButton(
                        onPressed: () {
                          if (ModalRoute.of(context)?.isCurrent == true &&
                              widget.helper.canOpen(
                                suggestion,
                                widget.session?.role,
                              )) {
                            Navigator.of(context).pop(suggestion);
                          }
                        },
                        child: Text(suggestion.label(locale)),
                      ),
                  ],
                ),
              FutureBuilder<List<String>>(
                future: _prompts,
                builder: (context, snapshot) {
                  final prompts = snapshot.data;
                  if (prompts == null || prompts.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_copy('Try a question', 'جرّب سؤالًا')),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            for (final prompt in prompts)
                              OutlinedButton(
                                onPressed: _busy
                                    ? null
                                    : () {
                                        _question.text = prompt;
                                        _ask();
                                      },
                                child: Text(prompt),
                              ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
