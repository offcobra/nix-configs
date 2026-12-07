# Feature `dev-tools` (home-manager)
{
  flake.modules.homeManager."dev-tools" =
    { config, pkgs, lib, ... }:

    let
      # Dev tools are only installed for:
      #   - ppuscasu (WSL work environment)
      #   - wally on the workstation host
      enableDevTools =
        config.settings.user.username == "ppuscasu"
        || (config.settings.user.username == "wally" && config.settings.system.hostname == "workstation");

      # The everyday Vault; the vsphere flake's lab-down restores it (LAB_COMPANY_VAULT).
      companyVault = "https://vault.fcbayern.cloud";

      dev-aliases = {
        # Alacritty Config keybinding for wsl
        term-conf="vim /mnt/c/Users/${config.settings.user.username}/AppData/Roaming/Alacritty/alacritty.toml";
        glaze="vim /mnt/c/Users/${config.settings.user.username}/AppData/Roaming/Alacritty/glazewm.yaml";

        # Python env for testing
        pa = ". ~/projects/devops/cli-nexgen/venv/bin/activate";
        pi = "source ~/projects/devops/nexgen_env.sh && pip install ~/projects/devops/cli-nexgen/";
        pai = "pa && pi";

        # Start AI service
        start-ai="sudo systemctl start ollama";
      };
    in
    lib.mkIf enableDevTools {
      # List of secondary Applications
      home.packages = with pkgs; [
        # SNMP
        #net-snmp
        sslscan

        # AI Agent
        claude-code

        # HashiCorp
        vault-bin
        boundary
        terraform
        terragrunt

        # vsphere cli
        govc

        # stackit
        stackit-cli
        awscli

        # DevSecOps
        trivy
        buildah

        # Start Docker
        (pkgs.writeShellScriptBin "start-docker" /*bash*/ ''
           echo "#=> Starting docker..."
           sudo systemctl start docker

           echo "#=> Fixing mount Points..."
           sudo mount --make-shared /tmp/
           sudo mount --make-shared /

           echo "#=> Reloading SystemD..."
           sudo systemctl daemon-reload
        '')
      ];

      services.podman = {
        enable = true;
      };

      # Dev Variables
      home.sessionVariables = {
         VAULT_ADDR = companyVault;
         LAB_COMPANY_VAULT = companyVault;
         NIXPKGS_ALLOW_UNFREE = "1";
      };

      # Shell Aliases for work
      programs.bash.shellAliases = dev-aliases;
      programs.fish.shellAliases = dev-aliases;

    };
}
