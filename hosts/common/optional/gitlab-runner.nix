{ pkgs, lib, config, ... }:
{
  boot.kernel.sysctl."net.ipv4.ip_forward" = true; # 1

  systemd.services.gitlab-runner = {
    serviceConfig.SupplementaryGroups = [ "docker" ];
  };

  # TODO: If we want to use podman: https://github.com/gabyx/nixos-gitlab-runner
  services.gitlab-runner = {
    enable = true;
    settings = {
      concurrent = 4;
      #checkInterval = 30;
    };
    services= {
      # runner for building in docker via host's nix-daemon
      # nix store will be readable in runner, might be insecure
      nix = with lib;{
        # File should contain at least these two variables:
        # `CI_SERVER_URL`
        # `REGISTRATION_TOKEN`
        # TODO How to use secrets for tokens and ssh keys? https://git.eisfunke.com/config/nixos/-/blob/main/nixos/server/gitlab-runner.nix
        authenticationTokenConfigFile = config.sops.templates."gitlab-runner-uoe-auth".path;
        # community managed, automatically updated nix image with flakes + commands pre-enabled
        #dockerImage = "nixpkgs/nix-flakes:nixos-${config.system.nixos.release}-${pkgs.system}";
        dockerImage = "alpine";

        # Inspired from https://github.com/pcboy/nix-glab-runner/blob/master/configuration.nix

        # FIXME: Configure server to run a cachix service and grab the binaries
        # from there instead of expecting local user to have run `nix develop`
        # or require to polute system /nix/store
        dockerVolumes = [
          "/certs/client"
          "/cache"
          "/nix/store:/nix/store:ro"
          "/nix/var/nix/db:/nix/var/nix/db:ro"
          "/nix/var/nix/daemon-socket:/nix/var/nix/daemon-socket:ro"
          "/var/run/docker.sock:/var/run/docker.sock"
          #"/var/run/podman/podman.sock:/var/run/docker.sock"
          #"${pkgs.bash}/bin/bash:/usr/bin/sh:ro"
          #"${pkgs.bash}/bin/bash:/bin/bash:ro"
          #"${pkgs.bash}/bin/bash:/usr/bin/bash:ro"
          #"${pkgs.bash}/bin/bash:/bin/sh:ro"
        ];

        # WARN: This is insecure, but I don't know how to use fuse otherwise
        # I need access to add the following parameters to the service:
        # --cap-add SYS_ADMIN --device /dev/fuse
        # -> I could copy the service module from upstream and tweak it
        # Fixup: Use podman instead of docker, furthermore, could pass
        # --cap-add SYS_ADMIN and --device /dev/fuse to constrain privileges
        #dockerPrivileged = true;
        dockerDisableCache = false;
        preBuildScript = pkgs.writeScript "setup-container" ''
          mkdir -p -m 0755 /nix/var/log/nix/drvs
          mkdir -p -m 0755 /nix/var/nix/gcroots
          mkdir -p -m 0755 /nix/var/nix/profiles
          mkdir -p -m 0755 /nix/var/nix/temproots
          mkdir -p -m 0755 /nix/var/nix/userpool
          mkdir -p -m 1777 /nix/var/nix/gcroots/per-user
          mkdir -p -m 1777 /nix/var/nix/profiles/per-user
          mkdir -p -m 0755 /nix/var/nix/profiles/per-user/root
          mkdir -p -m 0700 "$HOME/.nix-defexpr"
          . ${pkgs.nix}/etc/profile.d/nix-daemon.sh
          ${pkgs.nix}/bin/nix-channel --add https://nixos.org/channels/nixpkgs-unstable
          ${pkgs.nix}/bin/nix-channel --update nixpkgs
          ${pkgs.nix}/bin/nix-env -i ${concatStringsSep " " (with pkgs; [ nix cacert git openssh busybox])}
        '';
        environmentVariables = {
          ENV = "/etc/profile";
          USER = "root";
          NIX_REMOTE = "daemon";
          PATH = (pkgs.lib.strings.makeSearchPathOutput "bin" "bin" (
            with pkgs; [
              gnugrep
              coreutils
              nix
              openssh
              gitleaks
              bash
              git
            ]
          ))
          + ":/nix/var/nix/profiles/default/bin:/nix/var/nix/profiles/default/sbin:/bin:/sbin:/usr/bin:/usr/sbin";
          NIX_SSL_CERT_FILE = "/nix/var/nix/profiles/default/etc/ssl/certs/ca-bundle.crt";
          DOCKER_DRIVER = "overlay2";
          DOCKER_TLS_VERIFY = "1";
          DOCKER_CERT_PATH = "/certs/client";
        };
        tagList = [ "nix" "build" ];
      };
    };
  };

  sops.templates."gitlab-runner-uoe-auth".content = ''
    CI_SERVER_URL=https://git.ecdf.ed.ac.uk
    CI_SERVER_TOKEN="${config.sops.placeholder."gitlab-ci/token"}"
  '';

  sops.secrets."gitlab-ci/url" = {};
  sops.secrets."gitlab-ci/token" = {}; # This is the registration token when adding a new runner in gitlab webpage

}
