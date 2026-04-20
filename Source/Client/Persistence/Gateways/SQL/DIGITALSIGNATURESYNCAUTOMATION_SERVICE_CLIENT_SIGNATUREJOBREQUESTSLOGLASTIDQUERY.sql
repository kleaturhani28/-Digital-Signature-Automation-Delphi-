SELECT (IFNULL(MAX(id), 0) + 1) AS max_id
FROM jobs_log
