import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/api.dart';
import '../../core/auth.dart';
import '../../core/data.dart';
import '../../core/models.dart';
import '../../core/socket.dart';
import '../../widgets/common.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _text = TextEditingController();
  final _messages = <ChatMessage>[]; // en yenisi başta
  String? _cursor;
  bool _loading = true, _sending = false, _hasMore = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  ApiClient get _api => ref.read(apiProvider);

  Future<void> _load({bool more = false}) async {
    setState(() => _loading = true);
    try {
      final res = await _api.get<Json>('/conversations/${widget.id}/messages',
          query: {'limit': 30, if (more) 'cursor': _cursor});
      final items = (res['items'] as List).map((e) => ChatMessage.fromJson(e as Json));
      setState(() {
        if (!more) _messages.clear();
        _messages.addAll(items);
        _cursor = res['nextCursor'] as String?;
        _hasMore = _cursor != null;
        _error = null;
      });
      _markRead();
    } catch (e) {
      setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _markRead() async {
    try {
      await _api.post<void>('/conversations/${widget.id}/read');
      ref.invalidate(conversationsProvider);
    } catch (_) {}
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      final msg = ChatMessage.fromJson(await _api.post<Json>('/conversations/${widget.id}/messages', {'text': text}));
      _text.clear();
      _add(msg);
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _add(ChatMessage m) {
    if (m.conversationId != widget.id || _messages.any((x) => x.id == m.id)) return;
    setState(() => _messages.insert(0, m));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final myId = ref.watch(authProvider).me?.id;
    ref.listen(incomingMessagesProvider, (_, next) {
      final m = next.value;
      if (m != null && m.conversationId == widget.id) {
        _add(m);
        if (m.senderId != myId) _markRead();
      }
    });
    final conv = ref.watch(conversationsProvider).value?.where((c) => c.id == widget.id).firstOrNull;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: conv == null
            ? null
            : Row(children: [
                Avatar(name: conv.otherUser.name, url: conv.otherUser.avatarUrl, size: 36),
                const SizedBox(width: 10),
                Expanded(child: Text(conv.otherUser.name, overflow: TextOverflow.ellipsis)),
              ]),
      ),
      body: Column(children: [
        if (conv != null)
          Material(
            color: AppColors.surface,
            child: InkWell(
              onTap: () => context.push('/listing/${conv.listingId}'),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(children: [
                  SizedBox.square(dimension: 44, child: Photo(conv.listingPhoto, seed: conv.listingId.hashCode, radius: 12)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(conv.listingTitle, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700))),
                  PriceText(conv.listingPrice),
                ]),
              ),
            ),
          ),
        Container(
          width: double.infinity,
          color: AppColors.warnBg,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(l.safetyTip, style: const TextStyle(color: AppColors.warnFg, fontSize: 12)),
        ),
        Expanded(
          child: _error != null && _messages.isEmpty
              ? ErrorView(error: _error!, onRetry: _load)
              : ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(12),
                  itemCount: _messages.length + (_hasMore || _loading ? 1 : 0),
                  itemBuilder: (_, i) {
                    if (i == _messages.length) {
                      return Center(
                        child: _loading
                            ? const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator())
                            : TextButton(onPressed: () => _load(more: true), child: Text(l.loadMore)),
                      );
                    }
                    final m = _messages[i];
                    return _Bubble(m, mine: m.senderId == myId);
                  },
                ),
        ),
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
            decoration: const BoxDecoration(color: AppColors.surface, border: Border(top: BorderSide(color: AppColors.line))),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _text,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: 2000,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(hintText: l.typeMessage, counterText: ''),
                ),
              ),
              const SizedBox(width: 6),
              IconButton.filled(
                tooltip: l.send,
                onPressed: _sending ? null : _send,
                icon: const Icon(Icons.send_rounded),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.m, {required this.mine});
  final ChatMessage m;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final r = const Radius.circular(18);
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .75),
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.fromLTRB(14, 9, 14, 7),
        decoration: BoxDecoration(
          color: mine ? AppColors.primary : AppColors.surface,
          border: mine ? null : Border.all(color: AppColors.line),
          borderRadius: BorderRadius.only(topLeft: r, topRight: r, bottomLeft: mine ? r : Radius.zero, bottomRight: mine ? Radius.zero : r),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          if (m.imageUrl != null) Padding(padding: const EdgeInsets.only(bottom: 6), child: Photo(m.imageUrl, radius: 12)),
          if (m.text != null)
            Text(m.text!, style: TextStyle(color: mine ? Colors.white : AppColors.ink)),
          const SizedBox(height: 2),
          Row(mainAxisSize: MainAxisSize.min, children: [
            Text(DateFormat.Hm('tr').format(m.createdAt),
                style: TextStyle(fontSize: 10, color: mine ? Colors.white : AppColors.muted)),
            if (mine) ...[
              const SizedBox(width: 3),
              Icon(m.readAt != null ? Icons.done_all_rounded : Icons.done_rounded, size: 13, color: Colors.white),
            ],
          ]),
        ]),
      ),
    );
  }
}
