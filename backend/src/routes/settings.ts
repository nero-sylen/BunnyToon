import { Hono } from 'hono';
import { z } from 'zod';
import { sql } from '../db/neon.js';
import { authMiddleware, type AuthUser } from '../middleware/auth.js';

export const settingsRoutes = new Hono<{ Variables: { user: AuthUser } }>();
settingsRoutes.use('*', authMiddleware);

const settingsSchema = z.object({
  activeSource: z.enum(['fizzo', 'wattpad', 'noveltoon']).optional(),
  readerTheme: z.enum(['light', 'sepia', 'dark']).optional(),
  fontSize: z.number().min(12).max(28).optional(),
  lineHeight: z.number().min(1.2).max(2.4).optional(),
});

settingsRoutes.get('/', async (c) => {
  const user = c.get('user');
  const rows = await sql`
    SELECT active_source, reader_theme, font_size, line_height, updated_at
    FROM user_settings
    WHERE user_id = ${user.sub}
    LIMIT 1
  `;

  if (!rows.length) {
    return c.json({
      ok: true,
      settings: {
        active_source: 'fizzo',
        reader_theme: 'light',
        font_size: 16,
        line_height: 1.7,
      },
    });
  }
  return c.json({ ok: true, settings: rows[0] });
});

settingsRoutes.put('/', async (c) => {
  const user = c.get('user');
  const body = await c.req.json().catch(() => null);
  const parsed = settingsSchema.safeParse(body);
  if (!parsed.success) {
    return c.json({ ok: false, error: 'Payload settings tidak valid' }, 400);
  }

  const d = parsed.data;
  const [row] = await sql`
    INSERT INTO user_settings (user_id, active_source, reader_theme, font_size, line_height, updated_at)
    VALUES (
      ${user.sub},
      ${d.activeSource ?? 'fizzo'},
      ${d.readerTheme ?? 'light'},
      ${d.fontSize ?? 16},
      ${d.lineHeight ?? 1.7},
      NOW()
    )
    ON CONFLICT (user_id)
    DO UPDATE SET
      active_source = COALESCE(${d.activeSource ?? null}, user_settings.active_source),
      reader_theme = COALESCE(${d.readerTheme ?? null}, user_settings.reader_theme),
      font_size = COALESCE(${d.fontSize ?? null}, user_settings.font_size),
      line_height = COALESCE(${d.lineHeight ?? null}, user_settings.line_height),
      updated_at = NOW()
    RETURNING active_source, reader_theme, font_size, line_height, updated_at
  `;
  return c.json({ ok: true, settings: row });
});
