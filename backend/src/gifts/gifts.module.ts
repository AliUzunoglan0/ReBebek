import { Body, Controller, Delete, Get, HttpCode, Module, Param, Post } from '@nestjs/common';
import { z } from 'zod';
import { ChatModule } from '../chat/chat.module.js';
import { CurrentUser, type AuthUser } from '../common/auth.decorators.js';
import { idSchema } from '../common/schemas.js';
import { GiftsService } from './gifts.service.js';

const requestSchema = z.object({ note: z.string().trim().min(2).max(300) });

@Controller()
export class GiftsController {
  constructor(private readonly gifts: GiftsService) {}

  @Post('listings/:id/gift-requests')
  request(
    @CurrentUser() user: AuthUser,
    @Param('id', { schema: idSchema }) id: string,
    @Body({ schema: requestSchema }) body: z.infer<typeof requestSchema>,
  ) {
    return this.gifts.request(user.id, id, body.note);
  }

  @Get('listings/:id/gift-requests')
  forListing(@CurrentUser() user: AuthUser, @Param('id', { schema: idSchema }) id: string) {
    return this.gifts.forListing(user.id, id);
  }

  @Get('me/gift-requests')
  mine(@CurrentUser() user: AuthUser) {
    return this.gifts.mine(user.id);
  }

  @HttpCode(200)
  @Post('gift-requests/:id/accept')
  accept(@CurrentUser() user: AuthUser, @Param('id', { schema: idSchema }) id: string) {
    return this.gifts.accept(user.id, id);
  }

  @HttpCode(200)
  @Post('gift-requests/:id/decline')
  decline(@CurrentUser() user: AuthUser, @Param('id', { schema: idSchema }) id: string) {
    return this.gifts.decline(user.id, id);
  }

  @HttpCode(204)
  @Delete('gift-requests/:id')
  async cancel(@CurrentUser() user: AuthUser, @Param('id', { schema: idSchema }) id: string) {
    await this.gifts.cancel(user.id, id);
  }
}

@Module({ imports: [ChatModule], controllers: [GiftsController], providers: [GiftsService] })
export class GiftsModule {}
