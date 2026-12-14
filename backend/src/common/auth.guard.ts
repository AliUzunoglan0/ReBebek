import { CanActivate, ExecutionContext, ForbiddenException, Injectable, UnauthorizedException } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { JwtService } from '@nestjs/jwt';
import type { Role } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service.js';
import { IS_PUBLIC, ROLES, type AuthUser } from './auth.decorators.js';

/** Global koruma: her uç nokta varsayılan olarak giriş ister; @Public() ile açılır, @Roles() ile daraltılır. */
@Injectable()
export class AuthGuard implements CanActivate {
  constructor(
    private readonly reflector: Reflector,
    private readonly jwt: JwtService,
    private readonly prisma: PrismaService,
  ) {}

  async canActivate(ctx: ExecutionContext): Promise<boolean> {
    const req = ctx.switchToHttp().getRequest();
    const isPublic = this.reflector.getAllAndOverride<boolean>(IS_PUBLIC, [ctx.getHandler(), ctx.getClass()]);
    const user = await this.resolveUser(req.headers?.authorization);
    if (user) req.user = user;

    if (isPublic) return true;
    if (!user) throw new UnauthorizedException({ code: 'AUTH_REQUIRED', message: 'Giriş yapmalısınız.' });

    const roles = this.reflector.getAllAndOverride<Role[] | undefined>(ROLES, [ctx.getHandler(), ctx.getClass()]);
    if (roles?.length && !roles.includes(user.role)) {
      throw new ForbiddenException({ code: 'FORBIDDEN', message: 'Bu işlem için yetkiniz yok.' });
    }
    return true;
  }

  private async resolveUser(header?: string): Promise<AuthUser | undefined> {
    if (!header?.startsWith('Bearer ')) return undefined;
    let sub: string;
    try {
      sub = (await this.jwt.verifyAsync<{ sub: string }>(header.slice(7))).sub;
    } catch {
      throw new UnauthorizedException({ code: 'TOKEN_INVALID', message: 'Oturum süresi doldu.' });
    }
    // Engellenen kullanıcının eski belirteci de geçersiz olsun diye her istekte durum kontrol edilir.
    const user = await this.prisma.user.findUnique({ where: { id: sub }, select: { id: true, role: true, status: true } });
    if (!user || user.status !== 'ACTIVE') {
      throw new UnauthorizedException({ code: 'TOKEN_INVALID', message: 'Oturum geçersiz.' });
    }
    return { id: user.id, role: user.role };
  }
}
