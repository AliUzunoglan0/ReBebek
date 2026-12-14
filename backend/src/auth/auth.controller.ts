import { Body, Controller, HttpCode, Post } from '@nestjs/common';
import { Throttle } from '@nestjs/throttler';
import { CurrentUser, Public, type AuthUser } from '../common/auth.decorators.js';
import { AuthService } from './auth.service.js';
import {
  loginSchema, phoneSchema, refreshSchema, registerSchema, verifyPhoneSchema,
  type LoginBody, type RegisterBody,
} from './auth.schemas.js';

@Controller('auth')
export class AuthController {
  constructor(private readonly auth: AuthService) {}

  @Public()
  @Throttle({ default: { limit: 5, ttl: 60_000 } })
  @Post('register')
  register(@Body({ schema: registerSchema }) body: RegisterBody) {
    return this.auth.register(body);
  }

  @Public()
  @Throttle({ default: { limit: 10, ttl: 60_000 } })
  @HttpCode(200)
  @Post('login')
  login(@Body({ schema: loginSchema }) body: LoginBody) {
    return this.auth.login(body);
  }

  @Public()
  @HttpCode(200)
  @Post('refresh')
  refresh(@Body({ schema: refreshSchema }) body: { refreshToken: string }) {
    return this.auth.refresh(body.refreshToken);
  }

  @Public()
  @HttpCode(204)
  @Post('logout')
  async logout(@Body({ schema: refreshSchema }) body: { refreshToken: string }) {
    await this.auth.logout(body.refreshToken);
  }

  @Throttle({ default: { limit: 3, ttl: 60_000 } })
  @HttpCode(200)
  @Post('phone/send-code')
  sendCode(@CurrentUser() user: AuthUser, @Body({ schema: phoneSchema }) body: { phone: string }) {
    return this.auth.sendPhoneCode(user.id, body.phone);
  }

  @HttpCode(200)
  @Post('phone/verify')
  verify(@CurrentUser() user: AuthUser, @Body({ schema: verifyPhoneSchema }) body: { phone: string; code: string }) {
    return this.auth.verifyPhone(user.id, body.phone, body.code);
  }
}
