# Vim plugins, linked into ~/.vim/pack/plugins/start so Vim loads them natively.
# Versions are pinned by flake.lock (and the rev below). ~/.vimrc comes from
# vim/.vimrc.
{ lib, pkgs, ... }:
let
  plugins = [
    (pkgs.vimUtils.buildVimPlugin {
      pname = "tokyonight-vim";
      version = "2026-12-09";
      src = pkgs.fetchFromGitHub {
        owner = "ghifarit53";
        repo = "tokyonight-vim";
        rev = "4e82e0f0452a6ce8f387828ec71013015515035a";
        hash = "sha256-ui/6xv8PH6KuQ4hG1FNMf6EUdF2wfWPNgG/GMXYvn/8=";
      };
    })
  ];
in {
  home.file = lib.listToAttrs (map (p:
    lib.nameValuePair ".vim/pack/plugins/start/${p.pname}" { source = p; }
  ) plugins);
}
