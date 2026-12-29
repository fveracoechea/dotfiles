# Server consolidation and deployment

The dotfiles flake owns `nixos-desktop`, `homelab`, and `vps`.
The draft 26.11 candidate changes System dependencies but does not deploy them or move service data.
Homelab's Home uses current Home Manager and Latest Channel tools independently of its System.
The temporary server dependency policy is recorded in [ADR-0008](adr/0008-preserve-server-software-during-consolidation.md).

## Host ownership

Each host imports its services directly from `hosts/<host>/services/`.
Each service file owns its application settings, proxy virtual host, firewall exposure, and secret references.
Caddy's own file owns certificates, redirects, and proxy-wide settings.
Host-only services have no `dotfiles.*.enable` wrappers and are not exported as reusable modules.
`modules/` contains only reusable configuration, selected through `dotfiles.*.enable` switches.
Host directories also retain hardware, storage, networking, and authorization settings.
Neither server imports desktop defaults.

The shared `nixpkgs-stable` update affects the desktop as well as both servers.
Hostnames and enabled capabilities remain unchanged.
Homelab retains Home Manager.
The VPS has no Home Manager configuration.
The public `homeManagerModules.default`, `nixosModules.default`, and `dotfilesPkgs` exports remain available.
Custom Package definitions remain in their existing package sources; none were copied into host directories.

## Draft release candidate

All three candidate Systems use `nixpkgs-stable` on `nixos-26.11`.
Upstream still marks this channel beta; keep this PR in draft until the final release and owner review.
Refresh `nixpkgs-stable` after release and repeat evaluation before merging.

Both servers use the Release Channel module tree and package set.
Homelab uses this flake's current System modules and Dotfiles Pkgs.
Its Home still uses the Latest Channel, with Zsh coupled to its System.
The VPS uses `disko`, following `nixpkgs-stable`.
The candidate removes the unused `nixpkgs-servers`, `server-disko`, and `server-dotfiles-compat` inputs.
State Versions, storage declarations, and the paperless-gpt image digest remain unchanged.
The ACME DNS-check options and desktop-shell integration use the 26.11 interfaces.

This is a configuration candidate, not evidence of a safe upgrade or an accepted deployment.
The deployed servers previously reported `26.11.20260810.2fcb964`, a development snapshot.
The historical baseline below retains those original sources.

## Verified baseline

The baseline was refreshed over SSH on 2026-11-08 without building or activating a System.
Both active System paths matched evaluation of the original homelab repository at `4901bf69ae42c85789c0b7452100054d9a6b4ed3`.
The source repository's uncommitted documentation and agent changes were left untouched.

[`checks/server-baseline.json`](../checks/server-baseline.json) records the active generations, service versions, running runtime executables, database extensions, and container identity.
The service versions come from the evaluated graph that matches those active generations.
Running unit commands and selected `/proc/<pid>/exe` paths were checked separately.
All inspected application and control-plane units were active.
The live Immich database reports pgvector `0.8.6` and VectorChord `1.1.1`.
PostgreSQL remains on major 17 explicitly.

Paperless-gpt's running registry digest is:

```text
ghcr.io/icereed/paperless-gpt@sha256:6b9024d1adebfcd6bd7ec5e9da2ca17f9879b1fb5ce749d72905bbb121091ef8
```

Its image configuration ID is recorded separately.
The application version was not identifiable from the container labels, so preservation depends on the exact registry digest.
The image was not resolved again from `latest`.

The historical VPS comparison reproduced its deployed System path when its previous hostname, `hostinger`, was restored.
Its real selector, host directory, and configured hostname are now `vps`.
The baseline retains the historical hostname and System path; they are deployment evidence, not current configuration names.
The Headscale DERP region code and display name remain unchanged to preserve the existing control-plane configuration.
The historical homelab comparison reproduced its deployed System path when the old image reference was restored.
The real host configuration uses the verified digest instead.
Those comparisons preceded the coding-agent addition and are not current check results.
It does not prove current data or backup integrity.

## Evaluation gates

These commands do not build or activate Systems:

```sh
nix flake check --no-build
nix eval --raw .#nixosConfigurations.nixos-desktop.config.system.build.toplevel.drvPath
nix eval --raw .#nixosConfigurations.homelab.config.system.build.toplevel.drvPath
nix eval --raw .#nixosConfigurations.vps.config.system.build.toplevel.drvPath
```

The owner selected basic Nix configuration evaluation as acceptance for this refactor.
Capability checks evaluate selected actual Host settings without runtime fixtures or mutation cases.
The heavyweight preservation gate and its diagnostic exports are removed.
There is no additional deployment wrapper or Python test suite.
The historical baseline remains unchanged.
Evaluation does not prove runtime behavior, deployed identity, authentication, or safe activation.

The desktop System derivation before and after the initial import was identical:

```text
/nix/store/7f73an60kzv2rcixmh8l2s7jh1n1ia3c-nixos-system-nixos-26.05.20261105.c56a87d.drv
```

The subsequent host rename changes the desktop's generated SSH alias from `hostinger` to `vps`.
Its System derivation therefore changes through Home Manager; its channels and enabled capabilities remain unchanged.

## User-only operational acceptance

Build, recovery, activation, and reboot acceptance remain owner tasks.
Do not treat `nixos-rebuild test` as a read-only check.
It starts services and can trigger persistent database migrations.
A generation rollback does not restore migrated data.

Before any activation:

1. Confirm independent SSH or provider-console access to the VPS without relying on the VPN being changed.
2. Verify recoverable backups and test restores with matching software on copies.
3. Include PostgreSQL roles and the Immich, Paperless, and Vaultwarden databases.
4. Include Immich media, Paperless data and media, Vaultwarden attachments, Home Assistant state, Z-Wave state and keys, Headscale and Headplane state, and paperless-gpt volumes.
5. Confirm actual data paths and host-local secret references from the evaluated configuration and running services.
6. Retain the active generations and required container image through garbage collection.
7. Recheck the active System paths and running image digest against the baseline.
8. Run the evaluation gates above, then the full `nix flake check`.
9. Build each candidate System as the owner before the maintenance window.

The existing host-local references remain unchanged:

| Host         | Reference                                  | Use                                      |
| ------------ | ------------------------------------------ | ---------------------------------------- |
| Both servers | `/var/lib/caddy/caddy.env`                 | Cloudflare DNS-01 credentials            |
| Both servers | `/var/lib/tailscale/auth-key`              | Tailnet authentication                   |
| Homelab      | `/var/lib/paperless/admin-password`        | Initial Paperless administrator password |
| Homelab      | `/var/lib/vaultwarden/vaultwarden.env`     | Vaultwarden secrets                      |
| Homelab      | `/var/lib/paperless-gpt/paperless-gpt.env` | Paperless API token                      |
| Homelab      | `/var/lib/homescreen/homescreen.env`       | Homescreen TMDB access token             |
| Homelab      | `/var/lib/zwave-js/secrets.json`           | Z-Wave security keys                     |
| VPS          | `/var/lib/headplane/cookie-secret`         | Headplane session secret                 |

Do not replace these files or copy their contents into the repository.
Certificate paths remain under `/var/lib/acme/veracoechea.com/` on homelab and `/var/lib/acme/vpn.veracoechea.com/` on the VPS.
Keep all authorization rules host-specific.

After those preparations and activation of the desktop's renamed SSH alias, deploy from this checkout:

```sh
# Owner only, during the maintenance window. These commands activate services.
just deploy-vps
just deploy-homelab
```

Each deployment recipe runs `just evaluate` before `nixos-rebuild switch`, without a confirmation prompt.
The recipes do not check for downgrades, verify backups, or replace owner-run compatibility, restore, and smoke tests.
Run `just deploy-homelab` on the desktop so it builds there, then copies the result to Homelab and activates it over SSH.
Do not run these commands against the beta candidate.
Before the desktop SSH configuration is activated, use `just deploy-vps hostinger` with the legacy SSH alias.
Renaming the selector does not itself install the new SSH alias or change the running server's hostname.

Validate the VPS first through independent access.
Check Headscale, Headplane login and tailnet-only restrictions, existing peers, DERP, Tailscale, Caddy, SSH, and Fail2ban.
Then check homelab LAN DNS, TLS, subnet routing, photo upload and search, document import and OCR, Vaultwarden sync, home automation, radios, and GPU inference.
Reboot each server and repeat the checks needed to confirm boot-time operation.

## Retire the previous deployment workflow

The previous `~/Code/homelab/justfile` activates services from the old flake.
Do not use it for new configuration changes.
Keep the old repository and its uncommitted work until operational acceptance is complete.

After the owner accepts both deployments, remove or disable those old deployment recipes and mark that repository read-only for configuration ownership.
Update any external automation to run from this dotfiles checkout using `homelab` and `vps` selectors.
Record the accepted deployed manifests and generation paths here.
Do not delete the old repository as part of retirement.

## Review before merging or deploying

Wait for the final release and refresh the candidate lock.
Compare actual configured packages, database majors, runtimes, extensions, container identity, and module behavior against a freshly verified deployed baseline.
An equal or newer version is necessary for that migration but does not establish data compatibility.
Do not mix individually retained server packages into a newer System module tree.
Do not merge or deploy if the candidate requires a downgrade or lacks a safe recovery procedure.
Review VPS storage and boot behavior against the previous Disko module.
Complete the desktop Release Channel acceptance under ADR-0007 as well.
Basic configuration evaluation does not replace the operational acceptance required for that migration.

### Candidate review on 2026-11-28

The candidate locks `nixpkgs-stable` to `3068c73a96a6979ee8e72e7196577d0bd842d412`.
The [public 26.11 channel](https://channels.nixos.org/nixos-26.11) still publishes `26.11beta392.8ce6465c7afa`.
Do not treat a branch named `nixos-26.11` as proof of a final release.

Evaluation of the configured service packages gives the following comparison against the historical 2026-11-08 baseline.
These are package versions, not a verified inventory of the current running services.

| Host    | Package                            | Historical baseline | Candidate |
| ------- | ---------------------------------- | ------------------- | --------- |
| Both    | Caddy                              | 2.11.4              | 2.11.9    |
| Both    | Tailscale                          | 1.102.2             | 1.104.7   |
| Homelab | AdGuard Home                       | 0.107.78            | 0.107.80  |
| Homelab | Home Assistant                     | 2026.8.1            | 2026.11.3 |
| Homelab | Immich server and machine learning | 3.1.0               | 3.4.2     |
| Homelab | Ollama                             | 0.32.7              | 0.40.17   |
| Homelab | Paperless                          | 3.0.5               | 3.5.1     |
| Homelab | Podman                             | 5.8.4               | 6.1.4     |
| Homelab | PostgreSQL                         | 17.10               | 17.12     |
| Homelab | Redis                              | 8.8.1               | 8.10.3    |
| Homelab | Vaultwarden                        | 1.37.1              | 1.37.5    |
| Homelab | Z-Wave JS                          | 3.9.0               | 3.11.0    |
| Homelab | pgvector                           | 0.8.6               | 0.8.7     |
| Homelab | VectorChord                        | 1.1.1               | 1.1.1     |
| VPS     | Fail2ban                           | 1.1.0               | 1.1.1     |
| VPS     | Headplane                          | 0.7.0               | 0.8.1     |
| VPS     | Headscale                          | 0.29.3              | 0.29.8    |

Read-only SSH probes found both servers on `26.11.20260810.2fcb964`, but their active System paths differ from the historical baseline:

- Homelab: `/nix/store/alr7jh6cw9ik71izddp3nwlhmza57r4n-nixos-system-homelab-26.11.20260810.2fcb964`.
- VPS: `/nix/store/jnzrir2djn1wkrf5j0qvpi4bjnbi7f6y-nixos-system-vps-26.11.20260810.2fcb964`.

The historical baseline remains unchanged.
Refresh the running service, runtime, extension, and container evidence before accepting the migration.
No downgrade appears in the table, but compatibility and recovery remain unverified.
The evaluated VPS filesystems, GRUB devices, EFI support, and initrd LVM settings match the preserved configuration.
That comparison does not prove successful boot with the replacement Disko module.
Owner-only System builds, backup restores, desktop boot and session tests, and VPS boot acceptance still block merge.

### Readiness update on 2026-11-29

The public channel now serves `26.11beta506.113c61690ba6`, not the final release.
Keep the candidate lock unchanged until then.
After release, run `nix flake update nixpkgs-stable` and repeat the checks against the new lock.

Both servers still report `26.11.20260810.2fcb964`, and all probed service units were active.
Homelab's active generation changed since the previous check; the VPS generation did not.
The installed package versions for the services and PostgreSQL extensions in the table still match the historical baseline.
The VPS responded over direct SSH without relying on the mesh.
These probes did not verify privileged process executable paths, live database extensions, or the running container digest.
They also did not verify restore, console access, or boot acceptance.

## Homescreen

Homescreen runs as `homescreen.service` on `127.0.0.1:3002`.
Caddy provides `https://homescreen.veracoechea.com` with the existing wildcard certificate.
Only clients in `10.0.0.0/24` can use this unauthenticated API; other addresses receive HTTP 403.
AdGuard Home resolves the hostname to `10.0.0.2` for LAN clients.
The TV must use this LAN DNS resolver and trust the HTTPS certificate.
No public DNS record or additional firewall port is required.

On a fresh homelab, create the secrets file before the first deployment:

```sh
sudo install -d -m 0700 /var/lib/homescreen
sudo touch /var/lib/homescreen/homescreen.env
sudo chown root:root /var/lib/homescreen/homescreen.env
sudo chmod 0600 /var/lib/homescreen/homescreen.env
sudoedit /var/lib/homescreen/homescreen.env
```

Use the following format, without `export`:

```dotenv
TMDB_API_ACCESS_TOKEN=your-tmdb-api-read-access-token
```

Keep the file owned by root with mode `0600`.
With TV management enabled, the module sets `/var/lib/homescreen` to `root:homescreen-manager` mode `0710`.
Systemd reads this file before starting the dynamic service user.
The packaged server does not load `.env` files itself.
Optionally add `ZIP_CODE=12345` with your five-digit US ZIP to enable weather.
Without `ZIP_CODE`, the app omits weather.
After editing an existing file, run `sudo systemctl restart homescreen`.

The Homescreen flake uses GitHub, with its exact revision recorded in `flake.lock`.
It retains its own nixpkgs lock because its build requires an exact Bun version.
It does not upgrade the preserved server package set.

### Homelab activation and rollback

After approving activation, record `readlink -f /run/current-system` on homelab.
From the reviewed dotfiles checkout on the desktop, run `just deploy-homelab`.
Check `homescreen.service` and Caddy, then request
`https://homescreen.veracoechea.com/wallpapers/84eae58f2896cce9.webp` from the LAN.
Confirm HTTP 200 on the LAN, HTTP 403 from a reachable address outside the allowed subnet,
and that AdGuard still provides the LAN rewrite and TV update rules.
If the activation needs to be reverted immediately, run `sudo nixos-rebuild switch --rollback`
and confirm the running generation matches the path recorded before activation.

Activation stages `/etc/homescreen/tv-profile.json`; it does not contact the TV.
For a separately approved management session, provision the manager's SSH configuration,
private key, and independently verified `known_hosts` in `/var/lib/homescreen/operator/.ssh`.
Use mode `0700` for `.ssh` and `0600` for the private key, and give `homescreen-manager` ownership.
Run the preview with `sudo -u homescreen-manager -H -- /run/current-system/sw/bin/homescreen plan`.
Keep `/var/lib/homescreen` when rolling back: the previous service may restore root-only
traversal, and the recovery, backups, and snapshots are needed when management is re-enabled.

### TV package

Build the TV app locally from this dotfiles checkout:

```sh
nix build .#dotfilesPkgs.x86_64-linux.homescreen-tv --out-link result-homescreen-tv
```

The IPK is under `result-homescreen-tv/`.
It uses `https://homescreen.veracoechea.com` and contains no server secrets.
Install it through Dev Manager after approving TV access.
This command builds only the app; it does not install it or activate homelab services.
