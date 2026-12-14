import { Body, Controller, Delete, Get, HttpCode, Param, Patch, Put } from '@nestjs/common';
import { CurrentUser, Public, type AuthUser } from '../common/auth.decorators.js';
import { idSchema } from '../common/schemas.js';
import { UsersService } from './users.service.js';
import { updateMeSchema, type UpdateMeBody } from './users.schemas.js';

@Controller()
export class UsersController {
  constructor(private readonly users: UsersService) {}

  @Get('me')
  me(@CurrentUser() user: AuthUser) {
    return this.users.me(user.id);
  }

  @Patch('me')
  update(@CurrentUser() user: AuthUser, @Body({ schema: updateMeSchema }) body: UpdateMeBody) {
    return this.users.updateMe(user.id, body);
  }

  @Delete('me')
  @HttpCode(204)
  async remove(@CurrentUser() user: AuthUser) {
    await this.users.deleteMe(user.id);
  }

  @Public()
  @Get('users/:id')
  profile(@Param('id', { schema: idSchema }) id: string) {
    return this.users.publicProfile(id);
  }

  @Public()
  @Get('users/:id/reviews')
  reviews(@Param('id', { schema: idSchema }) id: string) {
    return this.users.reviews(id);
  }

  @Put('users/:id/block')
  @HttpCode(204)
  async block(@CurrentUser() user: AuthUser, @Param('id', { schema: idSchema }) id: string) {
    await this.users.block(user.id, id);
  }

  @Delete('users/:id/block')
  @HttpCode(204)
  async unblock(@CurrentUser() user: AuthUser, @Param('id', { schema: idSchema }) id: string) {
    await this.users.unblock(user.id, id);
  }
}
