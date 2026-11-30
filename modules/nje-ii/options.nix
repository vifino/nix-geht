{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.services.nje-ii;
  inherit (lib) mkOption mkEnableOption types;

  # User/node type.
  typeIdent = types.strMatching "^[A-Z0-9]{1,8}$";
  # User/node wildcard, which allows specifying any or blank in addition to fixed string match.
  typeIdentPattern = types.strMatching "^([A-Z0-9]{1,8}|\\*|\\.)$";
  # User@Node address
  typeAddress = types.strMatching "^[A-Z0-9]{1,8}@[A-Z0-9]{1,8}$";

  # Job class - single character, but allows wildcard.
  typeJobClass = types.strMatching "^[A-Z*]$";

  # Match bare IPv4.
  # Can't use backreferences, \b, \d, etc.. as it's just C++ std::regex. Sucks.
  typeIPv4 = types.strMatching "^(25[0-5]|2[0-4][0-9]|1?[0-9]{1,2})(\\.(25[0-5]|2[0-4][0-9]|1?[0-9]{1,2})){3}$";

  lineSubmodule = types.submodule {
    options = {
      name = mkOption {
        type = typeIdent;
        description = "Local node name: 1 to 8 character alphanumeric uppercase string.";
      };
      addr = mkOption {
        type = typeIPv4;
        description = "IPv4 of remote node.";
      };
      port = mkOption {
        type = types.ints.between 1 65535;
        default = 175;
        description = "Remote NJE TCP port.";
      };

      bufSize = mkOption {
        # read_config.c: BUFSIZE  Number  (more than 400 and 20 less than MAX_BUF_SIZE)
        type = types.ints.between 400 10220;
        default = 1024;
        description = "Buffer size for the line. Must be between 400 and 10220.";
      };
      tcpSize = mkOption {
        type = types.int;
        default = 8192;
        description = "TCP send buffer size.";
      };
      maxStreams = mkOption {
        type = types.ints.between 1 7;
        default = 7;
        description = "Maximum number of TCP sessions to establish for this line.";
      };
      timeout = mkOption {
        type = types.ints.between 1 60;
        default = 3;
        description = "Timeout in seconds.";
      };
    };
  };
in {
  options.services.nje-ii = {
    enable = mkEnableOption "NJE-II (RSCS emulator)";
    openFirewall = mkEnableOption "firewall rules allowing access to tcp port 175";
    package = mkOption {
      type = types.package;
      default = pkgs.callPackage ../../pkgs/nje-ii.nix {};
      defaultText = "pkgs.nje-ii";
    };

    # Daemon options in nje.cf
    nodeName = mkOption {
      type = typeIdent;
      description = "Local node name: 1 to 8 character alphanumeric uppercase string.";
      example = "NIXOS1";
    };
    ipAddress = mkOption {
      type = typeIPv4;
      description = "IPv4 address of this machine, used for identifying to other nodes.";
      example = "192.168.1.123";
    };
    informUsers = mkOption {
      type = types.listOf typeAddress;
      default = [];
      description = "Users to inform when lines connect or disconnect.";
    };
    defaultRoute = mkOption {
      type = types.nullOr typeIdent;
      default = null;
      description = "Node to route traffic for unknown destinations to.";
    };
    logLevel = mkOption {
      type = types.ints.between 1 6;
      default = 2;
      description = "Log level for njed, 1-6.";
    };

    mailer = mkEnableOption "file exits for handling NJE/BITNET mail";
    relayCommands = mkEnableOption "relay commands (CMD, MSG) to let remote systems invoke commands/messages indirectly";

    extraRoutes = mkOption {
      type = types.nullOr types.lines;
      default = null;
      description = "Extra ROUTEs to put into the netinit: ROUTE <node> <link> [ASCII/EBCDIC]";
      example = ''
        ROUTE NIXOS2 LABGW
        ROUTE NIXOS3 LABGW
      '';
    };

    lines = mkOption {
      type = types.nonEmptyListOf lineSubmodule;
      description = "Links to remote nodes. Must have at least one.";
    };
  };
}
