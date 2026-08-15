CREATE TABLE IF NOT EXISTS leadops_leads (
    id BIGSERIAL PRIMARY KEY,

    external_id TEXT NOT NULL,
    source TEXT NOT NULL DEFAULT 'webhook',

    name TEXT,
    email TEXT,
    phone TEXT,
    company TEXT,
    message TEXT,

    raw_payload JSONB NOT NULL DEFAULT '{}'::jsonb,

    status TEXT NOT NULL DEFAULT 'accepted',

    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT leadops_source_external_unique
        UNIQUE (source, external_id)
);

CREATE INDEX IF NOT EXISTS leadops_leads_created_at_idx
    ON leadops_leads (created_at DESC);

CREATE INDEX IF NOT EXISTS leadops_leads_email_idx
    ON leadops_leads (LOWER(email));

CREATE INDEX IF NOT EXISTS leadops_leads_status_idx
    ON leadops_leads (status);
