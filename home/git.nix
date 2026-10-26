{ pkgs, config, ... }:
let
  diff-formatter = pkgs.writeShellApplication {
    name = "adaptive-diff-formatter";
    runtimeInputs = [
      pkgs.difftastic
      pkgs.gawk
      pkgs.coreutils
      pkgs.ncurses
    ];
    text = ''
		available_cols="$3"
		widest=$(
			difft --color never --tab-width 2 --width 1000 --display side-by-side "$1" "$2" | awk 'length > max { max = length } END { print max+0 }'
		)

		if [ "$widest" -gt "$available_cols" ]; then
			echo "inline"
			display=inline
		else
			echo "side by side"
			display=side-by-side
		fi

		echo "$widest"
		echo "hiii $(tput cols)"
		echo "$available_cols"

		echo "$display"
		exec difft --color always --tab-width 2 --display "$display" "$1" "$2"
		exec difft --color always --tab-width 2 --width "$available_cols" --display "$display" "$1" "$2"
    '';
  };

  jj-forbid-push-all = pkgs.writeShellApplication {
    name = "jj-wrapper-forbidding-normal-push";
    runtimeInputs = [
      pkgs.jj
    ];
    text = ''
      if [[ "$1" == "git" && "$2" == "push" ]]; then
        has_bookmark=false

        for arg in "$@"; do
          if [[ "$arg" == "--bookmark" ]]; then
            has_bookmark=true
            break
          fi
        done

        if [[ "$has_bookmark" == false ]]; then
          echo "error: use 'jj git push --bookmark <bookmark>'" >&2
          exit 1
        fi
      fi

      command jj "$@"
    '';
  };
in
{

  home.shell.enableFishIntegration = true;

  programs.zoxide = {
    enable = true;
    enableBashIntegration = true;
    enableFishIntegration = true;
  };

  programs.git = {
    enable = true;
    settings = {
      user.name = "${config.programs.jujutsu.settings.user.name}";
      user.email = "${config.programs.jujutsu.settings.user.email}";
      rerere.enable = true;
      pull.rebase = true;
    };
    ignores = [
      ".direnv"
    ];
  };

  programs.direnv = {
    enable = true;
    enableBashIntegration = true;
    enableFishIntegration = true;
    nix-direnv.enable = true;
  };

  home.shellAliases = {
    "jj" = "${jj-forbid-push-all}/bin/jj-wrapper-forbidding-normal-push";
  };

  programs.jujutsu = {
    enable = true;
    settings = {
      user = {
        email = "git@yara.blue";
        name = "Yara";
      };

      git = {
        private-commits = "description(glob:'wip:*') | description(glob:'trial:*')";
        write-change-id-header = true;

        fetch = [
          "upstream"
          "origin"
        ];
        push = "origin";
        auto-local-bookmark = true;
      };

      ui = {
        # overridden for pager (see below)
        paginate = "auto";
        # pager = "${pkgs.delta}/bin/delta";
        # for delta
        # diff-formatter = ":git";
        diff-formatter = [
          "${diff-formatter}/bin/adaptive-diff-formatter"
          "$left"
          "$right"
          "$width"
        ];
        default-command = [
          "log"
          "--reversed"
          "--no-pager"
        ];

        revsets.log = "@ | ancestors(tronk()..(visible_heads() & mine()), 2) | tronk()";
        # diff-editor = "${pkgs.meld}/bin/meld";
      };
    };
  };

  programs.mergiraf = {
    enable = true;
    enableGitIntegration = true;
    enableJujutsuIntegration = true;
  };
}
