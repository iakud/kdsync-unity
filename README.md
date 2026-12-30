# kdsync-unity

Unity 包 `com.iakud.kdsync.unity`，提供 Kdsync 预编译 DLL 给 Unity 使用。

源码位于 [iakud/knoll](https://github.com/iakud/knoll) 仓库的 `kdsync/client` 目录，本仓库不再包含 C# 源码。

## 安装

在 Unity 项目的 `Packages/manifest.json` 中添加：

```json
"com.iakud.kdsync.unity": "https://github.com/iakud/kdsync-unity.git"
```

## 目录内容

- `Runtime/Kdsync.dll`：由 `knoll/kdsync/client` 编译的 netstandard2.1 程序集。
- `Runtime/Kdsync.pdb`：调试符号，Unity 中的异常堆栈可显示源码文件和行号。
- `Runtime/System.Runtime.CompilerServices.Unsafe.dll`：`Kdsync.dll` 的运行时依赖。
- `build.sh`：重新从 `knoll` 编译并更新上述文件的脚本。

## 更新 DLL

需要本机安装 .NET SDK，并且能够访问 GitHub。脚本会把 `knoll` 仓库拉取到本包的 `local/knoll` 目录（该目录已被 git 忽略），之后每次执行时自动更新：

```bash
./build.sh
```

脚本会执行：

```bash
dotnet build -c Release --nologo \
    -p:CopyLocalLockFileAssemblies=true \
    -p:PathMap="$PWD/local/knoll/kdsync/client/=/Kdsync/" \
    -p:EnableSourceLink=false \
    -o local/out \
    "local/knoll/kdsync/client/Kdsync.csproj"
```

其中 `PathMap` 会把 PDB 中的源码路径映射为 `/Kdsync/...`（例如 `/Kdsync/JsonWriter.cs`），避免暴露本机绝对路径；`EnableSourceLink=false` 用于避免 SDK 自动写入带本机路径的 SourceLink 信息。

然后把生成的 `Kdsync.dll`、`Kdsync.pdb` 和 `System.Runtime.CompilerServices.Unsafe.dll` 复制到 `Runtime/`。
