{
  description = "Nix flake template for Bevy game development";

  outputs =
    { self }:
    {
      templates = {
        bevy = {
          path = ./template;
          description = "Bevy (Rust) game development template with Nix Flake, Mold linker, and Wayland/X11/Vulkan support";
          welcomeText = ''
            # Bevy Nix Flake 项目已初始化

            ## 下一步
            1. 编辑 `Cargo.toml` 修改 `package.name`（`flake.nix` 会自动同步项目名与版本号）
            2. 进入开发环境：
               - 使用 direnv：`direnv allow`
               - 或手动进入：`nix develop -c nu`（或 `nix develop`）
            3. 运行项目（首次运行会自动生成 `Cargo.lock`）：
               `cargo run`
            4. 构建独立 Release 包（需先生成 `Cargo.lock` 并纳入版本控制）：
               `nix build`
          '';
        };

        default = self.templates.bevy;
      };
    };
}
