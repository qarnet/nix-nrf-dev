# Repository-owned nrfutil composition. Nixpkgs supplies the versioned core;
# this module fixes sdk-manager at 1.17.0 because consumer Nixpkgs revisions
# carry incompatible extension versions. The Nordic archive URL names its
# version and fetchurl verifies its content before any binary is installed.
{pkgs}: let
  sdkManagerVersion = "1.17.0";
  assets = {
    x86_64-linux = {
      triplet = "x86_64-unknown-linux-gnu";
      hash = "sha256-VpfvHy1Dg+DboCJL1rCYxjrc88TxS5UwTPvFF0eI4v0=";
    };
    aarch64-linux = {
      triplet = "aarch64-unknown-linux-gnu";
      hash = "sha256-J7VGzQACQDLkrn3WxlEXo3ZtTyhLO94Ls5YaKViXYbY=";
    };
  };
  asset =
    assets.${pkgs.stdenv.hostPlatform.system}
      or (throw "nrfutil: no pinned sdk-manager asset for ${pkgs.stdenv.hostPlatform.system}");

  # Nixpkgs#580434: curl 8.23 rejects fetchurl's resume flag on SEGGER's
  # license POST. Keep the upstream URL, form and fixed hash for both hosts.
  jlink = pkgs.segger-jlink-headless.override {
    fetchurl = args:
      if (args.curlOpts or "") != "--data accept_license_agreement=accepted"
      then pkgs.fetchurl args
      else
        pkgs.runCommand (baseNameOf args.url) {
          nativeBuildInputs = [pkgs.curl];
          SSL_CERT_FILE = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
          outputHash = args.hash;
          outputHashMode = "flat";
          inherit (args) url;
        } ''
          curl --fail --location --retry 3 ${args.curlOpts} "$url" --output "$out"
        '';
  };

  sdkManager = pkgs.stdenvNoCC.mkDerivation {
    pname = "nrfutil-sdk-manager";
    version = sdkManagerVersion;

    src = pkgs.fetchurl {
      url = "https://files.nordicsemi.com/artifactory/swtools/external/nrfutil/packages/nrfutil-sdk-manager/nrfutil-sdk-manager-${asset.triplet}-${sdkManagerVersion}.tar.gz";
      inherit (asset) hash;
    };

    nativeBuildInputs = [pkgs.autoPatchelfHook];
    buildInputs = [
      pkgs.libusb1
      jlink
      pkgs.xz
      pkgs.zlib
      pkgs.gcc.cc.lib
    ];

    dontConfigure = true;
    dontBuild = true;

    installPhase = ''
      runHook preInstall

      mkdir -p "$out"
      mv data/* "$out/"

      runHook postInstall
    '';

    doInstallCheck = true;
    nativeInstallCheckInputs = [pkgs.versionCheckHook];
    versionCheckProgramArg = "--version";
    versionCheckKeepEnvironment = ["HOME"];
    preVersionCheck = ''
      export HOME="$(mktemp -d)"
      export NRFUTIL_HOME="$HOME/.nrfutil"
    '';

    meta =
      pkgs.nrfutil.meta
      // {
        mainProgram = "nrfutil-sdk-manager";
        platforms = builtins.attrNames assets;
      };
  };

  # Preserve Nixpkgs' extension API for callers, but never compose its older
  # sdk-manager beside the repository-pinned manager. A duplicate extension
  # binary would make dispatch depend on PATH order instead of this contract.
  mkNrfutil = requestedExtensions: let
    extensions = pkgs.lib.filter (extension: extension != "nrfutil-sdk-manager") requestedExtensions;
    core = (pkgs.nrfutil.withExtensions extensions).override {segger-jlink-headless = jlink;};
  in
    pkgs.symlinkJoin {
      pname = "nrfutil";
      inherit (core) version;
      paths = [
        core
        sdkManager
      ];
      nativeBuildInputs = [pkgs.makeWrapper];

      # nrfutil dispatches extensions from PATH. The joined package owns the
      # sdk-manager binary, so its bin directory must remain ahead of ambient
      # paths and any core wrapper path.
      postBuild = ''
        wrapProgram "$out/bin/nrfutil" --prefix PATH : "$out/bin"
      '';

      passthru = {
        inherit sdkManager sdkManagerVersion;
        sdkManagerTriplet = asset.triplet;
        allExtensions = pkgs.nrfutil.allExtensions;
        withExtensions = mkNrfutil;
        withAllExtensions = mkNrfutil pkgs.nrfutil.allExtensions;
      };

      meta =
        pkgs.nrfutil.meta
        // {
          mainProgram = "nrfutil";
          platforms = builtins.attrNames assets;
        };
    };
in
  mkNrfutil []
