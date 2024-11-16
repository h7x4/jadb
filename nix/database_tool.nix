{
  src,
  buildDartApplication,
}:
buildDartApplication {
  pname = "jadb-database-tool";
  version = "1.0.0";
  inherit src;

  autoPubspecLock = ../pubspec.lock;

  meta.mainProgram = "jadb";
}
