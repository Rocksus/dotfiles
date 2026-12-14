{
  config,
  pkgs,
  ...
}: {
  programs.go = {
    enable = true;
    env = {
      GOPATH = "${config.home.homeDirectory}/.go";
      GOBIN = "${config.home.homeDirectory}/.go/bin";
    };
  };

  home = {
    packages = with pkgs; [
      golangci-lint
      gotools
      delve
      impl
      revive
    ];

    sessionPath = [ "${config.home.homeDirectory}/.go/bin" ];
  };
}