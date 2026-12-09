-- Hemingway Kayak - tokens de dispositivo para notificaciones push (FCM)

CREATE TABLE IF NOT EXISTS push_tokens (
	token TEXT PRIMARY KEY,
	user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
	platform TEXT NOT NULL DEFAULT 'android',
	created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
	updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_push_tokens_user ON push_tokens(user_id);