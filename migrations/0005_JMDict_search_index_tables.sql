CREATE TABLE JMdict_ReadingElementScore (
  "entryId" INTEGER NOT NULL,
  "reading" TEXT NOT NULL,
  "score" INTEGER NOT NULL DEFAULT 0,
  "common" BOOLEAN NOT NULL DEFAULT FALSE,
  PRIMARY KEY (entryId, reading)
) WITHOUT ROWID;

CREATE INDEX "JMdict_ReadingElementScore_byEntryId_byReading_byScore" ON "JMdict_ReadingElementScore"("entryId", "reading", "score");
CREATE INDEX "JMdict_ReadingElementScore_byScore" ON "JMdict_ReadingElementScore"("score");

CREATE VIEW "JMdict_ReadingElementScoreView" AS
SELECT
  "JMdict_ReadingElement"."entryId",
  "JMdict_ReadingElement"."reading",
  (
    "news" IS 1
    OR "ichi" IS 1
    OR "spec" IS 1
    OR "gai" IS 1
  )
  AS "common",
  ("common" * 50)
  + (("news" IS 1) * 10)
  + (("news" IS 2) * 5)
  + (("ichi" IS 1) * 10)
  + (("ichi" IS 2) * 5)
  + (("spec" IS 1) * 10)
  + (("spec" IS 2) * 5)
  + (("gai" IS 1) * 10)
  + (("gai" IS 2) * 5)
  + (("orderNum" IS 1) * 20)
  - (substr(COALESCE("JMdict_JLPTTag"."jlptLevel", 'N0'), 2) * -5)
  AS "score"
FROM "JMdict_ReadingElement"
LEFT JOIN "JMdict_JLPTTag" USING ("entryId");

-- JMdict_ReadingElement triggers

CREATE TRIGGER "JMdict_ReadingElementScore_Insert"
AFTER INSERT ON "JMdict_ReadingElement"
BEGIN
  INSERT INTO "JMdict_ReadingElementScore" (
    "entryId",
    "reading",
    "score",
    "common"
  )
  SELECT "entryId", "reading", "score", "common"
  FROM "JMdict_ReadingElementScoreView"
  WHERE "entryId" = NEW."entryId" AND "reading" = NEW."reading";
END;

CREATE TRIGGER "JMdict_ReadingElementScore_Update_JMdict_ReadingElement"
AFTER UPDATE OF "news", "ichi", "spec", "gai", "nf", "orderNum"
ON "JMdict_ReadingElement"
BEGIN
  UPDATE "JMdict_ReadingElementScore"
  SET
    "score" = "JMdict_ReadingElementScoreView"."score",
    "common" = "JMdict_ReadingElementScoreView"."common"
  FROM "JMdict_ReadingElementScoreView"
  WHERE "entryId" = NEW."entryId" AND "reading" = NEW."reading";
END;

CREATE TRIGGER "JMdict_ReadingElementScore_Delete_JMdict_ReadingElement"
AFTER DELETE ON "JMdict_ReadingElement"
BEGIN
  DELETE FROM "JMdict_ReadingElementScore"
  WHERE "entryId" = OLD."entryId" AND "reading" = OLD."reading";
END;

-- JMdict_JLPTTag triggers

CREATE TRIGGER "JMdict_ReadingElementScore_Insert_JMdict_JLPTTag"
AFTER INSERT ON "JMdict_JLPTTag"
BEGIN
  UPDATE "JMdict_ReadingElementScore"
  SET
    "score" = "JMdict_ReadingElementScoreView"."score",
    "common" = "JMdict_ReadingElementScoreView"."common"
  FROM "JMdict_ReadingElementScoreView"
  WHERE "JMdict_ReadingElementScoreView"."entryId" = NEW."entryId"
    AND "JMdict_ReadingElementScoreView"."entryId" = "JMdict_ReadingElementScore"."entryId"
    AND "JMdict_ReadingElementScoreView"."reading" = "JMdict_ReadingElementScore"."reading";
END;

CREATE TRIGGER "JMdict_ReadingElementScore_Update_JMdict_JLPTTag"
AFTER UPDATE OF "jlptLevel"
ON "JMdict_JLPTTag"
BEGIN
  UPDATE "JMdict_ReadingElementScore"
  SET
    "score" = "JMdict_ReadingElementScoreView"."score",
    "common" = "JMdict_ReadingElementScoreView"."common"
  FROM "JMdict_ReadingElementScoreView"
  WHERE "JMdict_ReadingElementScoreView"."entryId" = NEW."entryId"
    AND "JMdict_ReadingElementScoreView"."entryId" = "JMdict_ReadingElementScore"."entryId"
    AND "JMdict_ReadingElementScoreView"."reading" = "JMdict_ReadingElementScore"."reading";
END;

CREATE TRIGGER "JMdict_ReadingElementScore_Delete_JMdict_JLPTTag"
AFTER DELETE ON "JMdict_JLPTTag"
BEGIN
  UPDATE "JMdict_ReadingElementScore"
  SET
    "score" = "JMdict_ReadingElementScoreView"."score",
    "common" = "JMdict_ReadingElementScoreView"."common"
  FROM "JMdict_ReadingElementScoreView"
  WHERE "JMdict_ReadingElementScoreView"."entryId" = NEW."entryId"
    AND "JMdict_ReadingElementScoreView"."entryId" = "JMdict_ReadingElementScore"."entryId"
    AND "JMdict_ReadingElementScoreView"."reading" = "JMdict_ReadingElementScore"."reading";
END;

---

CREATE TABLE JMdict_KanjiElementScore (
  "entryId" INTEGER NOT NULL,
  "reading" TEXT NOT NULL,
  "score" INTEGER NOT NULL DEFAULT 0,
  "common" BOOLEAN NOT NULL DEFAULT FALSE,
  PRIMARY KEY (entryId, reading)
) WITHOUT ROWID;

CREATE INDEX "JMdict_KanjiElementScore_byEntryId_byReading_byScore" ON "JMdict_KanjiElementScore"("entryId", "reading", "score");
CREATE INDEX "JMdict_KanjiElementScore_byScore" ON "JMdict_KanjiElementScore"("score");

CREATE VIEW "JMdict_KanjiElementScoreView" AS
SELECT
  "JMdict_KanjiElement"."entryId",
  "JMdict_KanjiElement"."reading",
  (
    "news" IS 1
    OR "ichi" IS 1
    OR "spec" IS 1
    OR "gai" IS 1
  )
  AS "common",
  ("common" * 50)
  + (("news" IS 1) * 10)
  + (("news" IS 2) * 5)
  + (("ichi" IS 1) * 10)
  + (("ichi" IS 2) * 5)
  + (("spec" IS 1) * 10)
  + (("spec" IS 2) * 5)
  + (("gai" IS 1) * 10)
  + (("gai" IS 2) * 5)
  + (("orderNum" IS 1) * 20)
  - (substr(COALESCE("JMdict_JLPTTag"."jlptLevel", 'N0'), 2) * -5)
  AS "score"
FROM "JMdict_KanjiElement"
LEFT JOIN "JMdict_JLPTTag" USING ("entryId");

-- JMdict_KanjiElement triggers

CREATE TRIGGER "JMdict_KanjiElementScore_Insert"
AFTER INSERT ON "JMdict_KanjiElement"
BEGIN
  INSERT INTO "JMdict_KanjiElementScore" (
    "entryId",
    "reading",
    "score",
    "common"
  )
  SELECT "entryId", "reading", "score", "common"
  FROM "JMdict_KanjiElementScoreView"
  WHERE "entryId" = NEW."entryId" AND "reading" = NEW."reading";
END;

CREATE TRIGGER "JMdict_KanjiElementScore_Update_JMdict_KanjiElement"
AFTER UPDATE OF "news", "ichi", "spec", "gai", "nf", "orderNum"
ON "JMdict_KanjiElement"
BEGIN
  UPDATE "JMdict_KanjiElementScore"
  SET
    "score" = "JMdict_KanjiElementScoreView"."score",
    "common" = "JMdict_KanjiElementScoreView"."common"
  FROM "JMdict_KanjiElementScoreView"
  WHERE "entryId" = NEW."entryId" AND "reading" = NEW."reading";
END;

CREATE TRIGGER "JMdict_KanjiElementScore_Delete_JMdict_KanjiElement"
AFTER DELETE ON "JMdict_KanjiElement"
BEGIN
  DELETE FROM "JMdict_KanjiElementScore"
  WHERE "entryId" = OLD."entryId" AND "reading" = OLD."reading";
END;

-- JMdict_JLPTTag triggers

CREATE TRIGGER "JMdict_KanjiElementScore_Insert_JMdict_JLPTTag"
AFTER INSERT ON "JMdict_JLPTTag"
BEGIN
  UPDATE "JMdict_KanjiElementScore"
  SET
    "score" = "JMdict_KanjiElementScoreView"."score",
    "common" = "JMdict_KanjiElementScoreView"."common"
  FROM "JMdict_KanjiElementScoreView"
  WHERE "JMdict_KanjiElementScoreView"."entryId" = NEW."entryId"
    AND "JMdict_KanjiElementScoreView"."entryId" = "JMdict_KanjiElementScore"."entryId"
    AND "JMdict_KanjiElementScoreView"."reading" = "JMdict_KanjiElementScore"."reading";
END;

CREATE TRIGGER "JMdict_KanjiElementScore_Update_JMdict_JLPTTag"
AFTER UPDATE OF "jlptLevel"
ON "JMdict_JLPTTag"
BEGIN
  UPDATE "JMdict_KanjiElementScore"
  SET
    "score" = "JMdict_KanjiElementScoreView"."score",
    "common" = "JMdict_KanjiElementScoreView"."common"
  FROM "JMdict_KanjiElementScoreView"
  WHERE "JMdict_KanjiElementScoreView"."entryId" = NEW."entryId"
    AND "JMdict_KanjiElementScoreView"."entryId" = "JMdict_KanjiElementScore"."entryId"
    AND "JMdict_KanjiElementScoreView"."reading" = "JMdict_KanjiElementScore"."reading";
END;

CREATE TRIGGER "JMdict_KanjiElementScore_Delete_JMdict_JLPTTag"
AFTER DELETE ON "JMdict_JLPTTag"
BEGIN
  UPDATE "JMdict_KanjiElementScore"
  SET
    "score" = "JMdict_KanjiElementScoreView"."score",
    "common" = "JMdict_KanjiElementScoreView"."common"
  FROM "JMdict_KanjiElementScoreView"
  WHERE "JMdict_KanjiElementScoreView"."entryId" = NEW."entryId"
    AND "JMdict_KanjiElementScoreView"."entryId" = "JMdict_KanjiElementScore"."entryId"
    AND "JMdict_KanjiElementScoreView"."reading" = "JMdict_KanjiElementScore"."reading";
END;
