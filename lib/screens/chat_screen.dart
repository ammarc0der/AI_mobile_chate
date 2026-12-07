import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_content.dart';
import '../core/app_theme.dart';
import '../models/chat_message.dart';
import '../services/api_service.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/typing_indicator.dart';

class ChatScreen extends StatefulWidget {
  final String? initialQuestion;

  const ChatScreen({super.key, this.initialQuestion});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _api = ApiService();
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _messages = <ChatMessage>[];

  bool _loading = false;
  bool _failed = false;
  String? _lastQuestion;

  Timer? _suggestionTimer;
  List<String> _liveSuggestions = [];
  int _suggestionRequestId = 0;

  @override
  void initState() {
    super.initState();
    _addGreeting();

    final question = widget.initialQuestion;
    if (question != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _send(question));
    }
  }

  @override
  void dispose() {
    _suggestionTimer?.cancel();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _addGreeting() {
    _messages.add(ChatMessage.bot(greetingText, suggestions: exampleQuestions));
  }

  // ---------- Suggestions ----------

  void _onInputChanged(String value) {
    _suggestionTimer?.cancel();

    final query = value.trim();
    final requestId = ++_suggestionRequestId;

    if (_loading || query.length < 3) {
      if (_liveSuggestions.isNotEmpty) {
        setState(() => _liveSuggestions = []);
      }
      return;
    }

    _suggestionTimer = Timer(const Duration(milliseconds: 350), () async {
      try {
        final suggestions = await _api.getSuggestions(query);

        if (!mounted ||
            requestId != _suggestionRequestId ||
            _input.text.trim() != query ||
            _loading) {
          return;
        }

        setState(() => _liveSuggestions = suggestions);
      } on ApiException {
        if (!mounted || requestId != _suggestionRequestId) return;
        setState(() => _liveSuggestions = []);
      }
    });
  }

  // ---------- Actions ----------

  Future<void> _send(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || _loading) return;

    _suggestionTimer?.cancel();
    _suggestionRequestId++;

    setState(() {
      _liveSuggestions.clear();
      _messages.add(ChatMessage.user(text));
      _loading = true;
      _failed = false;
      _lastQuestion = text;
    });

    _input.clear();
    _scrollToEnd();
    await _request(text);
  }

  Future<void> _request(String text) async {
    try {
      final reply = await _api.sendMessage(text);
      if (!mounted) return;

      setState(() {
        _messages.add(ChatMessage.fromReply(reply));
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        _messages.add(ChatMessage.error(e.message));
        _loading = false;
        _failed = true;
      });
    }

    _scrollToEnd();
  }

  Future<void> _retry() async {
    final text = _lastQuestion;
    if (text == null || _loading) return;

    setState(() {
      if (_messages.isNotEmpty && _messages.last.kind == MessageKind.error) {
        _messages.removeLast();
      }
      _loading = true;
      _failed = false;
    });

    await _request(text);
  }

  void _reset() {
    _suggestionTimer?.cancel();
    _suggestionRequestId++;

    setState(() {
      _messages.clear();
      _liveSuggestions.clear();
      _loading = false;
      _failed = false;
      _lastQuestion = null;
      _addGreeting();
    });

    _input.clear();
  }

  // ---------- Helpers ----------

  String _fmtTime(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;

      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  // ---------- UI ----------

  Widget _buildMessage(int index) {
    final message = _messages[index];
    final isLast = index == _messages.length - 1;
    final shownText = (message.expanded && message.fullText != null)
        ? message.fullText!
        : message.text;

    Widget? footer;
    if (message.fullText != null) {
      footer = TextButton(
        onPressed: () {
          setState(() => message.expanded = !message.expanded);
        },
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: const Size(0, 30),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          alignment: Alignment.centerLeft,
        ),
        child: Text(message.expanded ? 'Show less' : 'Show more'),
      );
    }

    final bubble = ChatBubble(
      text: shownText,
      time: _fmtTime(message.time),
      isUser: message.kind == MessageKind.user,
      isError: message.kind == MessageKind.error || message.warning,
      note: message.note,
      footer: footer,
    );

    final extras = <Widget>[];

    if (isLast && !_loading) {
      if (message.kind == MessageKind.error && _failed) {
        extras.add(
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: TextButton.icon(
              onPressed: _retry,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Try again'),
            ),
          ),
        );
      } else if (message.suggestions.isNotEmpty) {
        extras.add(
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.suggestionsLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final question in message.suggestions)
                      _SuggestionChip(
                        text: question,
                        onTap: () => _send(question),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      }
    }

    if (extras.isEmpty) return bubble;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [bubble, ...extras],
    );
  }

  Widget _buildDisclaimer() {
    return Container(
      width: double.infinity,
      color: AppColors.botBubble,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: const Row(
        children: [
          Icon(Icons.info_outline, size: 16, color: AppColors.textSecondary),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              disclaimerText,
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.progressTrack)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_liveSuggestions.isNotEmpty && !_loading)
            Container(
              constraints: const BoxConstraints(maxHeight: 200),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: _liveSuggestions.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, color: AppColors.border),
                itemBuilder: (context, index) {
                  final question = _liveSuggestions[index];

                  return ListTile(
                    dense: true,
                    leading: const Icon(
                      Icons.search,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    title: Text(
                      question,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => _send(question),
                  );
                },
              ),
            ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  textInputAction: TextInputAction.send,
                  textCapitalization: TextCapitalization.sentences,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(maxMessageLength),
                  ],
                  onChanged: _onInputChanged,
                  onSubmitted: _send,
                  decoration: InputDecoration(
                    hintText: 'Ask about diabetes or blood pressure...',
                    hintStyle: const TextStyle(color: AppColors.textSecondary),
                    filled: true,
                    fillColor: AppColors.botBubble,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _loading ? null : () => _send(_input.text),
                icon: const Icon(Icons.arrow_upward),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.border,
                  fixedSize: const Size(52, 52),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Health Assistant',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'New chat',
            onPressed: _reset,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildDisclaimer(),
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                children: [
                  for (var i = 0; i < _messages.length; i++) _buildMessage(i),
                  if (_loading) const TypingIndicator(),
                ],
              ),
            ),
            _buildInputBar(),
          ],
        ),
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const _SuggestionChip({required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.85,
      ),
      child: ActionChip(
        label: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis),
        onPressed: onTap,
        backgroundColor: AppColors.botBubble,
        side: const BorderSide(color: AppColors.border),
        labelStyle: const TextStyle(color: AppColors.primaryDark, fontSize: 13),
      ),
    );
  }
}
