{lib, ...}: let
  mkNode = {
    name,
    useNftables ? true,
    lines,
  }: {config, ...}: {
    imports = [../modules/nje-ii];
    networking.nftables.enable = useNftables;

    services.nje-ii = {
      enable = true;
      ipAddress = "192.168.1.${toString config.virtualisation.test.nodeNumber}";
      openFirewall = true;
      nodeName = name;
      inherit lines;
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
  '';
}
