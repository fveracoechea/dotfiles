# Homelab coding agents

Homelab uses the current coding-agent capability in its existing NixOS-integrated Home.
Its Home uses the same current Home Manager, shared modules, and Latest Channel packages as the desktop.
Only its System dependencies remain frozen under ADR-0008.
Unrelated desktop behavior must remain unchanged.
Operator uses the release pinned in `flake.nix` for its CLI, skills, OpenCode plugin and agents, and Herdr integration.
Herdr notification sound is disabled without changing its visual notification policy.
These ordinary content edits do not resolve the root PR's separate Git ancestry conflict or establish default-branch readiness before landing.

## Dependency wiring

`flake.nix` imports `modules/coding-agents/composition.nix` with `inputs` and `stablePkgsFor`.
That call returns a Home Manager module; Home Manager supplies its second argument, including the Home's `pkgs`.
The module's `_module.args` supplies named dependencies to the shared coding-agent modules:

- `codingAgentPkgs` selects ordinary tool packages from the Home's package set.
- `codingAgentPackages` supplies repository-defined packages, including Operator.
- `codingAgentMcpPackage` selects `mcp-nixos` from the Release Channel under the Channel Hold documented in `opencode.nix`.

This module installs nothing by itself; the capability's enabled Home modules consume these dependencies.
Both hosts supply their Latest Channel Home package set through this composition module.

## Herdr access to the desktop

The enabled `nixos-desktop` Herdr profile on homelab connects to the desktop's `default` session over the tailnet.
The flake pins the desktop SSH host key on homelab and authorizes the dedicated homelab client key on the desktop.
The client's private key lives on homelab at `~/.ssh/herdr_nixos_desktop`.
From homelab, run `ssh nixos-desktop herdr status` and `herdr --machine nixos-desktop pane list` to check the connection.
The desktop's Herdr server must be running.

## Shared Home configuration

`modules/coding-agents/home.nix` is the Home entry point for both homelab and desktop.
Current Home Manager generates OpenCode instructions, skills, and CLI settings directly.
Its `validateFiles` options validate both OpenCode configuration files against the selected executable's schemas.
No frozen Home adapter or package-list filtering is required.

Homelab imports the current Home aggregate instead of the historical compatibility Home.
This also updates its enabled shell tools, Neovim, and fonts to the shared modules and Latest Channel packages.
Home Zsh and tmux still use the preserved System's Zsh package so they match the registered login shell.
Home Manager's release check is disabled for the intentional Home/System channel split, as on desktop.

The coding-agent capability installs DiffBandit and GitHub CLI, configures the Git pager and Lazygit renderer, and supplies DiffBandit's native library to Neovim.
In Neovim, use `<leader>gd` for working-tree changes or `:DiffBandit` for the full menu.
Neovim exports its Catppuccin or Nord palette on startup and whenever the colorscheme changes.
The standalone TUI and pagers use that cached palette, falling back to DiffBandit's default dark palette before the first Neovim launch.
Herdr also comes from the Latest Channel.
Its package supplies the Herdr skill and OpenCode TUI integration under `share/skills/herdr/herdr` and `share/herdr/integrations/opencode`.
The capability check evaluates both hosts' OpenCode package, settings, CLI preferences, validation options, and Herdr settings, plus homelab's shared service and proxy.
It does not execute the applications.

### Herdr TUI shortcuts

Home Manager registers the pinned `herdr-nvim` TUI extension when Neovim is enabled and unlinks the previous Home Manager GitView registration.
It leaves existing manual registrations alone.
The extension uses Home Manager's Neovim, including its shared configuration.
The Neovim annotation plugin is already in the shared plugin lock.
The `herdr-extensions` flake check exercises registration and migration in an isolated plugin registry.

| Shortcut           | Action                        |
| ------------------ | ----------------------------- |
| `Ctrl+b`, then `i` | Toggle the Neovim sidebar     |
| `Ctrl+b`, then `f` | Pick a file to open in Neovim |
| `Ctrl+b`, then `t` | Open DiffBandit in a new tab  |

Use `herdr server reload-config` after Home Manager activation if you have a Herdr session open.

## Historical preservation evidence

`checks/server-baseline.json` remains the immutable historical server control.
The removed preservation harness compared an agents-and-web-disabled counterfactual with the previous homelab System identity.
The System inputs remain frozen; current checks do not repeat whole-System comparisons.

`checks/homelab-agent-delta.json` enumerates the permitted Home package and file changes.
It also fixes the complete Home generation, profile, NixOS user-package list, and Home Manager activation-unit identity.
`checks/homelab-web-delta.json` separately fixes the dedicated account, group, service unit, confinement drop-in package, and Caddy route.
These JSON records remain historical evidence, not active check expectations.
The owner requested basic Nix evaluation instead of the whole-Host and negative-case harness.
Do not refresh the historical baseline or the Home delta to hide an unexplained change.

Those records predate the migration to current Home Manager and Home modules.
They do not constrain the current Home generation or establish that the new Home preserves historical behavior.

## Shared terminal and web service

ADR-0009 records the owner's decision to share their existing personal OpenCode service between the SSH TUI and web UI.
The earlier dedicated non-sudo identity did not share sessions or provider connections.
Homelab now disables `dotfiles.coding-agents.web.enable`; the optional isolated execution mode remains available but is not deployed here.
Neither the old database nor `/var/lib/opencode-web.env` is deleted or copied into the personal service.

`hosts/homelab/services/opencode.nix` owns the host-specific service identity and ingress configuration.
It installs the `opencode.service` Home Manager user unit for `fveracoechea` and enables lingering so the service starts without an SSH login.
The unit runs the same OpenCode package as the TUI, using `serve --service --hostname 127.0.0.1 --port 49374`.
Its pre-start command stops an existing unmanaged personal service before systemd takes ownership.
The service retains the owner's normal OpenCode data, configuration, state, and private service password.
No alternate database or provider credential store is configured.
Its PATH includes the managed Home profile and System tools.

The Caddy route for `opencode.veracoechea.com` forwards to that same loopback port.
It reuses the existing wildcard certificate and permits only socket peers in `100.64.0.0/10`.
Other peers receive HTTP 403, including ordinary LAN clients.
Forwarding headers do not grant access, and tailnet IPv6 addresses do not match the IPv4 rule.
No new firewall port, DNS entry, or router change is required.
Other virtual hosts retain their existing access rules.

**Browser sessions now have the owner's personal account access, including passwordless sudo authority.**
The dedicated service's confinement is not a security boundary for this shared personal service.
Provider sign-ins and sessions belong to the same database, so changes in either interface appear in both.

## Pairing and operation

On the homelab, run:

```sh
opencode pair --url https://opencode.veracoechea.com
```

Open the generated single-use link in the desktop browser.
The `--url` option changes the address in the link, not the service that issues the code.
It is correct here because Caddy and the local CLI now reach the same personal service.
Pair again after this migration; cookies issued by the retired isolated service use a different signing password.
Do not publish pairing links, passwords, or provider tokens.

The ordinary `opencode` TUI discovers the same registered personal service without additional flags.
Check it with `opencode service status` and `opencode api get /api/info`.
Use `systemctl --user status opencode` to inspect its supervisor.
Use `systemctl --user stop opencode` to stop it deliberately; the unit restarts when its process exits otherwise.
Service configuration changes may trigger that automatic restart.

The evaluation check asserts lingering, the enabled user unit, private file permissions, and the absence of the isolated system service.
It also records the shared unit and proxy configuration alongside both hosts' coding-agent settings.
Historical delta files remain unchanged.

## Runtime acceptance

Server activation still requires owner authorization under `server-consolidation.md`.
The owner explicitly authorized this shared-service migration and its brief OpenCode restart.
Before activation, back up both OpenCode databases and retain the active System generation.
Compare the candidate service changes with the running generation before switching.

After activation, verify:

1. The user unit is active and enabled, and lingering is enabled.
2. The backend listens only on loopback, while unauthenticated and incorrect-password API requests fail.
3. The local API and HTTPS API report the same process, session IDs, and OpenAI connection.
4. A fresh browser-style pairing cookie authenticates through HTTPS without logging secrets.
5. Non-tailnet requests remain forbidden, including requests with forged forwarding headers.

Browser rendering, model generation, reboot recovery, native subagents, and Operator readiness are separate runtime checks.
Operator dispatch still requires an appropriate live Herdr context; sharing a server alone does not establish that context.
Do not claim these checks passed without running them.

Sources: <https://opencode.ai/v2/docs/cli/web>, <https://opencode.ai/v2/docs/troubleshooting>, and the selected executable's source.

## Browse relay

Homelab's configuration includes Browse 0.5.1 for the personal OpenCode service.
The custom package pins upstream's static Linux musl binary and its SHA-256.
Desktop OpenCode uses the same relay and Chrome profile through `browse mcp` over the existing `homelab` SSH alias.
The desktop MCP needs non-interactive SSH access to homelab with a known host key.

`hosts/homelab/services/browse.nix` owns the MCP entry, relay configuration, and firewall rule.
Browse starts its relay on demand; no separate systemd service or browser runs on homelab.
The relay listens on TCP 19988, with remote access permitted only through `tailscale0`.
Only the extension connection accepts remote clients; the HTTP tool API remains local.
Automatic binary replacement is disabled, but Browse still checks upstream for releases.
Update the package through Nix and run `browse restart` after a version change.
Browse's setup status can report "not installed" because its installer did not run.
Use the MCP connection and browser status to verify this Nix-managed setup.

To pair a Chrome profile for the first time:

1. Install the Browse extension in desktop Chrome. `ssh homelab browse extension` prints its Chrome Web Store link.
2. Run `ssh homelab tailscale ip -4` to get the relay's tailnet address.
3. Run `ssh -t homelab 'OPENCODE_BROWSER_PORT=19988 browse pair'` to generate a one-time pairing code.
4. In the extension's options, choose the remote-agent connection and enter that address with port `19988` and the code.
5. Run `ssh homelab browse status --json` and confirm the browser is connected.
6. Check Browse in OpenCode's `/mcps` interface. Use `/reload` if its configuration has not reloaded.

Pairing codes expire after ten minutes.
Keep pairing keys and relay tokens in the user's private runtime directories, never in the Nix store.
Do not run `browse install`; it can create an unmanaged copy and edit the generated OpenCode configuration.
The hostname file is Nix-managed, so change its listener setting in the flake rather than with `browse set hostname`.
One extension instance connects to one relay at a time.
Both desktop and homelab agents have access to the paired Chrome profile's signed-in sites.

Sources: [Browse setup and security](https://github.com/anomalyco/browse/tree/v0.5.1#readme), [stable release manifest](https://anoma.ly/release/browse/cli/stable.json).

## Deployment verification

The owner authorized activation on 2026-11-13.
`nix flake check`, the remote System build, and activation passed.
The local and HTTPS APIs reported the same process, both original session IDs, and the original OpenAI connection ID.
HTTP checks passed for browser-style pairing, the session cookie, authenticated event streaming, incorrect-password rejection, and non-tailnet rejection with forged forwarding headers.
The user unit was active and enabled, lingering was enabled, and its restart count was zero.
The retired service was stopped and its database remained in place.
The other checked application services remained active; this was not application-level acceptance testing.

Root-only database and service-credential backups are under `/var/backups/opencode-shared-20261113T071927Z` on the homelab.
Both SQLite snapshots passed `PRAGMA quick_check`; restore was not rehearsed.
No browser automation, model generation, reboot, or Operator dispatch test ran.
