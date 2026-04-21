SELECT
  UUID,
  callbackurl
FROM
  CallbackRequest
WHERE
  UUID = :UUID