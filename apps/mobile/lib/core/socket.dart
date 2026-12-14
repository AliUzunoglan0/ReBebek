import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import 'api.dart';
import 'auth.dart';
import 'data.dart';
import 'models.dart';

/// Gelen mesajları dinleyen akış. Sohbet ekranı bunu izler; liste sağlayıcıları yenilenir.
final incomingMessagesProvider = StreamProvider<ChatMessage>((ref) async* {
  final signedIn = ref.watch(authProvider.select((a) => a.signedIn));
  if (!signedIn) return;
  final api = ref.read(apiProvider);
  final socket = io.io(
    '$apiUrl/chat',
    io.OptionBuilder().setTransports(['websocket']).disableAutoConnect().setAuthFn((cb) => cb({'token': api.tokens.access})).build(),
  );
  final controller = StreamController<ChatMessage>();
  socket.on('message:new', (data) {
    controller.add(ChatMessage.fromJson(Map<String, dynamic>.from(data as Map)));
    ref.invalidate(conversationsProvider);
  });
  socket.on('message:read', (_) => ref.invalidate(conversationsProvider));
  socket.connect();
  ref.onDispose(() {
    socket.dispose();
    controller.close();
  });
  yield* controller.stream;
});
