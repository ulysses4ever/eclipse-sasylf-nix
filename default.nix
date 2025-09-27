with import <nixpkgs> {};
# { lib, stdenv, fetchurl, fetchzip, unzip, eclipses }:

rec {

  # Helper for the case where we have only plugin JAR.
  buildEclipsePluginNoFeature =
    { name, srcPlugin ? null, srcPlugins ? [], ... } @ attrs:

      assert srcPlugin == null -> srcPlugins != [];
      assert srcPlugin != null -> srcPlugins == [];

      let
        srcs = if (srcPlugin != null) then [ srcPlugin ] else srcPlugins;
      in
        eclipses.plugins.buildEclipsePluginBase (attrs // {
          buildCommand = ''
            dropinDir="$out/eclipse/dropins"
            mkdir -p $dropinDir
            for plugin in ${toString srcs}; do
              cp -v $plugin $dropinDir/$(stripHash $plugin)
            done
          '';
        });

  sasylf = buildEclipsePluginNoFeature rec {
    pname = "sasylf";
    version = "1.5.0";
    name = "${pname}-${version}";
    srcPlugin = fetchurl {
      url = "https://github.com/boyland/sasylf/releases/download/v1.5.0/org.sasylf_1.5.0.v20201210.jar";
      sha256 = "1cchhvhi0g2i94x5j8gc1abags6lznzh9n5qhykkm5bv19l0w0i8";
    };
  };

  eclipseSasylf = eclipses.eclipseWithPlugins {
    eclipse = eclipses.eclipse-platform;
    plugins = [sasylf];
  };
}
