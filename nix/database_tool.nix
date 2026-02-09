{
  src,
  buildDartApplication,
}:
buildDartApplication {
  pname = "jadb-database-tool";
  version = "1.0.0";
  inherit src;

  dartEntryPoints."bin/jadb" = "bin/jadb.dart";

  autoPubspecLock = ../pubspec.lock;

  meta.mainProgram = "jadb";
}
