import { createMiddleware } from 'hono/factory';
import { verify } from 'hono/jwt';

export type AuthUser = {
  sub: string;
  email: string;
  username: string;
};

const getSecret = () => {
  const secret = process.env.JWT_SECRET;
  if (!secret || secret.length < 16) {
    throw new Error('JWT_SECRET wajib diisi (minimal 16 karakter)');
  }
  return secret;
};

export const authMiddleware = createMiddleware<{ Variables: { user: AuthUser } }>(
  async (c, next) => {
    const header = c.req.header('authorization') || '';
    if (!header.startsWith('Bearer ')) {
      return c.json({ ok: false, error: 'Unauthorized: token tidak ditemukan' }, 401);
    }

    const token = header.slice(7).trim();
    try {
      const payload = await verify(token, getSecret());
      c.set('user', {
        sub: String(payload.sub),
        email: String(payload.email || ''),
        username: String(payload.username || ''),
      });
      await next();
    } catch {
      return c.json({ ok: false, error: 'Unauthorized: token tidak valid atau expired' }, 401);
    }
  }
);
