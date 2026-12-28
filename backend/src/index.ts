import 'dotenv/config';
import { serve } from '@hono/node-server';
import { Hono } from 'hono';
import { cors } from 'hono/cors';
import { authRoutes } from './routes/auth.js';
import { libraryRoutes } from './routes/library.js';
import { settingsRoutes } from './routes/settings.js';

const app = new Hono();

app.use('*', cors());

app.get('/health', (c) => c.json({ ok: true, service: 'bunnytoon-backend' }));

app.route('/auth', authRoutes);
app.route('/library', libraryRoutes);
app.route('/settings', settingsRoutes);

app.onError((err, c) => {
  console.error('[bunnytoon-backend]', err);
  return c.json({ ok: false, error: 'Terjadi kesalahan pada server' }, 500);
});

const port = Number(process.env.PORT || 8787);
serve({ fetch: app.fetch, port }, (info) => {
  console.log(`BunnyToon backend jalan di http://localhost:${info.port}`);
});
