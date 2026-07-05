import { parse } from 'yaml';

export interface PageConfig {
  slug: string;
  title: string;
  description?: string;
  brand?: { name?: string; href?: string };
  theme?: {
    accent?: string;
    accentFg?: string;
    dark?: boolean;
  };
  sections: Array<Record<string, any> & { type: string }>;
}

const files = import.meta.glob('../../content/pages/*.{yaml,yml}', {
  query: '?raw',
  import: 'default',
  eager: true,
});

export function loadPages(): PageConfig[] {
  return Object.entries(files).map(([path, raw]) => {
    const page = parse(raw as string) as PageConfig;
    if (!page || typeof page !== 'object') {
      throw new Error(`Invalid page config: ${path}`);
    }
    if (!page.slug) {
      page.slug = path.split('/').pop()!.replace(/\.ya?ml$/, '');
    }
    if (!Array.isArray(page.sections)) {
      throw new Error(`Page config ${path} has no sections array`);
    }
    return page;
  });
}
