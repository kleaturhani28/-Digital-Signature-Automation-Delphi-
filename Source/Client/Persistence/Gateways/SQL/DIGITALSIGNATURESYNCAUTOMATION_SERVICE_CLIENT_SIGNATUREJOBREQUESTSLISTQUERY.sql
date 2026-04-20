SELECT
    id,
    source_path AS sourcepath,
    status,
    attempts,
    max_attempts,
    signed_path,
    last_error,
    created_at,
    signed_at
FROM jobs
WHERE status = 0
ORDER BY created_at ASC;