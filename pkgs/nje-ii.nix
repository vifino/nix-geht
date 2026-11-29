{
  lib,
  stdenv,
  fetchFromGitHub,
  system-sendmail,
  bashNonInteractive,
  # Main config file location.
  configFile ? "/etc/nje-ii/main.cf",
  pidFile ? "/run/nje-ii/nje.pid",
  spoolDir ? "/var/spool/bitnet",
  ...
}:
stdenv.mkDerivation rec {
  pname = "nje-ii";
  version = "unstable-2401012317";

  src = fetchFromGitHub {
    owner = "HackerSmacker";
    repo = "NJE-II";
    rev = "86285581b3fe053f74210f85e7b25ab809e13c93";
    hash = "sha256-mH3M0tgfsrNql623ieCBtER1jfoqw+lEm2YBoYZ7Urc=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  buildInputs = [bashNonInteractive];

  postPatch = ''
    substituteInPlace Makefile \
      --replace-fail "/usr/local/nje/etc/nje.cf" "${configFile}" \
      --replace-fail "/usr/local/nje/etc/nje.pid" "${pidFile}" \
      --replace-fail "/usr/local/nje/var/spool/bitnet/" "${spoolDir}/"
    sed -Ei -e "s/^([[:space:]]+\-?ln )/\1 -s /" Makefile

    substituteInPlace mailify.c mailify.sh \
      --replace-fail "/usr/lib/sendmail" "${system-sendmail}/bin/sendmail"

    substituteInPlace mailify.sh bmail.sh \
      --replace-fail "/usr/tmp" "/var/tmp"
  '';

  makeFlags = ["PREFIX=$(out)"];
  installTargets = "install_nouid";

  env.NIX_CFLAGS_COMPILE = "-Os -std=gnu89 -Wno-deprecated-non-prototype";

  meta = with lib; {
    description = "NJE 'RSCS emulator' for UNIX";
    homepage = "https://github.com/HackerSmacker/NJE-II";
    # FUNET distributes it freely on their FTP. Original Huji author stated it is OK.
    license = licenses.free;
    platforms = platforms.unix;
    maintainers = with maintainers; [vifino];
  };
}
