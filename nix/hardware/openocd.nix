{pkgs}:
pkgs.openocd.overrideAttrs (old: {
  pname = "openocd-master";

  src = pkgs.fetchgit {
    url = "https://git.code.sf.net/p/openocd/code";
    rev = "0a3b11d7a7c0e398646fd26ae7b647be885adc01";
    hash = "sha256-m3sRFpQGh8ekhsBi3flsMLk3/Ab6zdMtXjf9l9/RFyw=";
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
