import { Hono } from 'hono';
import { z } from 'zod';
import { sql } from '../db/neon.js';
import { authMiddleware, type AuthUser } from '../middleware/auth.js';

export const libraryRoutes = new Hono<{ Variables: { user: AuthUser } }>();
libraryRoutes.use('*', authMiddleware);

const bookmarkSchema = z.object({
  sourceId: z.string().min(1),
  novelId: z.string().min(1),
  title: z.string().min(1),
  cover: z.string().optional().default(''),
  author: z.string().optional().default(''),
  url: z.string().optional().default(''),
  totalChapters: z.number().int().min(0).optional().default(0),
  status: z.string().optional().default('Ongoing'),
});

const historySchema = z.object({
  sourceId: z.string().min(1),
  novelId: z.string().min(1),
  title: z.string().min(1),
  cover: z.string().optional().default(''),
  chapterId: z.string().min(1),
  chapterTitle: z.string().optional().default(''),
  chapterNumber: z.number().int().min(1).optional().default(1),
  scrollOffset: z.number().min(0).optional().default(0),
});

libraryRoutes.get('/bookmarks', async (c) => {
  const user = c.get('user');
  const rows = await sql`
    SELECT source_id, novel_id, title, cover, author, url, total_chapters, status, created_at
    FROM bookmarks
    WHERE user_id = ${user.sub}
    ORDER BY created_at DESC
  `;
  return c.json({ ok: true, items: rows });
});

libraryRoutes.post('/bookmarks', async (c) => {
  const user = c.get('user');
  const body = await c.req.json().catch(() => null);
  const parsed = bookmarkSchema.safeParse(body);
  if (!parsed.success) {
    return c.json({ ok: false, error: 'Payload bookmark tidak valid' }, 400);
  }

  const d = parsed.data;
  const [row] = await sql`
    INSERT INTO bookmarks (user_id, source_id, novel_id, title, cover, author, url, total_chapters, status)
    VALUES (${user.sub}, ${d.sourceId}, ${d.novelId}, ${d.title}, ${d.cover}, ${d.author}, ${d.url}, ${d.totalChapters}, ${d.status})
    ON CONFLICT (user_id, source_id, novel_id)
    DO UPDATE SET
      title = EXCLUDED.title,
      cover = EXCLUDED.cover,
      author = EXCLUDED.author,
      url = EXCLUDED.url,
      total_chapters = EXCLUDED.total_chapters,
      status = EXCLUDED.status
    RETURNING source_id, novel_id, title, cover, author, url, total_chapters, status, created_at
  `;
  return c.json({ ok: true, item: row }, 201);
});

libraryRoutes.delete('/bookmarks/:sourceId/:novelId', async (c) => {
  const user = c.get('user');
  const sourceId = c.req.param('sourceId');
  const novelId = c.req.param('novelId');

  await sql`
    DELETE FROM bookmarks
    WHERE user_id = ${user.sub} AND source_id = ${sourceId} AND novel_id = ${novelId}
  `;
  return c.json({ ok: true });
});

libraryRoutes.get('/history', async (c) => {
  const user = c.get('user');
  const rows = await sql`
    SELECT source_id, novel_id, title, cover, chapter_id, chapter_title, chapter_number, scroll_offset, updated_at
    FROM reading_history
    WHERE user_id = ${user.sub}
    ORDER BY updated_at DESC
    LIMIT 100
  `;
  return c.json({ ok: true, items: rows });
});

libraryRoutes.post('/history', async (c) => {
  const user = c.get('user');
  const body = await c.req.json().catch(() => null);
  const parsed = historySchema.safeParse(body);
  if (!parsed.success) {
    return c.json({ ok: false, error: 'Payload history tidak valid' }, 400);
  }

  const d = parsed.data;
  const [row] = await sql`
    INSERT INTO reading_history (user_id, source_id, novel_id, title, cover, chapter_id, chapter_title, chapter_number, scroll_offset, updated_at)
    VALUES (${user.sub}, ${d.sourceId}, ${d.novelId}, ${d.title}, ${d.cover}, ${d.chapterId}, ${d.chapterTitle}, ${d.chapterNumber}, ${d.scrollOffset}, NOW())
    ON CONFLICT (user_id, source_id, novel_id)
    DO UPDATE SET
      title = EXCLUDED.title,
      cover = EXCLUDED.cover,
      chapter_id = EXCLUDED.chapter_id,
      chapter_title = EXCLUDED.chapter_title,
      chapter_number = EXCLUDED.chapter_number,
      scroll_offset = EXCLUDED.scroll_offset,
      updated_at = NOW()
    RETURNING source_id, novel_id, title, cover, chapter_id, chapter_title, chapter_number, scroll_offset, updated_at
  `;
  return c.json({ ok: true, item: row });
});
