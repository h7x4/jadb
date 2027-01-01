CREATE TABLE "HousouKinshiYougo_Version" (
  "version" VARCHAR(10) PRIMARY KEY NOT NULL,
  "date" DATE NOT NULL,
  "hash" VARCHAR(64) NOT NULL
) WITHOUT ROWID;

CREATE TRIGGER "HousouKinshiYougo_Version_SingleRow"
BEFORE INSERT ON "HousouKinshiYougo_Version"
WHEN (SELECT COUNT(*) FROM "HousouKinshiYougo_Version") >= 1
BEGIN
    SELECT RAISE(FAIL, 'Only one row allowed in HousouKinshiYougo_Version');
END;

-- Words without a matching JMdict entry have "entryId" = NULL

CREATE TABLE "HousouKinshiYougo_Word" (
  "wordId" INTEGER PRIMARY KEY,
  "entryId" INTEGER REFERENCES "JMdict_Entry"("entryId"),
  "word" TEXT NOT NULL,
  "reading" TEXT NOT NULL,
  "wordClass" TEXT NOT NULL,
  "notes" TEXT,
  UNIQUE("word", "reading")
);

CREATE INDEX "HousouKinshiYougo_Word_byEntryId" ON "HousouKinshiYougo_Word"("entryId");

-- The senses a word refers to, if known to not be the entire entry

CREATE TABLE "HousouKinshiYougo_WordSense" (
  "wordId" INTEGER NOT NULL REFERENCES "HousouKinshiYougo_Word"("wordId"),
  "senseId" INTEGER NOT NULL REFERENCES "JMdict_Sense"("senseId"),
  PRIMARY KEY ("wordId", "senseId")
) WITHOUT ROWID;

CREATE TABLE "HousouKinshiYougo_Replacement" (
  "wordId" INTEGER NOT NULL REFERENCES "HousouKinshiYougo_Word"("wordId"),
  "orderNum" INTEGER NOT NULL,
  "entryId" INTEGER REFERENCES "JMdict_Entry"("entryId"),
  "word" TEXT NOT NULL,
  "reading" TEXT NOT NULL,
  "wordClass" TEXT NOT NULL,
  PRIMARY KEY ("wordId", "orderNum")
) WITHOUT ROWID;
