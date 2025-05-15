CREATE VIRTUAL TABLE "JMdict_KanjiElementFTS" USING FTS5("entryId" UNINDEXED, "reading");

CREATE TRIGGER "JMdict_KanjiElement_InsertFTS"
AFTER INSERT ON "JMdict_KanjiElement"
BEGIN
  INSERT INTO "JMdict_KanjiElementFTS"("entryId", "reading")
  VALUES (NEW."entryId", NEW."reading");
END;

CREATE TRIGGER "JMdict_KanjiElement_UpdateFTS"
AFTER UPDATE OF "entryId", "reading"
ON "JMdict_KanjiElement"
BEGIN
  UPDATE "JMdict_KanjiElementFTS"
  SET
    "entryId" = NEW."entryId",
    "reading" = NEW."reading"
  WHERE "entryId" = OLD."entryId";
END;

CREATE TRIGGER "JMdict_KanjiElement_DeleteFTS"
AFTER DELETE ON "JMdict_KanjiElement"
BEGIN
  DELETE FROM "JMdict_KanjiElementFTS"
  WHERE "entryId" = OLD."entryId";
END;



CREATE VIRTUAL TABLE "JMdict_ReadingElementFTS" USING FTS5("entryId" UNINDEXED, "reading");

CREATE TRIGGER "JMdict_ReadingElement_InsertFTS"
AFTER INSERT ON "JMdict_ReadingElement"
BEGIN
  INSERT INTO "JMdict_ReadingElementFTS"("entryId", "reading")
  VALUES (NEW."entryId", NEW."reading");
END;

CREATE TRIGGER "JMdict_ReadingElement_UpdateFTS"
AFTER UPDATE OF "entryId", "reading"
ON "JMdict_ReadingElement"
BEGIN
  UPDATE "JMdict_ReadingElementFTS"
  SET
    "entryId" = NEW."entryId",
    "reading" = NEW."reading"
  WHERE "entryId" = OLD."entryId";
END;

CREATE TRIGGER "JMdict_ReadingElement_DeleteFTS"
AFTER DELETE ON "JMdict_ReadingElement"
BEGIN
  DELETE FROM "JMdict_ReadingElementFTS"
  WHERE "entryId" = OLD."entryId";
END;
