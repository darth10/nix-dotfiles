{...}: {
  flake.modules.homeManager.git = {pkgs, ...}: {
    home.packages = [pkgs.git-graph];
    home.shellAliases.ggr = "git-graph -n 50 -r";

    programs.git = {
      enable = true;
      lfs.enable = true;

      settings = {
        user = {
          name = "Akhil Wali";
          email = "akhil.wali.10@gmail.com";
        };

        commit.gpgsign = true;
        user.signingkey = "CBA0458B682A8544";

        # Avoid using self.settings.username here:
        github.user = "darth10";
        merge.conflictstyle = "diff3";
        diff.colorMoved = "default";
      };
    };

    programs.delta = {
      enable = true;
      enableGitIntegration = true;

      options = {
        feature = "theme";
        navigate = true;
        theme = {
          dark = true;
          syntax-theme = "Nord";
        };
      };
    };
  };
}
