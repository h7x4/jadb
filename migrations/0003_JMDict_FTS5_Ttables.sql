CREATE VIRTUAL TABLE "JMdict_KanjiElementFTS" USING FTS5(
  "reading",
  content = '',
  columnsize = 0,
  tokenize = "unicode61 remove_diacritics 0 categories 'L* M* N* P* S* Co'"
);

CREATE TRIGGER "JMdict_KanjiElement_InsertFTS"
AFTER INSERT ON "JMdict_KanjiElement"
BEGIN
  INSERT INTO "JMdict_KanjiElementFTS"("rowid", "reading")
  VALUES (NEW."elementId", split_chars(normalize_jp(NEW."reading")));
END;

CREATE TRIGGER "JMdict_KanjiElement_UpdateFTS"
AFTER UPDATE OF "elementId", "reading"
ON "JMdict_KanjiElement"
BEGIN
  INSERT INTO "JMdict_KanjiElementFTS"("JMdict_KanjiElementFTS", "rowid", "reading")
  VALUES ('delete', OLD."elementId", split_chars(normalize_jp(OLD."reading")));

  INSERT INTO "JMdict_KanjiElementFTS"("rowid", "reading")
  VALUES (NEW."elementId", split_chars(normalize_jp(NEW."reading")));
END;

CREATE TRIGGER "JMdict_KanjiElement_DeleteFTS"
AFTER DELETE ON "JMdict_KanjiElement"
BEGIN
  INSERT INTO "JMdict_KanjiElementFTS"("JMdict_KanjiElementFTS", "rowid", "reading")
  VALUES ('delete', OLD."elementId", split_chars(normalize_jp(OLD."reading")));
END;

CREATE VIRTUAL TABLE "JMdict_ReadingElementFTS" USING FTS5(
  "reading",
  content = '',
  columnsize = 0,
  tokenize = "unicode61 remove_diacritics 0 categories 'L* M* N* P* S* Co'"
);

CREATE TRIGGER "JMdict_ReadingElement_InsertFTS"
AFTER INSERT ON "JMdict_ReadingElement"
BEGIN
  INSERT INTO "JMdict_ReadingElementFTS"("rowid", "reading")
  VALUES (NEW."elementId", split_chars(normalize_jp(NEW."reading")));
END;

CREATE TRIGGER "JMdict_ReadingElement_UpdateFTS"
AFTER UPDATE OF "elementId", "reading"
ON "JMdict_ReadingElement"
BEGIN
  INSERT INTO "JMdict_ReadingElementFTS"("JMdict_ReadingElementFTS", "rowid", "reading")
  VALUES ('delete', OLD."elementId", split_chars(normalize_jp(OLD."reading")));

  INSERT INTO "JMdict_ReadingElementFTS"("rowid", "reading")
  VALUES (NEW."elementId", split_chars(normalize_jp(NEW."reading")));
END;

CREATE TRIGGER "JMdict_ReadingElement_DeleteFTS"
AFTER DELETE ON "JMdict_ReadingElement"
BEGIN
  INSERT INTO "JMdict_ReadingElementFTS"("JMdict_ReadingElementFTS", "rowid", "reading")
  VALUES ('delete', OLD."elementId", split_chars(normalize_jp(OLD."reading")));
END;

-- Every gloss is a separate row, with `senseId * 100 + orderNum` as its rowid.

CREATE VIRTUAL TABLE "JMdict_SenseGlossaryFTS" USING FTS5(
  "phrase",
  content = '',
  columnsize = 0,
  tokenize = "unicode61 remove_diacritics 2 tokenchars '+#'"
);

CREATE TRIGGER "JMdict_SenseGlossary_InsertFTS"
AFTER INSERT ON "JMdict_SenseGlossary"
BEGIN
  INSERT INTO "JMdict_SenseGlossaryFTS"("rowid", "phrase")
  VALUES (NEW."senseId" * 100 + NEW."orderNum", NEW."phrase");
END;

CREATE TRIGGER "JMdict_SenseGlossary_UpdateFTS"
AFTER UPDATE OF "senseId", "orderNum", "phrase"
ON "JMdict_SenseGlossary"
BEGIN
  INSERT INTO "JMdict_SenseGlossaryFTS"("JMdict_SenseGlossaryFTS", "rowid", "phrase")
  VALUES ('delete', OLD."senseId" * 100 + OLD."orderNum", OLD."phrase");

  INSERT INTO "JMdict_SenseGlossaryFTS"("rowid", "phrase")
  VALUES (NEW."senseId" * 100 + NEW."orderNum", NEW."phrase");
END;

CREATE TRIGGER "JMdict_SenseGlossary_DeleteFTS"
AFTER DELETE ON "JMdict_SenseGlossary"
BEGIN
  INSERT INTO "JMdict_SenseGlossaryFTS"("JMdict_SenseGlossaryFTS", "rowid", "phrase")
  VALUES ('delete', OLD."senseId" * 100 + OLD."orderNum", OLD."phrase");
END;
