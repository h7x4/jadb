{
  lib,
  stdenv,
  fetchFromSourcehut,
  cmake,
  pkg-config,
  icu,
  sqlite,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fts5-icu-tokenizer";
  version = "5.5";
  src = fetchFromSourcehut {
    vc = "hg";
    owner = "~cwt";
    repo = "fts5-icu-tokenizer";
    rev = "v${finalAttrs.version}";
    hash = "sha256-7Klsu9d1sY+W0buo6kwYdCyDA/u2dBTgu6WuttomTBo=";
  };

  patches = [
    ./0001-provide-sqlite-externally.patch
  ];

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    icu
    sqlite
  ];

  cmakeFlags = [
    (lib.cmakeFeature "LOCALE" "ja")
    (lib.cmakeFeature "API_VERSION" "v2")
  ];
})
