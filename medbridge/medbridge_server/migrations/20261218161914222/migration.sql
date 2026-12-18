BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "med_decline" ADD COLUMN "response" text;
ALTER TABLE "med_decline" ADD COLUMN "responseNote" text;
ALTER TABLE "med_decline" ADD COLUMN "respondedBy" uuid;
ALTER TABLE "med_decline" ADD COLUMN "respondedAt" timestamp without time zone;
ALTER TABLE "med_decline" ADD COLUMN "closedAt" timestamp without time zone;

--
-- MIGRATION VERSION FOR medbridge
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('medbridge', '20261218161914222', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261218161914222', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20260824182259319', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260824182259319', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261015164015382', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261015164015382', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20260924105232991', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260924105232991', "timestamp" = now();


COMMIT;
