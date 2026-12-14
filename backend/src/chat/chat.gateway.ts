import { Logger, OnModuleDestroy } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { OnGatewayConnection, WebSocketGateway, WebSocketServer } from '@nestjs/websockets';
import type { Server, Socket } from 'socket.io';
import { ChatService, type ChatEvent } from './chat.service.js';

/**
 * Gerçek zamanlı sohbet. İstemci `auth: { token }` ile bağlanır; sunucu onu kendi odasına (`user:<id>`) alır.
 * Mesaj gönderme REST üzerinden yapılır; soket sadece bildirim taşır. Birden fazla sunucuda Redis adaptörü eklenecek.
 */
@WebSocketGateway({ namespace: '/chat', cors: { origin: true } })
export class ChatGateway implements OnGatewayConnection, OnModuleDestroy {
  @WebSocketServer() server: Server;
  private readonly logger = new Logger(ChatGateway.name);
  private readonly forward = (e: ChatEvent) => {
    for (const id of new Set(e.userIds)) this.server?.to(`user:${id}`).emit(e.event, e.payload);
  };

  constructor(private readonly jwt: JwtService, private readonly chat: ChatService) {
    this.chat.events.on('chat', this.forward);
  }

  async handleConnection(client: Socket) {
    try {
      const token = String(client.handshake.auth?.token ?? '');
      const { sub } = await this.jwt.verifyAsync<{ sub: string }>(token);
      await client.join(`user:${sub}`);
    } catch {
      this.logger.debug('Geçersiz belirteçle soket bağlantısı reddedildi');
      client.disconnect(true);
    }
  }

  onModuleDestroy() {
    this.chat.events.off('chat', this.forward);
  }
}
