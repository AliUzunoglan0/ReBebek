import { Body, Controller, Delete, Get, HttpCode, Param, Patch, Post, Put, Query } from '@nestjs/common';
import { z } from 'zod';
import { CurrentUser, Public, type AuthUser } from '../common/auth.decorators.js';
import { idSchema } from '../common/schemas.js';
import { ListingsService } from './listings.service.js';
import {
  createListingSchema, searchSchema, statusSchema, updateListingSchema,
  type CreateListingBody, type SearchQuery, type UpdateListingBody,
} from './listings.schemas.js';

const pointSchema = z.object({
  lat: z.coerce.number().min(-90).max(90).optional(),
  lng: z.coerce.number().min(-180).max(180).optional(),
});
const mineSchema = z.object({ status: z.enum(['DRAFT', 'ACTIVE', 'RESERVED', 'SOLD', 'GIVEN']).optional() });

@Controller()
export class ListingsController {
  constructor(private readonly listings: ListingsService) {}

  @Public()
  @Get('listings')
  async search(@Query({ schema: searchSchema }) q: SearchQuery, @CurrentUser() user?: AuthUser) {
    return this.listings.search(q, await this.listings.viewer(user?.id));
  }

  @Get('me/listings')
  mine(@CurrentUser() user: AuthUser, @Query({ schema: mineSchema }) q: z.infer<typeof mineSchema>) {
    return this.listings.mine(user.id, q.status);
  }

  @Get('me/favorites')
  favorites(@CurrentUser() user: AuthUser) {
    return this.listings.favorites(user.id);
  }

  @Public()
  @Get('listings/:id')
  async detail(
    @Param('id', { schema: idSchema }) id: string,
    @Query({ schema: pointSchema }) p: z.infer<typeof pointSchema>,
    @CurrentUser() user?: AuthUser,
  ) {
    return this.listings.detail(id, await this.listings.viewer(user?.id, p.lat, p.lng), true);
  }

  @Post('listings')
  create(@CurrentUser() user: AuthUser, @Body({ schema: createListingSchema }) body: CreateListingBody) {
    return this.listings.create(user.id, body);
  }

  @Patch('listings/:id')
  update(
    @CurrentUser() user: AuthUser,
    @Param('id', { schema: idSchema }) id: string,
    @Body({ schema: updateListingSchema }) body: UpdateListingBody,
  ) {
    return this.listings.update(user.id, id, body);
  }

  @HttpCode(200)
  @Post('listings/:id/status')
  status(
    @CurrentUser() user: AuthUser,
    @Param('id', { schema: idSchema }) id: string,
    @Body({ schema: statusSchema }) body: z.infer<typeof statusSchema>,
  ) {
    return this.listings.setStatus(user.id, id, body.status);
  }

  @Delete('listings/:id')
  @HttpCode(204)
  async remove(@CurrentUser() user: AuthUser, @Param('id', { schema: idSchema }) id: string) {
    await this.listings.setStatus(user.id, id, 'REMOVED');
  }

  @Put('listings/:id/favorite')
  @HttpCode(204)
  async favorite(@CurrentUser() user: AuthUser, @Param('id', { schema: idSchema }) id: string) {
    await this.listings.setFavorite(user.id, id, true);
  }

  @Delete('listings/:id/favorite')
  @HttpCode(204)
  async unfavorite(@CurrentUser() user: AuthUser, @Param('id', { schema: idSchema }) id: string) {
    await this.listings.setFavorite(user.id, id, false);
  }
}
