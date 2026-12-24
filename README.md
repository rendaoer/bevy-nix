# Bevy Nix Flake Template

用于快速初始化 **Bevy + NixOS / Nix Flakes** 游戏开发项目的模板仓库。

## 特性

- **Bevy 0.20**（Rust Edition 2024），预配置 `dev`（启用 `bevy/dynamic_linking` 与依赖 `opt-level = 3`）、`release` 与 `wasm-release` 编译配置
- **Rust 工具链（`rust-overlay`）**：最新 `stable` 工具链，包含 `rust-src`、`rust-analyzer`、`clippy`、`rustfmt` 及 `wasm32-unknown-unknown` 目标，并设置 `RUST_SRC_PATH`
- **快速链接**：通过 `stdenvAdapters.useMoldLinker pkgs.clangStdenv` 启用 Clang + Mold 链接器
- **完整的 Linux 运行时依赖**：ALSA、udev（手柄）、Vulkan、Wayland 与 X11，并自动配置 `LD_LIBRARY_PATH`
- **Release 打包（`packages.default`）**：自动从 `Cargo.toml` 读取项目名与版本，打包时关闭 `dev` / `dynamic_linking` 并通过 `wrapProgram` 注入运行时库路径
- **支持 `direnv`**：内置 `.envrc`（`use flake`）

## 使用方法

### 创建新项目

```nu
# 从本地路径创建
nix flake new -t /home/dao/Projects/bevy-game my-bevy-game

# 或从远程仓库创建（替换为你的仓库地址）
nix flake new -t github:<username>/<repo> my-bevy-game
```

### 在已有空目录中初始化

```nu
nix flake init -t /home/dao/Projects/bevy-game
# 或
nix flake init -t github:<username>/<repo>
```

## 初始化后步骤

1. 编辑 `Cargo.toml`，修改 `package.name`（`flake.nix` 会自动读取该名称与版本号）。
2. 进入开发环境：
   ```nu
   # 使用 direnv 自动加载
   direnv allow

   # 或手动进入开发 shell
   nix develop -c nu
   ```
3. 运行项目（首次运行会自动生成 `Cargo.lock`）：
   ```nu
   cargo run
   ```
4. 构建独立 Release 包（需已生成 `Cargo.lock` 且纳入版本控制）：
   ```nu
   nix build
   ```

## 目录结构

```text
.
├── flake.nix         # Flake 模板索引（零 inputs，导出 templates.default / templates.bevy）
├── README.md
└── template/         # 实际复制给新项目的模板内容
    ├── .envrc
    ├── .gitignore
    ├── Cargo.toml
    ├── flake.nix
    └── src/
        └── main.rs
```
