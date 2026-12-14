import { ArgumentsHost, Catch, ExceptionFilter, HttpException, HttpStatus, Logger } from '@nestjs/common';
import type { Response } from 'express';

const DEFAULT_CODES: Record<number, string> = {
  400: 'VALIDATION_FAILED', 401: 'AUTH_REQUIRED', 403: 'FORBIDDEN', 404: 'NOT_FOUND',
  409: 'CONFLICT', 429: 'RATE_LIMITED',
};

/**
 * Tüm hatalar tek biçimde döner: { statusCode, code, message, details? }.
 * İstemci `code` alanına göre kendi dilinde mesaj gösterir; `message` Türkçe yedektir.
 */
@Catch()
export class HttpErrorFilter implements ExceptionFilter {
  private readonly logger = new Logger('HttpError');

  catch(exception: unknown, host: ArgumentsHost) {
    const res = host.switchToHttp().getResponse<Response>();
    if (!(exception instanceof HttpException)) {
      this.logger.error(exception instanceof Error ? exception.stack : String(exception));
      res.status(500).json({ statusCode: 500, code: 'INTERNAL', message: 'Beklenmeyen bir hata oluştu.' });
      return;
    }
    const status = exception.getStatus();
    const body = exception.getResponse();
    const obj = typeof body === 'object' && body !== null ? (body as Record<string, unknown>) : { message: body };
    const { code, message, statusCode: _s, error: _e, ...rest } = obj;
    const details = Array.isArray(message) ? message : undefined;
    res.status(status).json({
      statusCode: status,
      code: typeof code === 'string' ? code : (DEFAULT_CODES[status] ?? HttpStatus[status] ?? 'ERROR'),
      message: details ? 'Gönderilen bilgiler geçersiz.' : (typeof message === 'string' ? message : exception.message),
      ...(details ? { details } : {}),
      ...rest,
    });
  }
}
