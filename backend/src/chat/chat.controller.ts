import { Body, Controller, Get, HttpCode, Param, Post, Query } from '@nestjs/common';
import { z } from 'zod';
import { CurrentUser, type AuthUser } from '../common/auth.decorators.js';
import { idSchema, pageSchema } from '../common/schemas.js';
import { ChatService } from './chat.service.js';

const openSchema = z.object({ listingId: idSchema });
const sendSchema = z
  .object({ text: z.string().trim().min(1).max(2000).optional(), imageUrl: z.url().max(500).optional() })
  .refine((b) => b.text || b.imageUrl, { message: 'Boş mesaj gönderilemez' });

@Controller('conversations')
export class ChatController {
  constructor(private readonly chat: ChatService) {}

  @Get()
  list(@CurrentUser() user: AuthUser) {
    return this.chat.list(user.id);
  }

  @HttpCode(200)
  @Post()
  open(@CurrentUser() user: AuthUser, @Body({ schema: openSchema }) body: z.infer<typeof openSchema>) {
    return this.chat.open(user.id, body.listingId);
  }

  @Get(':id/messages')
  messages(
    @CurrentUser() user: AuthUser,
    @Param('id', { schema: idSchema }) id: string,
    @Query({ schema: pageSchema }) q: z.infer<typeof pageSchema>,
  ) {
    return this.chat.messages(user.id, id, q.cursor, q.limit);
  }

  @Post(':id/messages')
  send(
    @CurrentUser() user: AuthUser,
    @Param('id', { schema: idSchema }) id: string,
    @Body({ schema: sendSchema }) body: z.infer<typeof sendSchema>,
  ) {
    return this.chat.send(user.id, id, body);
  }

  @HttpCode(204)
  @Post(':id/read')
  async read(@CurrentUser() user: AuthUser, @Param('id', { schema: idSchema }) id: string) {
    await this.chat.markRead(user.id, id);
  }
}
