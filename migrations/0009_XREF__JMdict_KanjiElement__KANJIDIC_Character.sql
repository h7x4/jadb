-- CREATE TABLE "XREF__JMdict_KanjiElement__KANJIDIC_Character"(
--   "entryId" INTEGER NOT NULL,
--   "reading" TEXT NOT NULL,
--   "kanji" CHAR(1) NOT NULL REFERENCES "KANJIDIC_Character"("literal"),
--   PRIMARY KEY ("entryId", "reading", "kanji"),
--   FOREIGN KEY ("entryId", "reading") REFERENCES "JMdict_KanjiElement"("entryId", "reading")
-- ) WITHOUT ROWID;

-- CREATE INDEX "XREF__JMdict_KanjiElement__KANJIDIC_Character__byEntryId_byReading" ON "XREF__JMdict_KanjiElement__KANJIDIC_Character"("entryId", "reading");
-- CREATE INDEX "XREF__JMdict_KanjiElement__KANJIDIC_Character__byKanji" ON "XREF__JMdict_KanjiElement__KANJIDIC_Character"("kanji");
