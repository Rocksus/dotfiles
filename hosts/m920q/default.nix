{
    imports = [ 
        ../common 
        ./configuration.nix
        ./secrets.nix
        ./services
        ./sudo.nix
    ];

    utils = {
        podman.enable = true;
        openssh.enable = true;
        tailscale.enable = true;
    };
}
