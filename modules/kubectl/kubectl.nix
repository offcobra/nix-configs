# Part of feature `kubectl` (home-manager). Every file defining
# flake.modules.homeManager.kubectl is merged into that one feature.
{
  flake.modules.homeManager.kubectl =
    { lib, pkgs, ... }:

    let
      kube-aliases = {
        # Kubectl Aliases
        k9 = "k9s";
        k = "kubecolor";
        kc = "kubectx";
        kn = "kubens";
        ks = "kc && kn";
        kw = "kc && k9";

       # kubectl = "/usr/bin/kubectl";

        # K exec sh into pod
        ke = "kex sh";

        # Debugging
        debug_pod = "k run -i --tty --rm debug --image=ubuntu:latest --restart=Never -n default -- /bin/bash";

        # Cleanup failed pods...
        clean_pods = "k delete pods --field-selector status.phase=Failed --all-namespaces";

        # Cleanup failed pods..
        clean_jobs = "k delete jobs --field-selector status.successful=0 --all-namespaces";

        # CleanUp pods & jobs
        k_clean = "clean_pods && clean_jobs";

        # Kubectl Explain Stuff
        kh = "k explore";

        # K Logs
        kl = "kubetail";

        # K exec shell
        kshell = "k exec -ti";
      };
    in
    {

      # Kube Packages
      home.packages = with pkgs; [
        # k plugin manager
        krew

        k3d
        rancher
        kubetail
        kubectl
        kubectx
        kubecolor
        kubectl-neat
        kubectl-tree
        kubernetes-helm
        kubectl-explore
        kubectl-node-shell
        # kubectl-graph

      ];

      # Shell Aliases for kubectl
      programs.bash.shellAliases = kube-aliases;
      programs.fish.shellAliases = kube-aliases;
    };
}
