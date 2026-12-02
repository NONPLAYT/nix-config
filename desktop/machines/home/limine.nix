{ lib, modulesPath, ... }:

let
  module = "system/boot/loader/limine/limine.nix";
  dir = modulesPath + "/system/boot/loader/limine";

  patch = file: from: to:
    let src = builtins.readFile (dir + "/${file}"); in
    assert lib.assertMsg (lib.hasInfix from src) "limine.nix: ${file} no longer contains the patched code";
    builtins.replaceStrings [ from ] [ to ] src;

  installer = builtins.toFile "limine-install.py" (patch "limine-install.py"
    (lib.concatLines [
      "    config_header += config_entry("
      "        1, current_system_boot_spec, str(config(\"distroName\")), time, generation"
      "    )"
    ]) "");
in
{
  disabledModules = [ module ];
  imports = [
    (builtins.toFile "limine.nix" (builtins.replaceStrings
      [ "./limine-install.py" ]
      [ "${installer}" ]
      (patch "limine.nix" ''"default_entry: 1\n"'' ''"default_entry: 2\n"'')))
  ];
}
