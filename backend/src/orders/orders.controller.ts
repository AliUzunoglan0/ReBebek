import { Body, Controller, Get, HttpCode, Param, Post, Query } from '@nestjs/common';
import { z } from 'zod';
import { CurrentUser, Public, type AuthUser } from '../common/auth.decorators.js';
import { idSchema } from '../common/schemas.js';
import { OrdersService } from './orders.service.js';
import { createOrderSchema, listSchema, paySchema, quoteSchema, shipSchema, type CreateOrderBody } from './orders.schemas.js';

@Controller()
export class OrdersController {
  constructor(private readonly orders: OrdersService) {}

  @Public()
  @Get('listings/:id/checkout-quote')
  quote(@Param('id', { schema: idSchema }) id: string, @Query({ schema: quoteSchema }) q: z.infer<typeof quoteSchema>) {
    return this.orders.quote(id, q.deliveryMethod === 'SHIPPING');
  }

  @Post('orders')
  create(@CurrentUser() user: AuthUser, @Body({ schema: createOrderSchema }) body: CreateOrderBody) {
    return this.orders.create(user.id, body);
  }

  @Get('orders')
  list(@CurrentUser() user: AuthUser, @Query({ schema: listSchema }) q: z.infer<typeof listSchema>) {
    return this.orders.list(user.id, q.role);
  }

  @Get('orders/:id')
  get(@CurrentUser() user: AuthUser, @Param('id', { schema: idSchema }) id: string) {
    return this.orders.get(user.id, id);
  }

  @HttpCode(200)
  @Post('orders/:id/pay')
  pay(@CurrentUser() user: AuthUser, @Param('id', { schema: idSchema }) id: string, @Body({ schema: paySchema }) body: z.infer<typeof paySchema>) {
    return this.orders.pay(user.id, id, body.paymentToken);
  }

  @HttpCode(200)
  @Post('orders/:id/ship')
  ship(@CurrentUser() user: AuthUser, @Param('id', { schema: idSchema }) id: string, @Body({ schema: shipSchema }) body: z.infer<typeof shipSchema>) {
    return this.orders.ship(user.id, id, body.trackingCode);
  }

  @HttpCode(200)
  @Post('orders/:id/complete')
  complete(@CurrentUser() user: AuthUser, @Param('id', { schema: idSchema }) id: string) {
    return this.orders.complete(user.id, id);
  }

  @HttpCode(200)
  @Post('orders/:id/cancel')
  cancel(@CurrentUser() user: AuthUser, @Param('id', { schema: idSchema }) id: string) {
    return this.orders.cancel(user.id, id);
  }
}
