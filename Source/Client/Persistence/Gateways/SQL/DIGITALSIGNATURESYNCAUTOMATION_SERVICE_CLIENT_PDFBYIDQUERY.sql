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
WHERE id = :id