CREATE TABLE "jobs" (
    "id" INTEGER NOT NULL,
    "source_path" TEXT NOT NULL,
    "status" TEXT NOT NULL,
    "attempts" INTEGER NOT NULL,
    "max_attempts" INTEGER NOT NULL,
    "signed_path" TEXT,
    "last_error" TEXT,
    "created_at" TEXT NOT NULL,
    "signed_at" TEXT NOT NULL
);