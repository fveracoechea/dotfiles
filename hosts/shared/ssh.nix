{
  programs.ssh.settings.lg-c3 = import ./lg-c3.nix // {
    IdentityFile = "~/.ssh/lg_c3_root_ed25519";
    IdentitiesOnly = "yes";
    StrictHostKeyChecking = "accept-new";
  };
}
