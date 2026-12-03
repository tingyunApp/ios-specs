# ios-specs

听云 iOS SDK 的 CocoaPods spec 仓库，自 2026-12-03 起取代公有 CocoaPods 仓（已只读，无法再发布）。决策见工作区 `docs/adr/0004-podspec-published-from-ios-specs.md` 与 `docs/adr/0005-single-pod-with-subspecs.md`。

## 布局

```
tingyunApp/<version>/tingyunApp.podspec
```

CocoaPods 私有 spec repo 标准布局：一个 pod 一个目录，版本一层子目录。本仓只承载一个 pod。

## 交付形态

单 pod `tingyunApp`，插件是 subspec：

| subspec | 产物 |
| --- | --- |
| `core`（默认） | `tingyunApp.xcframework` |
| `TYGMKit` | `NBSGMKit.xcframework`（module 名仍是 `NBSGMKit`） |
| `NBSOOM` | `NBSOOM.xcframework` |
| `NBSReplayKit` | `NBSReplayKit.xcframework` |
| `NBSCPUMonitorKit` | `NBSCPUMonitorKit.xcframework` |
| `TingyunLog` | `TingyunLog.xcframework` |

```ruby
pod 'tingyunApp'                                   # 只装 core
pod 'tingyunApp', :subspecs => ['NBSOOM', 'TYGMKit']   # 按需链接
```

按需集成只减少链接进 App 的代码，客户仍下载含全部插件的全量包（`iOS_<version>.zip`）。

## 发布

在 SDK 源码工作区执行（发布机需要 `tingyunApp` 组织的 GitHub 写权限）：

```bash
scripts/publish-podspec.sh --dry-run     # 打印将执行的推送命令
scripts/publish-podspec.sh               # 版本一致性 -> pod repo push
scripts/publish-podspec.sh --local-only  # 只写本机副本，演练用
```

首次需要登记本机源：

```bash
pod repo add tingyun-ios-specs https://github.com/tingyunApp/ios-specs.git
```

## 约束

- 版本号来自主 SDK 的 git tag（`v<semver>`），由发版脚本回写，不要手改。
- 新版本必须大于公有仓上 `tingyunApp` 的最新版本（当前 2.17.10），否则同一 pod 在两个源里出现同号歧义。
- 历史版本不迁入本仓，老版本继续由 `https://cdn.cocoapods.org/` 提供。
- 客户集成方式见工作区 `docs/integration.md`。
