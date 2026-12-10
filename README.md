# ios-specs

听云 iOS SDK 的 CocoaPods spec 仓库，自 2026-12-03 起取代公有 CocoaPods 仓（已只读，无法再发布）。决策见工作区 `docs/adr/0004-podspec-published-from-ios-specs.md` 与 `docs/adr/0006-plugins-as-independent-pods.md`。

## 布局

```
<Pod>/<version>/<Pod>.podspec
```

CocoaPods 私有 spec repo 标准布局：一个 pod 一个目录，版本一层子目录。每个 pod 独立版本、独立产物包：基础库是 `<version>.zip`，插件是 `<Pod>-<version>.zip`，包内根目录与包名一致。

## 当前内容

| pod | 版本 | 说明 |
| --- | --- | --- |
| `tingyunApp` | `2.18.0-zhongherenshou.1` | 基础库，中核人寿定制版 |
| `NBSCPUMonitorKit` | `1.0.2` | CPU 异常监控，依赖 `tingyunApp >= 2.18.0-zhongherenshou.1, < 3.0` |

**只放本次有变动的 pod。** `NBSOOM`、`TYGMKit`、`NBSReplayKit`、`TingyunLog` 本轮没有更新，仍由公有 CDN（`https://cdn.cocoapods.org/`）提供历史版本；等它们下一次发版时再进入本仓。同一个 pod 的同号版本不在两个源里各放一份，避免 `Found multiple specifications` 与依赖图不确定。

## 发布

在 SDK 源码工作区执行（发布机需要 `tingyunApp` 组织的 GitHub 写权限）：

```bash
scripts/publish-podspec.sh --pod NBSCPUMonitorKit --dry-run
scripts/publish-podspec.sh --pod NBSCPUMonitorKit
scripts/publish-podspec.sh --all
```

首次需要登记本机源：

```bash
pod repo add tingyun-ios-specs https://github.com/tingyunApp/ios-specs.git
```

## 约束

- **每个 pod 的版本真相是它自己源码仓的 tag**：`tingyunApp` 用 `v<semver>`（含客户后缀时如 `v2.18.0-zhongherenshou.1`），`scripts/verify-version.sh` 会校验；`SDK_Version` 只写基础版本（`2.18.0`）。
- 带客户后缀的版本是预发布版本（`2.18.0-zhongherenshou.1 < 2.18.0`），`~> 2.18`、`>= 2.18.0` 都不会匹配到它。
- 因此插件 podspec 不写 core 的版本下限，只写 `dependency 'tingyunApp'`：任何写死某个客户名的下限都会挡住其他客户的定制版。兼容性由发布说明与运行时检查保证。
- 只发变动的 pod：新增 `<Pod>/<new-version>/<Pod>.podspec`，其他目录不动。
- 插件 podspec 必须声明 `dependency 'tingyunApp'`（不写版本），否则客户只装插件会链接失败。
- 产物包内根目录名与包名一致（`<Pod>-<version>/<Pod>.xcframework`），podspec 用 `#{spec.version}` 插值。
