CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email TEXT UNIQUE NOT NULL,
  username TEXT NOT NULL,
  password_hash TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS bookmarks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  source_id TEXT NOT NULL,
  novel_id TEXT NOT NULL,
  title TEXT NOT NULL,
  cover TEXT DEFAULT '',
  author TEXT DEFAULT '',
  url TEXT DEFAULT '',
  total_chapters INT DEFAULT 0,
  status TEXT DEFAULT 'Ongoing',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (user_id, source_id, novel_id)
);

CREATE INDEX IF NOT EXISTS idx_bookmarks_user ON bookmarks(user_id, created_at DESC);

CREATE TABLE IF NOT EXISTS reading_history (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  source_id TEXT NOT NULL,
  novel_id TEXT NOT NULL,
  title TEXT NOT NULL,
  cover TEXT DEFAULT '',
  chapter_id TEXT NOT NULL,
  chapter_title TEXT DEFAULT '',
  chapter_number INT DEFAULT 1,
  scroll_offset DOUBLE PRECISION DEFAULT 0,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (user_id, source_id, novel_id)
);

CREATE INDEX IF NOT EXISTS idx_history_user ON reading_history(user_id, updated_at DESC);

CREATE TABLE IF NOT EXISTS user_settings (
  user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  active_source TEXT NOT NULL DEFAULT 'fizzo',
  reader_theme TEXT NOT NULL DEFAULT 'light',
  font_size DOUBLE PRECISION NOT NULL DEFAULT 16,
  line_height DOUBLE PRECISION NOT NULL DEFAULT 1.7,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
