import { Hono } from 'hono';
import { sign } from 'hono/jwt';
import bcrypt from 'bcryptjs';
import { z } from 'zod';
import { sql } from '../db/neon.js';
import { authMiddleware, type AuthUser } from '../middleware/auth.js';

export const authRoutes = new Hono<{ Variables: { user: AuthUser } }>();

const registerSchema = z.object({
  email: z.string().email(),
  username: z.string().min(2).max(40),
  password: z.string().min(6).max(100),
});

const loginSchema = z.object({
  email: z.string().email(),
  password: z.string().min(1),
});

const getSecret = () => {
  const secret = process.env.JWT_SECRET;
  if (!secret || secret.length < 16) {
    throw new Error('JWT_SECRET wajib diisi (minimal 16 karakter)');
  }
  return secret;
};

async function createToken(user: { id: string; email: string; username: string }) {
  const now = Math.floor(Date.now() / 1000);
  return sign(
    {
      sub: user.id,
      email: user.email,
      username: user.username,
      iat: now,
      exp: now + 60 * 60 * 24 * 30, // 30 hari
    },
    getSecret()
  );
}

authRoutes.post('/register', async (c) => {
  const body = await c.req.json().catch(() => null);
  const parsed = registerSchema.safeParse(body);
  if (!parsed.success) {
    return c.json({ ok: false, error: 'Input tidak valid', details: parsed.error.flatten() }, 400);
  }

  const email = parsed.data.email.toLowerCase().trim();
  const username = parsed.data.username.trim();
  const passwordHash = await bcrypt.hash(parsed.data.password, 10);

  const existing = await sql`SELECT id FROM users WHERE email = ${email} LIMIT 1`;
  if (existing.length > 0) {
    return c.json({ ok: false, error: 'Email sudah terdaftar' }, 409);
  }

  const [user] = await sql`
    INSERT INTO users (email, username, password_hash)
    VALUES (${email}, ${username}, ${passwordHash})
    RETURNING id, email, username, created_at
  `;

  await sql`
    INSERT INTO user_settings (user_id)
    VALUES (${user.id})
    ON CONFLICT (user_id) DO NOTHING
  `;

  const token = await createToken({
    id: String(user.id),
    email: String(user.email),
    username: String(user.username),
  });

  return c.json({
    ok: true,
    token,
    user: { id: user.id, email: user.email, username: user.username },
  }, 201);
});

authRoutes.post('/login', async (c) => {
  const body = await c.req.json().catch(() => null);
  const parsed = loginSchema.safeParse(body);
  if (!parsed.success) {
    return c.json({ ok: false, error: 'Email dan password wajib diisi' }, 400);
  }

  const email = parsed.data.email.toLowerCase().trim();
  const [user] = await sql`
    SELECT id, email, username, password_hash
    FROM users
    WHERE email = ${email}
    LIMIT 1
  `;

  if (!user) {
    return c.json({ ok: false, error: 'Email atau password salah' }, 401);
  }

  const valid = await bcrypt.compare(parsed.data.password, String(user.password_hash));
  if (!valid) {
    return c.json({ ok: false, error: 'Email atau password salah' }, 401);
  }

  const token = await createToken({
    id: String(user.id),
    email: String(user.email),
    username: String(user.username),
  });

  return c.json({
    ok: true,
    token,
    user: { id: user.id, email: user.email, username: user.username },
  });
});

authRoutes.get('/me', authMiddleware, async (c) => {
  const user = c.get('user');
  return c.json({
    ok: true,
    user: { id: user.sub, email: user.email, username: user.username },
  });
});
