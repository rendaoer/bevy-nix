{
  description = "Bevy game development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      rust-overlay,
    }:
    let
      cargoToml = builtins.fromTOML (builtins.readFile ./Cargo.toml);

      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      forAllSystems =
        f:
        nixpkgs.lib.genAttrs supportedSystems (
          system:
          let
            pkgs = import nixpkgs {
              inherit system;
              overlays = [ rust-overlay.overlays.default ];
            };

            # Bevy 编译期及运行期 (dlopen) 所需的系统库
            runtimeLibs = with pkgs; [
              udev # 手柄 / 输入设备 (gilrs)
              alsa-lib # 音频 (ALSA)
              vulkan-loader # Vulkan 图形后端
              # Wayland 支持
              wayland
              libxkbcommon
              # X11 支持
              libx11
              libxcursor
              libxi
              libxrandr
            ];
          in
          f {
            inherit pkgs runtimeLibs;
          }
        );
    in
    {
      devShells = forAllSystems (
        { pkgs, runtimeLibs }:
        let
          rustToolchain = pkgs.rust-bin.stable.latest.default.override {
            extensions = [
              "rust-src"
              "rust-analyzer"
              "clippy"
              "rustfmt"
            ];
            targets = [ "wasm32-unknown-unknown" ];
          };
        in
        {
          default =
            (pkgs.mkShell.override {
              # 使用 Clang + Mold 加速 Bevy 链接，并保留 Nix wrapper 的库路径配置
              stdenv = pkgs.stdenvAdapters.useMoldLinker pkgs.clangStdenv;
            })
              {
                nativeBuildInputs = with pkgs; [
                  rustToolchain
                  pkg-config
                ];

                buildInputs = runtimeLibs;

                # winit / wgpu 通过 dlopen 动态加载图形和窗口库
                LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath runtimeLibs;
                # 供 rust-analyzer 定位标准库源码
                RUST_SRC_PATH = "${rustToolchain}/lib/rustlib/src/rust/library";
              };
        }
      );

      packages = forAllSystems (
        { pkgs, runtimeLibs }:
        let
          rustToolchain = pkgs.rust-bin.stable.latest.default;
          rustPlatform = pkgs.makeRustPlatform {
            cargo = rustToolchain;
            rustc = rustToolchain;
          };
        in
        {
          default = rustPlatform.buildRustPackage {
            pname = cargoToml.package.name;
            version = cargoToml.package.version;

            src = pkgs.lib.cleanSource ./.;
            cargoLock.lockFile = ./Cargo.lock;

            # Release 打包时关闭 Cargo.toml 中默认启用的 dev / dynamic_linking
            buildNoDefaultFeatures = true;

            nativeBuildInputs = with pkgs; [
              pkg-config
              makeWrapper
            ];

            buildInputs = runtimeLibs;

            postInstall = ''
              if [ -d assets ]; then
                mkdir -p $out/share/${cargoToml.package.name}
                cp -r assets $out/share/${cargoToml.package.name}/assets
              fi

              wrapProgram $out/bin/${cargoToml.package.name} \
                --prefix LD_LIBRARY_PATH : ${pkgs.lib.makeLibraryPath runtimeLibs} \
                --set-default BEVY_ASSET_ROOT $out/share/${cargoToml.package.name}
            '';
          };
        }
      );
    };
}
