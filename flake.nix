{
  description = "A SQLite database containing open source japanese language translation data";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";

    jmdict-src = {
      # url = "http://ftp.edrdg.org/pub/Nihongo/JMdict.gz";
      url = "http://ftp.edrdg.org/pub/Nihongo/JMdict_e.gz";
      flake = false;
    };

    jmdict-with-examples-src = {
      url = "http://ftp.edrdg.org/pub/Nihongo/JMdict_e_examp.gz";
      flake = false;
    };

    radkfile-src = {
      url = "http://ftp.edrdg.org/pub/Nihongo/radkfile.gz";
      flake = false;
    };

    kanjidic2-src = {
      url = "https://www.edrdg.org/kanjidic/kanjidic2.xml.gz";
      flake = false;
    };
  };

  outputs = {
    self,
    nixpkgs,
    jmdict-src,
    jmdict-with-examples-src,
    radkfile-src,
    kanjidic2-src
  }: let
    inherit (nixpkgs) lib;
    systems = [
      "x86_64-linux"
      "aarch64-linux"
      "x86_64-darwin"
      "aarch64-darwin"
      "armv7l-linux"
    ];

    forAllSystems = f: lib.genAttrs systems (system: let
      pkgs = import nixpkgs {
        inherit system;
        overlays = [ self.overlays.sqlite-icu-ext ];
      };
    in f system pkgs);
  in {
    apps = forAllSystems (system: pkgs: {
      default = {
        type = "app";
        program = let
          script = pkgs.writeShellApplication {
            name = "jadb-tool";

            runtimeEnv = {
              JADB_PATH = "${self.packages.${system}.database}/jadb.sqlite";
              LIBSQLITE_PATH = "${pkgs.sqlite.out}/lib/libsqlite3.so";
            };

            text = ''
              ${lib.getExe self.packages.${system}.database-tool} "$@"
            '';
          };
        in lib.getExe script;
      };

      docs = {
        type = "app";
        program = let
          inherit (self.packages.${system}) docs;
          script = pkgs.writeShellScript "host-docs" ''
            ${pkgs.python3} -m http.server -d ${docs}
          '';
        in "${script}";
      };
    });

    devShells = forAllSystems (system: pkgs: {
      default = pkgs.mkShell {
        packages = with pkgs; [
          dart
          gnumake
          lcov
          sqldiff
          sqlite-interactive-icu-ext
        ];
        env = {
          LIBSQLITE_PATH = "${pkgs.sqlite.out}/lib/libsqlite3.so";
          JADB_PATH = "result/jadb.sqlite";
          LD_LIBRARY_PATH = lib.makeLibraryPath [ pkgs.sqlite ];
        };
      };

      sqlite-debugging = pkgs.mkShell {
        packages = with pkgs; [
          sqlite-interactive-icu-ext
          sqlite-analyzer
          sqlite-web
          sqlint
          sqlfluff
        ];
      };
    });

    overlays.sqlite-icu-ext = final: prev: let
      overrideArgs = prev': {
        configureFlags = prev'.configureFlags ++ [
          "--with-icu-config=${lib.getExe' prev.icu.dev "icu-config"}"
          "--enable-icu-collations"
        ];

        buildInputs = prev'.buildInputs ++ [
          prev.icu
        ];
      };
    in {
      sqlite-icu-ext = prev.sqlite.overrideAttrs overrideArgs;
      sqlite-interactive-icu-ext = prev.sqlite-interactive.overrideAttrs overrideArgs;
    };

    packages = let
      edrdgMetadata = {
        license = [{
          shortName = "EDRDG";
          fullName = "Electronic Dictionary Research and Development Group General Dictionary Licence";
          url = "http://www.csse.monash.edu.au/~jwb/edrdg/licence.html";
        }];
        maintainers = [ lib.maintainers.h7x4 ];
        platforms = lib.platforms.all;
      };

      src = builtins.filterSource (path: type: let
        baseName = baseNameOf (toString path);
      in !(lib.any (b: b) [
          (!(lib.cleanSourceFilter path type))
          (baseName == ".github" && type == "directory")
          (baseName == ".gitea" && type == "directory")

          (baseName == "nix" && type == "directory")
          (baseName == ".envrc" && type == "regular")
          (baseName == "flake.lock" && type == "regular")
          (baseName == "flake.nix" && type == "regular")

          (baseName == ".sqlfluff" && type == "regular")
        ])) ./.;

    in forAllSystems (system: pkgs: {
      default = self.packages.${system}.database;

      filteredSource = pkgs.runCommandLocal "filtered-source" { } ''
        ln -s ${src} $out
      '';

      inherit (pkgs) sqlite-icu-ext sqlite-interactive-icu-ext;

      jmdict = pkgs.callPackage ./nix/jmdict.nix {
        inherit jmdict-src jmdict-with-examples-src edrdgMetadata;
      };

      radkfile =  pkgs.callPackage ./nix/radkfile.nix {
        inherit radkfile-src edrdgMetadata;
      };

      kanjidic2 = pkgs.callPackage ./nix/kanjidic2.nix {
        inherit kanjidic2-src edrdgMetadata;
      };

      database-tool = pkgs.callPackage ./nix/database_tool.nix {
        inherit src;
        sqlite = pkgs.sqlite-icu-ext;
      };

      database = pkgs.callPackage ./nix/database.nix {
        inherit (self.packages.${system}) database-tool jmdict radkfile kanjidic2;
        inherit src;
        sqlite = pkgs.sqlite-icu-ext;
      };

      database-wal = pkgs.callPackage ./nix/database.nix {
        inherit (self.packages.${system}) database-tool jmdict radkfile kanjidic2;
        inherit src;
        wal = true;
        sqlite = pkgs.sqlite-icu-ext;
      };

      docs = pkgs.callPackage ./nix/docs.nix {
        inherit (self.packages.${system}) database;
      };
    });
  };
}
