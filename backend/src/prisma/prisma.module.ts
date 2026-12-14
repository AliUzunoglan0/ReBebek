import { Global, Module } from '@nestjs/common';
import { PrismaService } from './prisma.service.js';

// Veritabanı istemcisi altyapıdır; her özellik modülüne tek tek eklememek için global.
@Global()
@Module({ providers: [PrismaService], exports: [PrismaService] })
export class PrismaModule {}
