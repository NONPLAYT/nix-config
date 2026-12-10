{ lib, ... }:

{
  options.proxy.adminForwards = lib.mkOption {
    type = lib.types.attrsOf (lib.types.submodule {
      options = {
        address = lib.mkOption {
          type = lib.types.str;
          description = "Address on the node the name resolves to for admins.";
        };
        port = lib.mkOption {
          type = lib.types.port;
          description = "TCP port an admin dials on `<name>.xctrl`; it is kept as is.";
        };
      };
    });
    default = { };
    description = ''
      Loopback services on this node that admins reach through mihomo by
      dialling `<name>.xctrl:<port>`. The client must hand mihomo the name, not
      an address; everyone else resolves it to loopback and is rejected.
    '';
  };
}
