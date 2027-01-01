CREATE TABLE "JMdict_EntryScore" (
  "elementId" INTEGER PRIMARY KEY,
  "score" INTEGER NOT NULL,
  "common" BOOLEAN NOT NULL DEFAULT FALSE,

  "entryId" INTEGER NOT NULL GENERATED ALWAYS AS (("elementId" / 100) % 10000000) VIRTUAL,
  "type" CHAR(1) NOT NULL GENERATED ALWAYS AS (CASE
    WHEN "elementId" / 1000000000 = 0 THEN 'k'
    ELSE 'r'
  END) VIRTUAL,

  FOREIGN KEY ("entryId") REFERENCES "JMdict_Entry"("entryId")
) WITHOUT ROWID;

CREATE INDEX "JMdict_EntryScore_byEntryId_byScore_byCommon" ON "JMdict_EntryScore"("entryId", "score", "common");

-- NOTE: these views are deduplicated in order not to perform an unnecessary
--       UNION on every trigger

CREATE VIEW "JMdict_EntryScoreView_Reading" AS
SELECT
  "JMdict_ReadingElement"."entryId",
  "JMdict_ReadingElement"."elementId",
  (
    "news" IS 1
    OR "ichi" IS 1
    OR "spec" IS 1
    OR "gai" IS 1
  )
  AS "common",
  ((
    "news" IS 1
    OR "ichi" IS 1
    OR "spec" IS 1
    OR "gai" IS 1
  ) * 50)
  + (("news" IS 1) * 10)
  + (("news" IS 2) * 5)
  + (("ichi" IS 1) * 10)
  + (("ichi" IS 2) * 5)
  + (("spec" IS 1) * 10)
  + (("spec" IS 2) * 5)
  + (("gai" IS 1) * 10)
  + (("gai" IS 2) * 5)
  -- + (("orderNum" IS 0) * 20)
  + COALESCE((
    SELECT MAX(substr("jlptLevel", 2)) * 5
    FROM "JMdict_JLPTTag"
    WHERE "JMdict_JLPTTag"."entryId" = "JMdict_ReadingElement"."entryId"
  ), 0)
  AS "score"
FROM "JMdict_ReadingElement";

CREATE VIEW "JMdict_EntryScoreView_Kanji" AS
SELECT
  "JMdict_KanjiElement"."entryId",
  "JMdict_KanjiElement"."elementId",
  (
    "news" IS 1
    OR "ichi" IS 1
    OR "spec" IS 1
    OR "gai" IS 1
  )
  AS "common",
  ((
    "news" IS 1
    OR "ichi" IS 1
    OR "spec" IS 1
    OR "gai" IS 1
  ) * 50)
  + (("news" IS 1) * 10)
  + (("news" IS 2) * 5)
  + (("ichi" IS 1) * 10)
  + (("ichi" IS 2) * 5)
  + (("spec" IS 1) * 10)
  + (("spec" IS 2) * 5)
  + (("gai" IS 1) * 10)
  + (("gai" IS 2) * 5)
  -- + (("orderNum" IS 0) * 20)
  + COALESCE((
    SELECT MAX(substr("jlptLevel", 2)) * 5
    FROM "JMdict_JLPTTag"
    WHERE "JMdict_JLPTTag"."entryId" = "JMdict_KanjiElement"."entryId"
  ), 0)
  AS "score"
FROM "JMdict_KanjiElement";

CREATE VIEW "JMdict_EntryScoreView" AS
SELECT *
FROM "JMdict_EntryScoreView_Kanji"
UNION ALL
SELECT *
FROM "JMdict_EntryScoreView_Reading";


--- JMdict_ReadingElement triggers

CREATE TRIGGER "JMdict_EntryScore_Insert_JMdict_ReadingElement"
AFTER INSERT ON "JMdict_ReadingElement"
BEGIN
  INSERT INTO "JMdict_EntryScore" (
    "elementId",
    "score",
    "common"
  )
  SELECT "elementId", "score", "common"
  FROM "JMdict_EntryScoreView_Reading"
  WHERE "elementId" = NEW."elementId"
    AND "score" > 0;
END;

CREATE TRIGGER "JMdict_EntryScore_Update_JMdict_ReadingElement"
AFTER UPDATE OF "news", "ichi", "spec", "gai", "nf", "elementId"
ON "JMdict_ReadingElement"
BEGIN
  UPDATE "JMdict_EntryScore"
  SET
    "score" = "JMdict_EntryScoreView_Reading"."score",
    "common" = "JMdict_EntryScoreView_Reading"."common"
  FROM "JMdict_EntryScoreView_Reading"
  WHERE "elementId" = NEW."elementId";

  DELETE FROM "JMdict_EntryScore"
  WHERE "elementId" = NEW."elementId"
    AND "score" <= 0;
END;

CREATE TRIGGER "JMdict_EntryScore_Delete_JMdict_ReadingElement"
AFTER DELETE ON "JMdict_ReadingElement"
BEGIN
  DELETE FROM "JMdict_EntryScore"
  WHERE "elementId" = OLD."elementId";
END;

--- JMdict_KanjiElement triggers

CREATE TRIGGER "JMdict_EntryScore_Insert_JMdict_KanjiElement"
AFTER INSERT ON "JMdict_KanjiElement"
BEGIN
  INSERT INTO "JMdict_EntryScore" (
    "elementId",
    "score",
    "common"
  )
  SELECT "elementId", "score", "common"
  FROM "JMdict_EntryScoreView_Kanji"
  WHERE "elementId" = NEW."elementId"
    AND "score" > 0;
END;

CREATE TRIGGER "JMdict_EntryScore_Update_JMdict_KanjiElement"
AFTER UPDATE OF "news", "ichi", "spec", "gai", "nf", "elementId"
ON "JMdict_KanjiElement"
BEGIN
  UPDATE "JMdict_EntryScore"
  SET
    "score" = "JMdict_EntryScoreView_Kanji"."score",
    "common" = "JMdict_EntryScoreView_Kanji"."common"
  FROM "JMdict_EntryScoreView_Kanji"
  WHERE "elementId" = NEW."elementId";

  DELETE FROM "JMdict_EntryScore"
  WHERE "elementId" = NEW."elementId"
    AND "score" <= 0;
END;

CREATE TRIGGER "JMdict_EntryScore_Delete_JMdict_KanjiElement"
AFTER DELETE ON "JMdict_KanjiElement"
BEGIN
  DELETE FROM "JMdict_EntryScore"
  WHERE "elementId" = OLD."elementId";
END;

--- JMdict_JLPTTag triggers

CREATE TRIGGER "JMdict_EntryScore_Insert_JMdict_JLPTTag"
AFTER INSERT ON "JMdict_JLPTTag"
BEGIN
  INSERT INTO "JMdict_EntryScore" (
    "elementId",
    "score",
    "common"
  )
  SELECT "elementId", "score", "common"
  FROM "JMdict_EntryScoreView"
  WHERE "entryId" = NEW."entryId"
    AND "score" > 0
  ON CONFLICT ("elementId") DO UPDATE
  SET
    "score" = excluded."score",
    "common" = excluded."common";
END;

CREATE TRIGGER "JMdict_EntryScore_Update_JMdict_JLPTTag"
AFTER UPDATE OF "jlptLevel"
ON "JMdict_JLPTTag"
BEGIN
  INSERT INTO "JMdict_EntryScore" (
    "elementId",
    "score",
    "common"
  )
  SELECT "elementId", "score", "common"
  FROM "JMdict_EntryScoreView"
  WHERE "entryId" = NEW."entryId"
    AND "score" > 0
  ON CONFLICT ("elementId") DO UPDATE
  SET
    "score" = excluded."score",
    "common" = excluded."common";
END;

CREATE TRIGGER "JMdict_EntryScore_Delete_JMdict_JLPTTag"
AFTER DELETE ON "JMdict_JLPTTag"
BEGIN
  UPDATE "JMdict_EntryScore"
  SET
    "score" = "JMdict_EntryScoreView"."score",
    "common" = "JMdict_EntryScoreView"."common"
  FROM "JMdict_EntryScoreView"
  WHERE "JMdict_EntryScoreView"."entryId" = OLD."entryId"
    AND "JMdict_EntryScore"."entryId" = OLD."entryId"
    AND "JMdict_EntryScoreView"."elementId" = "JMdict_EntryScore"."elementId";

  DELETE FROM "JMdict_EntryScore"
  WHERE "entryId" = OLD."entryId"
    AND "score" <= 0;
END;
