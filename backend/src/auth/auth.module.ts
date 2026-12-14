import { Module } from '@nestjs/common';
import { AuthController } from './auth.controller.js';
import { AuthService } from './auth.service.js';
import { ConsoleSmsProvider, SmsProvider } from './sms.provider.js';

@Module({
  controllers: [AuthController],
  providers: [AuthService, { provide: SmsProvider, useClass: ConsoleSmsProvider }],
})
export class AuthModule {}
