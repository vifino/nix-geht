{lib, ...}: let
  mkNode = {
    name,
    useNftables ? true,
    lines,
    fileExits ? [],
    msgExits ? [],
    cmdExits ? [],
  }: {config, ...}: {
    imports = [../modules/nje-ii];
    networking.nftables.enable = useNftables;

    services.nje-ii = {
      enable = true;
      ipAddress = "192.168.1.${toString config.virtualisation.test.nodeNumber}";
      openFirewall = true;
      nodeName = name;
      inherit lines fileExits msgExits cmdExits;
    };
  };
in {
  containers = {
    c1 = mkNode {
      name = "NIXOS1";
      lines = [
        {
          name = "NIXOS2";
          addr = "192.168.1.2";
        }
      ];
      msgExits = [
        {
          toUser = "CHECK";
          toNode = "NIXOS1";
          action = "RUN";
          program = ["/run/current-system/sw/bin/touch" "/var/lib/nje-ii/check-passed"];
        }
        {
          fromNode = "NIXOS2";
          action = "RUN";
          program = ["/run/current-system/sw/bin/touch" "/var/lib/nje-ii/nixos2-response"];
        }
      ];
    };

    c2 = mkNode {
      name = "NIXOS2";
      useNftables = false;
      lines = [
        {
          name = "NIXOS1";
          addr = "192.168.1.1";
        }
      ];
    };
  };

  testScript = ''
    start_all()

    c1.wait_for_unit("multi-user.target")
    c2.wait_for_unit("multi-user.target")

    # Self-loopback.
    c1.succeed("tell -m CHECK@NIXOS1 hello")
    c1.wait_until_succeeds("test -f /var/lib/nje-ii/check-passed")

    # NIXOS1 -> NIXOS2 -> NIXOS1 round-trip.
    c1.succeed("tell -c NIXOS2 ECHO hello")
    c1.wait_until_succeeds("test -f /var/lib/nje-ii/nixos2-response")
  '';
}
