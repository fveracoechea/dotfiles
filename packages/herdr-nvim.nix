{
  vimUtils,
  src,
  version,
}:
vimUtils.buildVimPlugin {
  pname = "herdr-nvim";
  inherit src version;
}
