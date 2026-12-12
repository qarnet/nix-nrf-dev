{pkgs}:
pkgs.openocd.overrideAttrs (old: {
  pname = "openocd-master";

  src = pkgs.fetchgit {
    url = "https://git.code.sf.net/p/openocd/code";
    rev = "d44415841895cfecd2fc7015b1e8e47021cd9d1b";
    hash = "sha256-zRXxsgLoRYfo3i9jAzAq4f8ikeCmntdytgAZQSxTYqQ=";
    fetchSubmodules = true;
  };

  # Git checkout needs bootstrap/autoreconf.
  nativeBuildInputs =
    (old.nativeBuildInputs or [])
    ++ [
      pkgs.autoreconfHook
      pkgs.pkg-config
    ];
})
