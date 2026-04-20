UPDATE jobs
SET
    status = :status,
    signed_at = :signed_at
WHERE id = :id