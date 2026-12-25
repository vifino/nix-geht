{
  lib,
  pkgs,
  ...
}: let
  inherit (lib) mkOption types;

  instanceModule = {name, ...}: {
    options = {
      name = mkOption {
        type = types.strMatching "^[A-Za-z0-9][A-Za-z0-9-]*$";
        default = name;
        internal = true;
        readOnly = true;
      };
      enable = (lib.mkEnableOption "Hercules instance '${name}'") // {default = true;};

      user = mkOption {
        type = types.str;
        default = "hercules-${name}";
        description = "User to run instance '${name}' under.";
      };
      group = mkOption {
        type = types.str;
        default = "hercules";
        description = "Group to run instance '${name}' under.";
      };

      stateDir = mkOption {
        type = types.str;
        default = "/var/lib/hercules/${name}";
        description = "Directory containing DASD/tape images.";
      };

      shutdownCommand = mkOption {
        type = with types; nullOr str;
        default = "quit";
        description = "Panel command to send to Hercules to shut down the OS gracefully.";
      };

      extraWritablePaths = mkOption {
        type = with types; listOf str;
        default = [];
        description = "Directories the instance '${name}' may write to, in addition to `stateDir`";
      };

      settings = mkOption {
        type = types.submodule {
          freeformType = with types; let
            valueType = oneOf [str number];
          in
            attrsOf (either valueType (listOf valueType));
          options = {
            ARCHLVL = mkOption {
              type = types.enum ["S/370" "ESA/390" "ESAME" "z/Arch"];
              default = "ESA/390";
              description = "Hercules architecture level for '${name}'.";
            };

            MAINSIZE = mkOption {
              type = types.str;
              default = "512M";
              description = "Size of main storage region with G/M/K suffix.";
            };

            NUMCPU = mkOption {
              type = types.ints.unsigned;
              default = 1;
              description = "Number of processor engines to emulate.";
            };

            OSTAILOR = mkOption {
              type = types.enum ["DEFAULT" "OS/390" "z/OS" "VM" "z/VM" "VSE" "z/VSE" "LINUX" "OpenSolaris"];
              default = "DEFAULT";
              description = "Intended operating system, tailors trace messages to suppress messages considered normal.";
            };

            CODEPAGE = mkOption {
              type = types.enum ["819/1047" "819/500" "ISOANSI/037"];
              default = "819/1047";
              description = ''
                ASCII <-> EBCDIC codepage mapping to use.
                Recommended code page for non-Linux guests is "819/1047", or for Linux "819/1047".
              '';
            };
          };
        };
      };

      devices = mkOption {
        type = types.lines;
        description = ''
          Device statements, one line per device.
        '';
        example = ''
          0009  3215-C  /
        '';
      };

      rcCommands = mkOption {
        type = types.lines;
        default = "";
        description = "Hercules panel commands to run at startup from an rc file.";
        example = ''
          ipl 0123
        '';
      };
    };
  };
in {
  options.services.hercules = {
    enable = lib.mkEnableOption "hercules instances";
    package = lib.mkPackageOption pkgs "hercules" {};

    instances = mkOption {
      type = with lib.types; attrsOf (submodule instanceModule);
      default = {};
      description = "Named Hercules instances.";
      example = {
        ESA390 = {
          ARCHLVL = "ESA/390";
          MAINSIZE = "512M";
        };
        devices = ''
          0009 3215-C /
        '';
      };
    };
  };
}
