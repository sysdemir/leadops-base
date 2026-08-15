CREATE TABLE IF NOT EXISTS leadops_runs (
    id BIGSERIAL PRIMARY KEY,

    external_id TEXT,
    source TEXT,

    result TEXT NOT NULL,
    duplicate BOOLEAN NOT NULL DEFAULT false,

    validation_errors JSONB NOT NULL DEFAULT '[]'::jsonb,

    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS leadops_runs_created_at_idx
    ON leadops_runs (created_at DESC);

CREATE INDEX IF NOT EXISTS leadops_runs_result_idx
    ON leadops_runs (result);
