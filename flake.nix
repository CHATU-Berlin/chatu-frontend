{
  description = "Flutter";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    hugo-book = {
      url = "github:alex-shpak/hugo-book";
      flake = false;
    };
  };
  outputs =
    { self, nixpkgs, ... }@inputs:
    let
      lastModifiedDate = self.lastModifiedDate or self.lastModified or "19700101";
      version = builtins.substring 0 8 lastModifiedDate;
      supportedSystems = [
        "x86_64-linux"
        "x86_64-darwin"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
      nixpkgsFor = forAllSystems (
        system:
        import nixpkgs {
          inherit system;
          config = {
            android_sdk.accept_license = true;
            allowUnfree = true;
          };
        }
      );
      flutterSetup =
        { pkgs }:
        rec {
          buildToolsVersions = "34.0.0";
          androidComposition = pkgs.androidenv.composeAndroidPackages {
            cmakeVersions = [ "3.22.1" ];
            includeNDK = true;
            ndkVersions = [
              "27.0.12077973"
              "26.3.11579264"
            ];
            toolsVersion = "26.1.1";
            platformToolsVersion = "36.0.0";
            buildToolsVersions = [
              buildToolsVersions
              "30.0.3"
            ];
            platformVersions = [
              "35"
              "34"
            ];
            abiVersions = [
              "armeabi-v7a"
              "arm64-v8a"
            ];
            extraLicenses = [
              "android-googletv-license"
              "android-sdk-arm-dbt-license"
              "android-sdk-license"
              "android-sdk-preview-license"
              "google-gdk-license"
              "intel-android-extra-license"
              "intel-android-sysimage-license"
              "mips-android-sysimage-license"
            ];
          };
          androidSdk = androidComposition.androidsdk;
        };
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgsFor.${system};
          flutterEnv = flutterSetup { inherit pkgs; };

          server-systemd =
            {
              addresses ? [ "localhost:8080" ],
            }:
            pkgs.writeTextFile {
              name = "chatu-server.service";
              text = ''
                [Unit]
                Description=Chatu Server
                After=network.target

                [Service]
                ExecStart=${server-bin}/bin/chatu-server --path=${client-web} ${
                  builtins.concatStringsSep " " (map (x: "--address=" + x) addresses)
                }
                Restart=on-failure

                [Install]
                WantedBy=multi-user.target
              '';
            };

          docs = derivation {
            name = "docs";
            inherit system;
            src = ./.;

            builder = pkgs.writeShellScript "builder.sh" ''
              ${pkgs.coreutils}/bin/cp -r $src/hugo.yaml $src/content .

              ${pkgs.coreutils}/bin/mkdir -p themes
              ${pkgs.coreutils}/bin/cp -r ${inputs.hugo-book} themes/hugo-book

              ${pkgs.hugo}/bin/hugo --noBuildLock --minify --buildFuture --destination $out

              ${pkgs.findutils}/bin/find $out -type f -regex '.*\.\(htm\|html\|xml\|txt\|text\|js\|css\|svg\)$' -exec ${pkgs.gzip}/bin/gzip --keep --best {} \;
              ${pkgs.findutils}/bin/find $out -type f -regex '.*\.\(htm\|html\|xml\|txt\|text\|js\|css\|svg\)$' -exec ${pkgs.brotli}/bin/brotli --keep --best {} \;
            '';
          };

          client-linux = pkgs.flutter.buildFlutterApplication rec {
            pname = "chatu";
            version = "0.0.1";

            preBuild = "flutter gen-l10n";

            targetFlutterPlatform = "linux";

            src = ./.;
            autoPubspecLock = src + "/pubspec.lock";
          };

          server-bin = pkgs.buildGoModule rec {
            pname = "chatu-server";
            name = pname;

            src = ./server;
            vendorHash = "sha256-23eBkSoD20d4WC4v7K3uEo7NKMCpVSerPo54yoCqmls=";
            ldflags = [
              "-s"
              "-w"
            ];

            env = {
              CGO_ENABLED = 0;
            };

            postInstall = ''
              ${pkgs.coreutils}/bin/mv $out/bin/cmd $out/bin/chatu-server
            '';
          };

          client-web = pkgs.flutter.buildFlutterApplication rec {
            pname = "chatu";
            version = "0.0.1";

            preBuild = "flutter gen-l10n";

            postBuild = ''
              ${pkgs.findutils}/bin/find . -type f -regex '.*\.\(htm\|html\|xml\|txt\|text\|js\|css\|svg\|wasm\|symbols\|ttf\|otf\|frag\|bin\)$' -exec ${pkgs.gzip}/bin/gzip --keep --best {} \;
              ${pkgs.findutils}/bin/find . -type f -regex '.*\.\(htm\|html\|xml\|txt\|text\|js\|css\|svg\|wasm\|symbols\|ttf\|otf\|frag\|bin\)$' -exec ${pkgs.brotli}/bin/brotli --keep --best {} \;
            '';

            targetFlutterPlatform = "web";

            src = ./.;
            autoPubspecLock = src + "/pubspec.lock";
          };
        in
        with pkgs;
        {
          inherit
            server-bin
            client-web
            client-linux
            docs
            ;

          server-systemd = lib.makeOverridable server-systemd { };
        }
      );

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgsFor.${system};
          flutterEnv = flutterSetup { inherit pkgs; };
        in
        {
          default = pkgs.mkShell {
            CHROME_EXECUTABLE = "${pkgs.chromium}/bin/chromium";
            GRADLE_OPTS = "-Dorg.gradle.project.android.aapt2FromMavenOverride=${flutterEnv.androidSdk}/libexec/android-sdk/build-tools/${flutterEnv.buildToolsVersions}/aapt2";
            shellHook = ''
              export ANDROID_SDK_ROOT=$(${pkgs.coreutils}/bin/mktemp -d)
              ${pkgs.coreutils}/bin/cp -rf ${flutterEnv.androidSdk}/libexec/android-sdk/* $ANDROID_SDK_ROOT/
            '';
            buildInputs = with pkgs; [
              go
              gopls
              gotools
              go-tools
              golangci-lint
              goreleaser
              go-junit-report
              gocover-cobertura
              scip
              scip-go
              flutterEnv.androidSdk
              flutter
              jdk17
              nixfmt-rfc-style
              hugo
            ];
          };
        }
      );

      formatter = forAllSystems (
        system:
        let
          pkgs = nixpkgsFor.${system};
        in
        pkgs.nixfmt-tree
      );
    };
}
