import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/data.dart';
import '../../core/socket.dart';
import '../../widgets/common.dart';

String shortTime(BuildContext context, DateTime t) {
  final now = DateTime.now();
  final sameDay = t.year == now.year && t.month == now.month && t.day == now.day;
  return sameDay ? DateFormat.Hm('tr').format(t) : DateFormat('d MMM', 'tr').format(t);
}

class ConversationsScreen extends ConsumerWidget {
  const ConversationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    ref.watch(incomingMessagesProvider); // soket bağlantısını açık tutar
    final convs = ref.watch(conversationsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.conversationsTitle)),
      body: AsyncView(
        value: convs,
        onRetry: () => ref.invalidate(conversationsProvider),
        data: (list) => list.isEmpty
            ? EmptyView(l.noConversations, icon: Icons.chat_bubble_outline_rounded)
            : RefreshIndicator(
                onRefresh: () => ref.refresh(conversationsProvider.future),
                child: ListView.separated(
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const Divider(height: 1, indent: 84, color: AppColors.line),
                  itemBuilder: (_, i) {
                    final c = list[i];
                    final last = c.lastMessage;
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      onTap: () => context.push('/chat/${c.id}'),
                      leading: SizedBox.square(dimension: 54, child: Photo(c.listingPhoto, seed: c.listingId.hashCode, radius: 14)),
                      title: Row(children: [
                        Expanded(child: Text(c.otherUser.name, style: const TextStyle(fontWeight: FontWeight.w800))),
                        if (last != null) Text(shortTime(context, last.createdAt), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                      ]),
                      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(c.listingTitle, maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12, color: AppColors.price, fontWeight: FontWeight.w700)),
                        Text(last?.text ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: c.unreadCount > 0 ? AppColors.ink : AppColors.muted,
                                fontWeight: c.unreadCount > 0 ? FontWeight.w700 : FontWeight.w400)),
                      ]),
                      trailing: c.unreadCount > 0
                          ? Badge(label: Text('${c.unreadCount}'), backgroundColor: AppColors.primary)
                          : null,
                    );
                  },
                ),
              ),
      ),
    );
  }
}
