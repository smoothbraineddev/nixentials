# nixentials

Shared look, terminal and session config for NixOS with home-manager, factored out so a
workstation, a headless server and an install image can import the same thing.

nix + essentials.

## What this holds

`colors.nix` and the theming, plus the behaviour config that does not vary by role.
The boundary is a file-level one: `theme.nix` holds colour and visual styling, its
siblings hold behaviour.

## What never goes in here

This repo is public. It carries no secrets, no host specifics, and no service config.

- SSH public keys, `users.users.*` blocks
- `ssh.nix`, whose matchBlocks name internal hosts and leak network topology
- `outputs.nix`, `hardware-configuration.nix`, disk layouts
- Substituters pointing at private infrastructure

## Outputs

| Output | Contents |
|---|---|
| `lib.colors` | The five palettes as data (`smoothbrained`, `beans`, `gruvbox`, `dank16`, `md3`), plus the `hexToRgb` and `stripHash` helpers, for apps wanting decimal or unprefixed hex |
| `lib.dms.bar` | The island notch bar that `dms-settings` puts on every screen, as data. `barConfigs` is replaced whole, so a consumer builds its own bars with `bar // { ... }` |
| `lib.dms.islandReserve` | The bar's `islandReserveThickness` for niri gaps of a given size (`islandReserve 5`). `lib.dms.bar` has the value for `niri-core`'s 10px |
| `lib.dms.dock` | The dock that `dms-settings` puts on every screen, as data. `dockConfigs` is replaced whole too, so a consumer builds its own dock with `dock // { ... }` |
| `lib.dms.dashCards` | The cards of the dash overview, as a function of the GPU's device key (`dashCards "gpu:0000:04:00.0"`): clock, weather, notifications, calendar, screen time and graphs for CPU, memory, GPU and disk. `dms-settings` passes `null`, which shows the network in place of the GPU, since DMS has no key for "any GPU" |
| `lib.dms.lockScreenWidgets` | The lock screen widgets that `dms-settings` sets, as data. `lockScreenWidgetInstances` is one list, so a consumer swaps or adds widgets with `map` and `++` |
| `lib.dms.greeterWidgets` | Builds the greeter list from a lock screen list the way DMS does while the greeter follows the lock screen, so a changed lock screen list gives a matching `greeterWidgetInstances` |
| `lib.niri.cornerRadius` | `r -> { top-left; top-right; bottom-right; bottom-left; }`. All four corners are required by `geometry-corner-radius` |
| `lib.niri.binds` | Bind groups as data, keyed by section: `overview`, `terminal`, `lock`, `windows`, `focus`, `movement`, `columns`, `monitors`, `workspaces`, `wheel`, `numbered`, `sizing`, `system` and `struts` |
| `lib.niri.rules` | Window-rule groups as data: `defaults` (two opposite corners cut at 45 degrees), `inactive` (85% opacity) and `wezterm` (its column width and opacity) |
| `lib.niri.allBinds`, `lib.niri.allRules` | Every bind group merged and every rule group concatenated, as `niri-binds` and `niri-rules` apply them |
| `lib.firefox.prefs.privacy` | Privacy prefs for any Firefox-based browser except Tor Browser, whose own defaults keep its users alike |
| `lib.firefox.addons` | Add-on IDs by short name: `bitwarden`, `clearurls`, `darkreader`, `noscript`, `oledBlackGrey` (a theme), `uaSwitcher` (User-Agent Switcher and Manager), `ublock`, `vimium` |
| `lib.firefox.extensionPolicies` | `ids -> policies`, the `ExtensionSettings` policy that installs those add-ons from addons.mozilla.org, for wrapFirefox's `extraPolicies` |
| `lib.firefox.toUserJs`, `lib.firefox.toAutoconfig` | `prefs -> string`, renders an attrset as `user_pref(...)` lines for a profile's `user.js`, or as `pref(...)` lines for the package's autoconfig (`extraPrefs` of wrapFirefox and tor-browser) |
| `lib.zen.prefs` | The Zen prefs for `user.js` as data, in the groups `core`, `privacy` (`lib.firefox.prefs.privacy`), `layout` and `mods` |
| `lib.zen.allPrefs` | Every group of `lib.zen.prefs`, merged |
| `lib.zen.mods` | The Zen mods as `id -> name`, where the id is the directory under `themes/` in `github:zen-browser/theme-store` |
| `lib.zen.policies` | Enterprise policies for the Zen package, from `lib.firefox.extensionPolicies`: installs uBlock Origin, Bitwarden, ClearURLs, Dark Reader, NoScript, User-Agent Switcher and Manager and Vimium |
| `lib.zen.toUserJs` | `lib.firefox.toUserJs` |
| `homeModules.terminal` | wezterm, starship, fastfetch, zsh, nushell, aliases, broot, yazi, pink directory names in eza, `fd` and the completion and cyan dates in eza (`LS_COLORS`, `EZA_COLORS`), themes for btop, bat, glow and fzf, nix-your-shell (`nix develop`, `nix shell` and `nix-shell` start zsh instead of bash), `gelp` (the common aliases of oh-my-zsh's git plugin by task, `gelp <fragment>` to search all of them), `scelp` (the same for the `systemd` plugin), `colortest` (output that uses most of the terminal palette, to judge a color change), `pull`, `push`, `fetch` and `status` (plain git; bare, in a flake, also the git inputs checked out in `~/Repos` and the repos in `nixentials.extraRepos`; `push REMOTE` too, for the inputs that have that remote; `push` leaves the current repo alone when another push failed; bare `status` colors each remote by its state). The prompt ends at the window border, and the text sits 5px inside it. WezTerm gets two patches for this: one continues the background color of a row through the padding, the other keeps the prompt at the bottom of the window. A bottom row without a background color, as in `less`, keeps the 5px below it too. A patched WezTerm is not in cache.nixos.org, so each update compiles. `programs.starship.settings.palette = lib.mkForce "gruvbox"` replaces the `black_ice` prompt colors |
| `homeModules.editor` | helix settings, languages, theme |
| `homeModules.steelix` | `sx`, steelix (Helix with the Steel plugin system) next to the release `hx`, with Grove (a file tree beside the editor), scopeline (breadcrumbs), git-panel, session.hx, oil, who, fresco, smooth-scroll and yank-flash, rainbow brackets and a `beans-dark-rainbow` theme for them. Needs `homeModules.editor` |
| `homeModules.niri-core` | animations, input, layout, misc, startup, theme, size presets per output and the strut toggle (see below). No binds, rules or outputs |
| `homeModules.niri-binds` | Every `lib.niri.binds` group, applied |
| `homeModules.niri-rules` | Every `lib.niri.rules` group, applied |
| `homeModules.toolkit` | GTK with adw-gtk3, which takes its colors from the palette, and Qt with Breeze through qt5ct and qt6ct, plus a `Smoothbrained` KDE color scheme that KDE apps can select |
| `homeModules.dms-theme` | The DMS colour mapping only |
| `homeModules.dms-settings` | A complete DMS config with defaults most people can live with: theme, launcher, notifications, lock screen (wallpaper without blur, under DMS's dark scrim), cursor, dash, the island notch bar on the right edge of every screen, a dock with launcher, apps and trash, a control center of built-in tiles, idle timeouts (lock and screen off after 15 min on AC, 5 min on battery, suspend after 15 min on battery only), the feature toggles and clipboard settings. Every value is a `mkDefault`, so a plain value overrides it, and lists such as `barConfigs` replace ours whole. Plugins, `enable` and `systemd` stay with the consumer. Needs `inputs.dms.homeModules.dank-material-shell` |
| `homeModules.dms-patches` | Patches the DMS package. Popouts such as the dash and the control center get two 45-degree cuts of 12px, top left and bottom right like windows. The island's notch gets cuts of 5px at both corners away from the screen edge and no flares, and what opens out of it, such as the launcher, gets the popouts' cuts. On a left or right bar the notch is 2px wider toward the desktop, which centers its content. The island gets 4px gaps between its home groups, around its clock and at its ends, where DMS uses 12px. A 45-degree cut replaces the arc where the dock and the bars meet the screen edge. The island's clock is 13px at weight 900, its weather icon 16px, and its temperature digits sit on the center line, moved 1px left. It polls system stats every 1s instead of 3s, also with the dash closed, and sets the dash clock to Chakra Petch with square corners, in white. The graphs of the system monitor take the theme's tertiary color, their second line primary. The dash mirrors its cards on a right-edge bar, where each card then has a resize handle on both sides. Click-through desktop widgets go on the background layer, which `niri-core` puts in the backdrop with the wallpaper, so they stay put when the workspace changes. A closed dock folder draws its icons without offscreen textures, which went blank on an NVIDIA card. Needs `inputs.dms.homeModules.dank-material-shell` |
| `homeModules.dms-calendar` | Runs Dux Calendar (`dcal`) as a user service and sets it as the DMS calendar backend, so the dash shows and creates events from Google, Microsoft, CalDAV, iCloud and iCal accounts. Accounts are added per machine with `dcal account add`. Needs `inputs.dms.homeModules.dank-material-shell` |
| `homeModules.zen-theme` | The Zen CSS only |
| `homeModules.zen-profile` | `zen-theme`, plus an activation step for the default Zen profile: a `user.js` from `lib.zen.allPrefs`, a `userChrome.css` and a `userContent.css` loading the theme, and the mods in `lib.zen.mods` |
| `homeModules.rebuild` | nh, patched so its build tree uses the palette (every nh update compiles because of it), and a `rebuild` shell function for zsh and Nushell: `nh os switch --keep-going`, plus `-o NAME...` to build flake inputs from their checkouts (`--override-input NAME git+file://DIR` each, DIR being `~/<nixentials.rebuild.reposDir>/NAME`, default `~/Repos`, or zoxide's best match). The names run up to the next argument that starts with `-` or holds a `/` or `#`. `-o all`, or `-o` with no names, stands for the inputs in `nixentials.rebuild.inputs`. With `nixentials.rebuild.builder` set to an SSH host, rebuild offloads when that host answers within 3 s and keeps `localJobs` (default 2) builds here; `rebuild-local` then always builds here. `nixentials.rebuild.substituter` adds a binary cache on the builder as an extra substituter, only on those offloading runs. Also `rebuild-boot` and `rebuild-test` (with `-o`), `rollback`, `generations` and `gen-diff OLD NEW`, which compares two system generations |
| `homeModules.dms-diff` | `dms-diff`: the DMS settings changed in the running shell since the last rebuild, which DMS loses on restart (its settings.json is read-only), as Nix lines to paste, grouped by the .nix files that set each key. It searches `dms-settings` and the directories in `nixentials.dmsDiff.dirs` |
| `homeModules.zen-diff` | `zen-diff`: how the live Zen prefs (prefs.js) differ from the profile's user.js: changed values, new keys of Zen and its mods, and prefs of mods that are gone. `zen-profile` includes it |
| `homeModules.failed-units` | A user timer that looks for system and user units that failed, or that systemd cannot load, every 15 minutes, and shows each one once as a notification |
| `nixosModules.session` | niri with the strut and cut-corner patches (see below), xwayland, xwayland-satellite, portals, greetd + tuigreet, the terminal palette on the Linux console, gnome-keyring, zsh, dconf (GTK theming needs it), gvfs and tumbler, JetBrains Mono Nerd Font, Chakra Petch (the font in `dms-settings`), session env vars |
| `nixosModules.portable` | For a system that boots on any x86_64 machine, like an install on a USB stick: initrd drivers for USB, NVMe and SATA disks and USB keyboards, all redistributable firmware, both CPU microcodes, no NVRAM boot entries, zram swap, NetworkManager, and tools to inspect and repair disks (gparted, smartmontools, nvme-cli, ddrescue, testdisk and more) |
| `nixosModules.rescue` | A live ISO with the graphical session: nixpkgs' minimal installer plus `session` and `portable`. greetd logs `nixentials.rescue.user` (default `nixos`) into niri without a password. It adds forensics and recovery tools: sleuthkit, guymager, dc3dd and libewf for imaging, foremost for carving, volatility3, dislocker, chntpw and more. The user's home config stays with the consumer. Build `config.system.build.isoImage` |
| `nixosModules.installer` | A thin install ISO: nixpkgs' minimal installer plus `portable`, with flakes, NetworkManager on iwd, SSH with keys only, and the install tools, including `disko-install`. The console logs in `nixentials.installer.user` (default `nixos`) without a password. No system closure; installs fetch from substituters. Build `config.system.build.isoImage` |
| `nixosModules.remote-builder` | Distributed builds over SSH, as a template. Client: `nixentials.remoteBuilder.builders.<name>` (host key, user, systems, jobs, features) becomes a build machine with its host key pinned and an SSH config that fails fast when it is offline; the daemon logs in with root's `/root/.ssh/nix-builder`. Server: `nixentials.remoteBuilder.server` lets `clientKeys` log in as `user` and makes that user trusted. The module's header has the key setup |
| `nixosModules.watchlist` | Eval warnings for workarounds that wait on upstream, from the consumer's entries in `nixentials.watchlist`: packages not in nixpkgs yet (`landing`), features held back by a package's version (`blocked`), driver regressions, overlays whose version moved or whose fix landed (`fixed`), pinned packages whose version moved, pinned flake inputs, insecure allowances and disabled features. The last three warn on every rebuild |

## Layout

- `lib/` holds data and helpers, no modules: `colors.nix`, `dms.nix`, `firefox.nix`, `niri.nix` and `zen.nix`.
- `modules/` holds the home-manager modules. An output with several files gets a directory (`terminal`, `editor`, `niri`, `toolkit`, `dms-settings`); the rest are flat files. `dms-settings` has one file per section of the DMS settings sidebar.
- `nixos/` holds the NixOS modules: `session.nix`, `portable.nix`, `rescue.nix`, `installer.nix`, `remote-builder.nix` and `watchlist.nix`.
- `scripts/` holds the bash of `dms-diff` and `zen-diff`, which their modules package.
- `patches/` holds the niri patches that `nixosModules.session` applies and the WezTerm patches of `homeModules.terminal`.
- `icons/` holds the Nix logo in white and in gold. fastfetch shows the white one in the primary color.

## Using it

Follow your own nixpkgs, so only one lands in your closure:

```nix
inputs.nixentials = {
  url = "git+https://gitlab.com/smoothbraineddev/nixentials.git";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

Every `homeModules` output is a plain module, evaluated with your `pkgs`, except that
`homeModules.steelix` takes its plugins from the `helix-plugins` input. Make this flake's
`nixpkgs` follow yours, and `helix-plugins` builds with it too.

Import the convenience modules if you agree with the defaults:

```nix
home-manager.users.<you>.imports = [
  inputs.nixentials.homeModules.terminal
  inputs.nixentials.homeModules.editor
  inputs.nixentials.homeModules.niri-core
  inputs.nixentials.homeModules.niri-binds
  inputs.nixentials.homeModules.niri-rules
];
```

Or compose from the data when you want to change or drop something, which needs no
`mkForce` because `//` is right-biased:

```nix
programs.niri.settings.binds =
  with inputs.nixentials.lib.niri.binds;
  focus // movement // columns // workspaces // numbered // sizing // windows // lock
  // { "Mod+Return".action.spawn = "foot"; }   # wins over ours
  // myLaunchers;

programs.niri.settings.window-rules =
  inputs.nixentials.lib.niri.rules.defaults
  ++ inputs.nixentials.lib.niri.rules.inactive
  ++ myAppRules;
```

`mkForce` is only needed if you import `niri-binds` *and* want to change one of its
binds. Compose from `lib.niri.binds` instead.

## Presets per output

niri takes a `layout` block per output, but niri-flake's settings have no option for it.
`programs.niri.outputPresets` adds the size presets, keyed by the output names in
`programs.niri.settings.outputs`:

```nix
programs.niri.outputPresets."DP-2" = {
  preset-column-widths = [
    { fixed = 420; }
    { proportion = 0.5; }
  ];
  preset-window-heights = [ { fixed = 450; } ];
};
```

On that output the lists replace those in `programs.niri.settings.layout`. An output without
an entry keeps the general lists.

## Strut toggle

niri has no IPC action for struts. `niri-core` therefore appends one `include` line to the
config niri-flake generates. It points at `~/.config/niri/struts-override.kdl` by absolute
path and sets `optional=true`, which needs niri 26.04.

`niri-toggle-strut` switches that file between empty and the wide state. By default that
is a `struts` block with `right -31`. The `dms-settings` bar is a notch on the right edge,
36px thick and without an outer gap. Its `islandReserveThickness` is half a gap less, so that
its edge is halfway between a window and the next one behind it. -31 gives all of it back, so
a window sits one gap from the screen edge. Sides the wide state leaves out repeat
`programs.niri.settings.layout.struts`, because a later `struts` block replaces the earlier
one whole. niri reloads the file on change. The `struts` bind group puts the toggle on
`Mod+T`.

`programs.niri.strutToggle.wideStruts` sets the wide state for every output. For bars on
different edges, set `programs.niri.strutToggle.wideOutputs` instead, keyed by the
output names in `programs.niri.settings.outputs`:

```nix
programs.niri.strutToggle.wideOutputs = {
  "DP-3".left = -31;
  "DP-2".right = -31;
};
```

In this mode `niri-toggle-strut` flips only the focused output. It finds that output by
connector or by "make model serial", and the file has a section for each output that is
wide. niri uses the first `output` section that matches and does not merge a later one.
The file therefore repeats each wide output's rendered section with the struts in its
`layout`, and the include moves to the top of the generated config.

The file is writable and outside the store, so a value edited there applies at once and
lasts until the next toggle or switch. To keep a value, set it in `programs.niri.strutToggle`.
On every switch, the home-manager activation writes the file again from the new build for
the outputs that are wide. Without that step, a wide output would keep the position, mode,
scale and struts it had when it was toggled.

When the working area grows on one side, niri leaves every column that still fits where it
is, so windows stay beside the bar until a focus change. `nixosModules.session` patches
niri with `patches/niri-view-follows-strut.patch`, which moves the view by the growth. On
the left it does so unless a column already reaches past the old edge. On the right it does
so only when the rightmost column ends one gap before the old edge, because columns fill
from the left and a short row stays against the left edge.

`patches/niri-cut-corners.patch` changes the shader that rounds window corners, so
`geometry-corner-radius` sets the size of a 45-degree cut. The focus ring and the border follow
the cut, and a corner of 0 stays square. `lib.niri.rules.defaults` cuts the top left and bottom
right corners by 12px.

Both patches are an overlay on `pkgs.niri`, so a host that sets `programs.niri.package` to another
package does not get them.

## DMS niri includes

`config.kdl` stays niri-flake's, so the DMS niri module (`inputs.dms.homeModules.niri`)
can wrap it in its own includes. DMS's files load after the generated config and win
where both set something. The modules here already set what the other files would, so
only DMS's window rules, which open its own windows floating and opaque, need including:

```nix
programs.dank-material-shell.niri.includes.filesToInclude = [ "windowrules" ];
```

`dms-settings` keeps the rest in step with `niri-core` for a consumer that includes more:
the DMS cursor equals the niri cursor, and `niriLayoutGapsOverride = -2` keeps gaps out of
`dms/layout.kdl`. DMS's `outputs.kdl` places only the outputs DMS has seen, so keep
outputs in Nix.

## Calendar

`dms-calendar` makes Dux Calendar the DMS calendar backend and starts `dcal` with the
graphical session. It adds no accounts. dcal keeps them in its own state, so add them
once on each machine:

```bash
dcal account add caldav --name <name> --url https://dav.example.com --username <user>
dcal account add ical <feed-url>
dcal sync
```

`dcal account providers` lists the other account types. The CalDAV provider imports
the server's own calendars but not its subscriptions, at least with Nextcloud. Add each
subscribed feed with `dcal account add ical`.

DMS finds dcal through a socket in `$XDG_RUNTIME_DIR` and stops looking after a fixed
number of misses. If dcal was down for a while, run `systemctl --user restart dms`.

`dms-settings` keeps `enableCalendarEvents = true`, which installs khal for the `auto`
backend. With `dms-calendar` imported, khal goes unused.

## Zen

`zen-theme` writes two stylesheets to `~/.config/zen`: `customTheme.css` for the browser
itself and `customContent.css` for its own pages, such as settings and add-ons. Nothing
loads them until the profile has a `userChrome.css` importing the first, a
`userContent.css` importing the second and a `user.js` switching both on. `zen-profile`
links all three.

Zen creates the profile on first launch. Until `~/.config/zen/profiles.ini` exists the
activation step does nothing, so start Zen once and activate again.

The mods come from a pinned revision of `github:zen-browser/theme-store`, set in
`modules/zen-profile.nix`. The step copies `zen-themes.json` and `chrome/zen-themes/`
into the profile on every activation, so a mod toggled or updated in the browser is
reset by the next one. To add a mod, add its id to `lib.zen.mods`. To update the mods,
move the pin.

A profile has one `user.js`. If you want other prefs than `lib.zen.allPrefs`, do not
import `zen-profile`. Link your own file instead, from all groups or from some:

```nix
pkgs.writeText "user.js" (
  with inputs.nixentials.lib.zen;
  toUserJs (prefs.core // prefs.privacy // myPrefs)
)
```

The add-ons are an enterprise policy, which belongs to the package and not to the
profile. No module here installs Zen, so apply the policy where you install it. With
`github:youwen5/zen-browser-flake`, wrap the unwrapped package yourself. `.override`
on its `default` package drops `extraPolicies` without an error.

```nix
pkgs.wrapFirefox inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.zen-browser-unwrapped {
  pname = "zen-browser";
  extraPolicies = inputs.nixentials.lib.zen.policies;
}
```

## Colours

`colors.nix` is the only place hex values are defined. Add to `smoothbrained` first,
then reference from the other palettes.

Consumers reach the palette through a module arg rather than a relative import, which
is what lets files outside this repo theme against it:

```nix
_module.args.colors = inputs.nixentials.lib.colors;
```

Modules then take `{ colors, ... }`. Non-MD3 apps read `colors.smoothbrained.*`; apps
using MD3 role semantics read `colors.md3.*`; terminal apps read `colors.dank16.*`.

## The mkOrder contract

**Read this before adding lines to the wezterm config.** `wezterm/config.nix` builds
its Lua by concatenating `extraConfig` chunks at explicit `lib.mkOrder` positions:

| Order | Chunk |
|---|---|
| 100 | setup: the `config` table, window, font, cursor, keybindings |
| 1000 (default) | colours, from `theme.nix` |
| 9999 | `return config` |

A chunk added at the default order lands **between the colours and the `return`**. That
is usually harmless but is silent when it is not, so pass `lib.mkOrder` explicitly.

## Development

`nix develop`, or direnv through `.envrc`, provides nil, nixd and nixfmt.

## Checks

Nothing checks this flake automatically yet. It has no `checks` output and no CI
config, and its outputs use none of the `nixpkgs-stable`, `home-manager`, `niri` and
`dms` inputs. Consumers pin their own nixpkgs and this flake follows theirs, so a
consumer's bump can break a module here. Until a check exists, a consumer's rebuild is
where that shows up.
