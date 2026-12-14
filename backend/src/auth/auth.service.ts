import { BadRequestException, ConflictException, Injectable, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { ConfigService } from '@nestjs/config';
import * as argon2 from 'argon2';
import { createHash, randomBytes, randomInt } from 'node:crypto';
import { PrismaService } from '../prisma/prisma.service.js';
import { SmsProvider } from './sms.provider.js';
import type { LoginBody, RegisterBody } from './auth.schemas.js';

const REFRESH_DAYS = 30;
const PHONE_CODE_MINUTES = 5;
const PHONE_CODE_MAX_ATTEMPTS = 5;

const sha256 = (v: string) => createHash('sha256').update(v).digest('hex');

@Injectable()
export class AuthService {
  // Bilinmeyen e-postada da aynı sürede yanıt vermek için kullanılan sahte hash.
  private readonly dummyHash = argon2.hash('rebebek-timing-equaliser');

  constructor(
    private readonly prisma: PrismaService,
    private readonly jwt: JwtService,
    private readonly sms: SmsProvider,
    private readonly config: ConfigService,
  ) {}

  async register(body: RegisterBody) {
    const exists = await this.prisma.user.findUnique({ where: { email: body.email }, select: { id: true } });
    if (exists) throw new ConflictException({ code: 'EMAIL_TAKEN', message: 'Bu e-posta ile kayıtlı bir hesap var.' });
    const user = await this.prisma.user.create({
      data: { email: body.email, name: body.name, passwordHash: await argon2.hash(body.password) },
    });
    return this.issueTokens(user.id);
  }

  async login(body: LoginBody) {
    const user = await this.prisma.user.findUnique({ where: { email: body.email } });
    const ok = await argon2.verify(user?.passwordHash ?? (await this.dummyHash), body.password);
    if (!user || !user.passwordHash || !ok) {
      throw new UnauthorizedException({ code: 'BAD_CREDENTIALS', message: 'E-posta veya şifre hatalı.' });
    }
    if (user.status !== 'ACTIVE') {
      throw new UnauthorizedException({ code: 'ACCOUNT_BANNED', message: 'Hesabınız askıya alındı.' });
    }
    return this.issueTokens(user.id);
  }

  /** Yenileme belirteci tek kullanımlıktır: her kullanımda yenisi verilir. */
  async refresh(refreshToken: string) {
    const token = await this.prisma.refreshToken.findUnique({ where: { tokenHash: sha256(refreshToken) } });
    if (!token || token.revokedAt || token.expiresAt < new Date()) {
      throw new UnauthorizedException({ code: 'TOKEN_INVALID', message: 'Oturum süresi doldu.' });
    }
    const revoked = await this.prisma.refreshToken.updateMany({
      where: { id: token.id, revokedAt: null },
      data: { revokedAt: new Date() },
    });
    if (revoked.count === 0) throw new UnauthorizedException({ code: 'TOKEN_INVALID', message: 'Oturum süresi doldu.' });
    return this.issueTokens(token.userId);
  }

  async logout(refreshToken: string) {
    await this.prisma.refreshToken.updateMany({
      where: { tokenHash: sha256(refreshToken), revokedAt: null },
      data: { revokedAt: new Date() },
    });
  }

  async sendPhoneCode(userId: string, phone: string) {
    const taken = await this.prisma.user.findFirst({ where: { phone, phoneVerified: true, NOT: { id: userId } } });
    if (taken) throw new ConflictException({ code: 'PHONE_TAKEN', message: 'Bu numara başka bir hesapta kayıtlı.' });
    const code = String(randomInt(0, 1_000_000)).padStart(6, '0');
    await this.prisma.phoneCode.deleteMany({ where: { userId } });
    await this.prisma.phoneCode.create({
      data: { userId, phone, codeHash: sha256(code), expiresAt: new Date(Date.now() + PHONE_CODE_MINUTES * 60_000) },
    });
    await this.sms.send(phone, `ReBebek doğrulama kodunuz: ${code}`);
    // Geliştirme ortamında kod yanıtta döner; üretimde asla.
    return this.config.get('NODE_ENV') === 'production' ? { sent: true } : { sent: true, devCode: code };
  }

  async verifyPhone(userId: string, phone: string, code: string) {
    const entry = await this.prisma.phoneCode.findFirst({ where: { userId, phone }, orderBy: { createdAt: 'desc' } });
    const invalid = () => new BadRequestException({ code: 'CODE_INVALID', message: 'Kod hatalı veya süresi dolmuş.' });
    if (!entry || entry.expiresAt < new Date() || entry.attempts >= PHONE_CODE_MAX_ATTEMPTS) throw invalid();
    if (entry.codeHash !== sha256(code)) {
      await this.prisma.phoneCode.update({ where: { id: entry.id }, data: { attempts: { increment: 1 } } });
      throw invalid();
    }
    await this.prisma.$transaction([
      this.prisma.phoneCode.deleteMany({ where: { userId } }),
      this.prisma.user.update({ where: { id: userId }, data: { phone, phoneVerified: true } }),
    ]);
    return { phoneVerified: true };
  }

  private async issueTokens(userId: string) {
    const refreshToken = randomBytes(32).toString('base64url');
    await this.prisma.refreshToken.create({
      data: { userId, tokenHash: sha256(refreshToken), expiresAt: new Date(Date.now() + REFRESH_DAYS * 86_400_000) },
    });
    const accessToken = await this.jwt.signAsync({ sub: userId });
    return { accessToken, refreshToken, expiresIn: 900 };
  }
}
