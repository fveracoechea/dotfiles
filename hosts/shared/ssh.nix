{
  programs.ssh.settings.lg-c3 = {
    HostName = "10.0.0.207";
    User = "root";
    Port = 22;
    IdentityFile = "~/.ssh/lg_c3_root_ed25519";
    IdentitiesOnly = "yes";
    StrictHostKeyChecking = "accept-new";
  };
}
