INSERT INTO jobs_log
(
    id,
    code,
    message,
    level,
    job_id,
    ts
)
VALUES
(
    :id,
    :code,
    :message,
    :level,
    :job_id,
    CURRENT_TIMESTAMP
);