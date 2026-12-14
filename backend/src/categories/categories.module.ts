import { Controller, Get, Injectable, Module } from '@nestjs/common';
import { Public } from '../common/auth.decorators.js';
import { PrismaService } from '../prisma/prisma.service.js';

@Injectable()
export class CategoriesService {
  constructor(private readonly prisma: PrismaService) {}

  /** Ağaç olarak: üst kategoriler ve alt kategorileri. */
  async tree() {
    const rows = await this.prisma.category.findMany({ orderBy: { sortOrder: 'asc' } });
    const map = (c: (typeof rows)[number]) => ({ id: c.id, slug: c.slug, name: c.name, nameEn: c.nameEn, icon: c.icon });
    return rows
      .filter((c) => !c.parentId)
      .map((p) => ({ ...map(p), children: rows.filter((c) => c.parentId === p.id).map(map) }));
  }
}

@Controller('categories')
export class CategoriesController {
  constructor(private readonly categories: CategoriesService) {}

  @Public()
  @Get()
  list() {
    return this.categories.tree();
  }
}

@Module({ controllers: [CategoriesController], providers: [CategoriesService] })
export class CategoriesModule {}
