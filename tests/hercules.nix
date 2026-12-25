{...}: {
  containers.machine = {config, ...}: {
    imports = [../modules/hercules];
    services.hercules = {
      enable = true;
      instances.main = {
        rcCommands = ''
          version
        '';
        settings.MAINSIZE = "64M";
        devices = ''
          0009 3215-C /
        '';
      };
    };
  };

  testScript = ''
    start_all()
    machine.wait_for_unit("hercules-main.service")

    assert "main" in machine.succeed("herccmd --list")

    machine.wait_until_succeeds("test -p /run/hercules-main/cmd.fifo")
    assert "MAINSIZE 64M" in machine.succeed("cat /etc/hercules/main.cnf")
  '';
}
