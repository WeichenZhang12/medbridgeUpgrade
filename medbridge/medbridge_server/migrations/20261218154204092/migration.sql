BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "med_decline" (
    "id" bigserial PRIMARY KEY,
    "patientId" bigint NOT NULL,
    "planItemId" bigint NOT NULL,
    "reason" text NOT NULL,
    "note" text,
    "questionId" bigint,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "undoneAt" timestamp without time zone
);

-- Indexes
CREATE INDEX "med_decline_item_idx" ON "med_decline" USING btree ("planItemId");
CREATE INDEX "med_decline_patient_idx" ON "med_decline" USING btree ("patientId");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "med_decline"
    ADD CONSTRAINT "med_decline_fk_0"
    FOREIGN KEY("patientId")
    REFERENCES "patient"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "med_decline"
    ADD CONSTRAINT "med_decline_fk_1"
    FOREIGN KEY("planItemId")
    REFERENCES "plan_item"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR medbridge
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('medbridge', '20261218154204092', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261218154204092', "timestamp" = now();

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
