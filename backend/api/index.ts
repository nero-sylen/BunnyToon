import { Hono } from 'hono';
import { cors } from 'hono/cors';
import { handle } from 'hono/vercel';
import { authRoutes } from '../src/routes/auth.js';
import { libraryRoutes } from '../src/routes/library.js';
import { settingsRoutes } from '../src/routes/settings.js';

export const config = {
  runtime: 'nodejs',
};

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

export default handle(app);
