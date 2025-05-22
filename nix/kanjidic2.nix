{
  stdenvNoCC,
  kanjidic2-src,
  xmlformat,
  gzip,
  edrdgMetadata,
}:
stdenvNoCC.mkDerivation {
  name = "kanjidic2";

  src = kanjidic2-src;
  dontUnpack = true;

  nativeBuildInputs = [
    gzip
    xmlformat
  ];

  buildPhase = ''
    runHook preBuild

    gzip -dkc "${kanjidic2-src}" > kanjidic2.xml
    xmlformat -i kanjidic2.xml

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dt "$out" kanjidic2.xml

    runHook postInstall
  '';

  meta = edrdgMetadata // {
    description = "A consolidated XML-format kanji database";
    homepage = "https://www.edrdg.org/kanjidic/kanjd2index_legacy.html";
  };
}
