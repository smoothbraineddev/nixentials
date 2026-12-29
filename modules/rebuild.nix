# `rebuild`, in zsh and nushell: `nh os switch --keep-going`, so one failure does not stop
# the other builds, with two additions.
#
# `-o NAME...` (or `--override NAME...`) builds the flake inputs NAME from their checkouts:
# each becomes --override-input NAME git+file://DIR, uncommitted changes to tracked files
# included (a new file needs `git add` first). DIR is ~/<reposDir>/NAME if that is a git
# checkout, otherwise zoxide's best match for NAME. The names run up to the next argument
# that starts with `-` or holds a `/` or `#`, which input names cannot, so an installable
# after them still reaches nh. `-o all`, or `-o` with no names, stands for every input in
# `inputs`. This hides nh's own -o (--out-link).
#
# With `builder` set, rebuild first checks that its SSH server answers (ssh-keyscan, which
# needs no login). If it does, the build is
# offloaded (nixosModules.remote-builder) and only `localJobs` builds run here; otherwise
# everything builds here. `rebuild-local` always builds here. With `substituter` set too,
# an offloading rebuild also passes it as an extra substituter, so the builder's cache is
# only listed while the builder answers.
#
# Also: `rebuild-boot` and `rebuild-test` (nh os boot / test, with -o too), `rollback`,
# `generations` to list the system generations, and `gen-diff OLD NEW` to compare two.
# The module installs nh as well, with its build tree in the colors of the palette.
{ config, lib, pkgs, ... }:
let
  cfg = config.nixentials.rebuild;
  inherit (lib) mkOption types;
  colors = import ../lib/colors.nix;
  rgb = hex: "Color::Rgb(${colors.hexToRgb hex})";
  pink = rgb colors.smoothbrained.hot_pink;
  cyan = rgb colors.smoothbrained.teal;
  # nh draws its build tree with the rom crate and has no setting for the colors. Waiting builds
  # are most of the tree, so they take the accent instead of the terminal's blue. Running builds
  # are yellow, with their hosts and log prefixes, and finished ones keep rom's green. Transfers
  # are cyan. rom colors the recap by column and a transfer's host like a build's, so both need
  # a change in the code. The patch makes every nh update compile locally.
  nh = pkgs.nh.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace $cargoDepsCopy/*/rom-*/src/types.rs \
        --replace-fail "planned:        Color::Blue" "planned: ${pink}" \
        --replace-fail "cpu_heavy:      Color::Magenta" "cpu_heavy: ${pink}" \
        --replace-fail "download:       Color::Cyan" "download: ${cyan}" \
        --replace-fail "upload:         Color::Magenta" "upload: ${cyan}" \
        --replace-fail "host:           Color::Magenta" "host: Color::Yellow" \
        --replace-fail "log_prefix:     Color::Indexed(67)" "log_prefix: Color::Yellow"
      substituteInPlace $cargoDepsCopy/*/rom-*/src/display/summary.rs --replace-fail \
        'cell(0, theme.running)' \
        'cell(0, if label == "Builds" { theme.running } else { theme.download })'
      substituteInPlace $cargoDepsCopy/*/rom-*/src/display/tree.rs --replace-fail \
        'transfer.host), theme.host)' 'transfer.host), self.transfer_color(transfer))'
    '';
  });
  all = lib.concatStringsSep " " cfg.inputs;
  substArgs = lib.optionalString (cfg.substituter != null) "--option extra-substituters ${cfg.substituter} ";
  aliases = {
    generations = "sudo nix-env --list-generations --profile /nix/var/nix/profiles/system | less +G";
    rollback = "nh os rollback";
  };
in
{
  options.nixentials.rebuild = {
    inputs = mkOption {
      type = types.listOf types.str;
      default = [ ];
      example = [ "nixentials" ];
      description = "Flake inputs that `-o all` builds from their checkouts.";
    };
    reposDir = mkOption {
      type = types.str;
      default = "Repos";
      description = "Directory of the checkouts, relative to the home directory.";
    };
    builder = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = "desktop";
      description = "Host of a remote builder whose SSH server is probed before offloading, or null for none.";
    };
    substituter = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = "http://desktop.home.arpa:5000";
      description = ''
        Binary cache on the builder, passed as --option extra-substituters only when the
        builder answers. The daemon must already trust its key, and the user must be in
        trusted-users.
      '';
    };
    localJobs = mkOption {
      type = types.int;
      default = 2;
      description = ''
        Builds that run here while offloading: the derivations marked preferLocalBuild
        (config files, wrappers), and anything else only while every remote slot is busy.
      '';
    };
  };

  config = {
    home.packages = [ nh ];

    programs.zsh.shellAliases = aliases;
    programs.nushell.shellAliases = aliases;

    programs.zsh.initContent = ''
      # Sets $reply to the arguments with the -o/--override shorthand expanded.
      _rebuild_args() {
        reply=()
        local dir name
        while (( $# )); do
          case $1 in
            -o|--override)
              shift
              local names=()
              while (( $# )) && [[ $1 != -* && $1 != */* && $1 != *'#'* ]]; do
                if [[ $1 == all ]]; then names+=(${all}); else names+=("$1"); fi
                shift
              done
              (( ''${#names} )) || names=(${all})
              for name in "''${names[@]}"; do
                dir=$HOME/${cfg.reposDir}/$name
                [[ -d $dir/.git ]] || dir=$(zoxide query -- "$name" 2>/dev/null)
                if [[ -z $dir ]]; then
                  print -u2 "rebuild: no checkout found for $name"
                  return 1
                fi
                reply+=(--override-input "$name" "git+file://$dir")
              done
              ;;
            *)
              reply+=("$1")
              shift
              ;;
          esac
        done
      }

      # Completes the input names after -o from `inputs` and `all`, skipping the ones
      # already given. fzf-tab, where loaded, shows them in fzf.
      _rebuild() {
        local i
        for (( i = CURRENT - 1; i > 1; i-- )); do
          [[ $words[i] == -* ]] || continue
          if [[ $words[i] == (-o|--override) ]]; then
            local -a seen=("''${(@)words[i+1,CURRENT-1]}") names=(${all} all)
            compadd -F seen -a names
            return
          fi
          break
        done
        compadd -- -o --override
      }
      compdef _rebuild rebuild rebuild-boot rebuild-test${lib.optionalString (cfg.builder != null) " rebuild-local"}

      rebuild-boot() {
        _rebuild_args "$@" || return
        nh os boot --keep-going "''${reply[@]}"
      }

      rebuild-test() {
        _rebuild_args "$@" || return
        nh os test --keep-going "''${reply[@]}"
      }

      # Compare two system generations: gen-diff 141 142
      gen-diff() {
        if [[ $# -ne 2 ]]; then
          echo "Usage: gen-diff <old-gen> <new-gen>"
          return 1
        fi
        nix store diff-closures /nix/var/nix/profiles/system-{$1,$2}-link
      }
    ''
    + (
      if cfg.builder == null then
        ''
          rebuild() {
            _rebuild_args "$@" || return
            nh os switch --keep-going "''${reply[@]}"
          }
        ''
      else
        ''
          rebuild() {
            _rebuild_args "$@" || return
            if [[ -n $(ssh-keyscan -T 3 ${cfg.builder} 2>/dev/null) ]]; then
              print -P '%F{cyan}▸%f ${cfg.builder} reachable — offloading'
              nh os switch --keep-going --max-jobs ${toString cfg.localJobs} ${substArgs}"''${reply[@]}"
            else
              print -P '%F{yellow}▸%f ${cfg.builder} unreachable — building local'
              nh os switch --keep-going "''${reply[@]}"
            fi
          }

          rebuild-local() {
            _rebuild_args "$@" || return
            nh os switch --keep-going --option builders "" "''${reply[@]}"
          }
        ''
    );

    programs.nushell.extraConfig = ''
      # The arguments with the -o/--override shorthand expanded.
      def rebuild-args [args: list] {
        mut out = []
        mut i = 0
        while $i < ($args | length) {
          let arg = $args | get $i
          if $arg in [-o --override] {
            $i += 1
            mut names = []
            while $i < ($args | length) and not ($args | get $i | str starts-with "-") and ($args | get $i) !~ '[/#]' {
              let given = $args | get $i
              $names = $names ++ (if $given == "all" { [${all}] } else { [$given] })
              $i += 1
            }
            if ($names | is-empty) { $names = [${all}] }
            for name in $names {
              let repo = $env.HOME | path join ${cfg.reposDir} $name
              let dir = if ($repo | path join .git | path exists) { $repo } else { ^zoxide query -- $name | str trim }
              $out = $out ++ [--override-input $name $"git+file://($dir)"]
            }
          } else {
            $out = $out ++ [$arg]
            $i += 1
          }
        }
        $out
      }

      def --wrapped rebuild-boot [...args] {
        ^nh os boot --keep-going ...(rebuild-args $args)
      }

      def --wrapped rebuild-test [...args] {
        ^nh os test --keep-going ...(rebuild-args $args)
      }

      # Compare two system generations: gen-diff 141 142
      def gen-diff [old: int, new: int] {
        nix store diff-closures $"/nix/var/nix/profiles/system-($old)-link" $"/nix/var/nix/profiles/system-($new)-link"
      }
    ''
    + (
      if cfg.builder == null then
        ''
          def --wrapped rebuild [...args] {
            ^nh os switch --keep-going ...(rebuild-args $args)
          }
        ''
      else
        ''
          def --wrapped rebuild [...args] {
            let args = rebuild-args $args
            let probe = (^ssh-keyscan -T 3 ${cfg.builder} | complete | get stdout | str trim)
            if $probe != "" {
              print "▸ ${cfg.builder} reachable — offloading"
              ^nh os switch --keep-going --max-jobs ${toString cfg.localJobs} ${substArgs}...$args
            } else {
              print "▸ ${cfg.builder} unreachable — building local"
              ^nh os switch --keep-going ...$args
            }
          }

          def --wrapped rebuild-local [...args] {
            ^nh os switch --keep-going --option builders "" ...(rebuild-args $args)
          }
        ''
    );
  };
}
