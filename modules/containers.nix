{ ... }:

{

  virtualisation = {
    containers.enable = true;
    containers.registries.settings = {
      unqualified-search-registries = [ "docker.io" ];
    };
    oci-containers.backend = "podman";
    podman = {
      enable = true;
      dockerCompat = true;
      defaultNetwork.settings.dns_enabled = false;
    };
  };

}
