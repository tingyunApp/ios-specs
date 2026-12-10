# ios-specs

听云 iOS SDK 的 CocoaPods 源。新版本发布在这个仓库；公有 CocoaPods 仓已只读，只能提供历史版本。

## 快速集成

Podfile 里声明两条 source：

```ruby
source 'https://github.com/tingyunApp/ios-specs.git'   # 听云 SDK 的新版本
source 'https://cdn.cocoapods.org/'                     # 第三方 pod 与历史版本

target 'YourApp' do
  pod 'tingyunApp', '2.18.0-zhongherenshou.1'   # 基础库，必装
  pod 'NBSCPUMonitorKit', '1.0.2'               # CPU 异常监控，按需
end
```

```bash
pod install
```

首次执行会自行拉取 Podfile 里声明的源；也可以先手动登记，便于后续 `pod repo update`：

```bash
pod repo add tingyun-ios-specs https://github.com/tingyunApp/ios-specs.git
```

### 为什么必须写两条 source

- 本仓只提供听云的新版本；历史版本（如 `NBSOOM 1.1.0`、`TYGMKit 1.0.5`、`NBSReplayKit 1.1.2`、`TingyunLog 1.0.4`）仍由 `cdn.cocoapods.org` 提供。
- 第三方 pod 只能从 `cdn.cocoapods.org` 解析。

只写 `ios-specs` 会解析不到第三方 pod；只写 CDN 拿不到听云的新版本。

## 当前可用版本

| pod | 版本 | 用途 | 来源 |
| --- | --- | --- | --- |
| `tingyunApp` | `2.18.0-zhongherenshou.1` | 基础库 | 本仓 |
| `NBSCPUMonitorKit` | `1.0.2` | CPU 异常监控 | 本仓 |
| `NBSOOM` | `1.1.0` | OOM 采集 | CDN |
| `TYGMKit` | `1.0.5` | 国密（module 名仍是 `NBSGMKit`，`#import <NBSGMKit/...>` 不变） | CDN |
| `NBSReplayKit` | `1.1.2` | 录屏 | CDN |
| `TingyunLog` | `1.0.4` | 日志回捞 | CDN |

各 pod 独立版本：只有它更新了才需要升级它，其余不动。

## 版本号规则

### 定制版是预发布版本

`2.18.0-zhongherenshou.1` 是客户定制版，在 CocoaPods 里属于预发布版本，比较规则是 `2.18.0-zhongherenshou.1 < 2.18.0`。因此：

| 写法 | 能否匹配到定制版 |
| --- | --- |
| `pod 'tingyunApp', '2.18.0-zhongherenshou.1'` | ✅ |
| `pod 'tingyunApp', '~> 2.18'` | ❌ |
| `pod 'tingyunApp', '>= 2.18.0'` | ❌ |

**定制版必须精确写版本号。** 这同时保证普通客户用 `~> 2.18` 时不会误装到别人的定制版。

### 插件不锁基础库版本

`NBSCPUMonitorKit 1.0.2` 要求基础库 ≥ 2.18.0，但 podspec 里只声明依赖、不写版本下限——因为定制版版本号带客户名后缀，任何写死某个客户名的下限都会挡住其他客户的定制版。

这意味着 **`pod install` 不会替你校验这条要求**。升级前请自行确认：

```ruby
pod 'tingyunApp', '2.18.0-zhongherenshou.1'   # 满足 ≥ 2.18.0
pod 'NBSCPUMonitorKit', '1.0.2'
```

基础库版本低于插件要求时，编译或运行期才会暴露问题，而不是在 `pod install` 阶段。

## 升级与更新

```bash
pod repo update tingyun-ios-specs   # 拉取本仓新发布的版本
pod install                         # 按 Podfile.lock 安装
pod update NBSCPUMonitorKit         # 只升级这一个 pod
```

`pod install` 只用本机已有的 spec 缓存；听了云发布新版本后必须先 `pod repo update`。

## 常见问题

| 现象 | 原因 | 处理 |
| --- | --- | --- |
| `Unable to find a specification for 'tingyunApp'` | 漏写 `ios-specs` 源，或本地缓存过期 | 补 `source` 行后 `pod repo update` |
| `~> 2.18` 找不到版本 | 定制版是预发布版本，范围约束匹配不到 | 精确写 `2.18.0-zhongherenshou.1` |
| 第三方 pod 或其他插件解析失败 | 只声明了 `ios-specs` | 追加 `source 'https://cdn.cocoapods.org/'` |
| 装不到刚发布的版本 | 本地 spec 缓存未更新 | `pod repo update tingyun-ios-specs` |
| 插件在旧基础库上崩溃 | 基础库低于插件要求（podspec 未锁版本） | 按上表升级 `tingyunApp` |
| 模拟器链接报 `NBSGMKit` 架构不支持 | `TYGMKit` 产物没有 arm64 模拟器切片 | 该 pod 已排除模拟器 arm64，Apple Silicon 用 x86_64（Rosetta）调试 |

## 维护者

### 目录布局

```
<Pod>/<version>/<Pod>.podspec
```

CocoaPods 私有 spec repo 标准布局，一仓多 pod。版本由目录体现，每个 pod 的版本真相是它自己源码仓的 tag（`v<semver>`；定制版把客户信息放进版本号后缀，tag 里保留完整版本）。

### 产物包命名

| pod | 包名 |
| --- | --- |
| `tingyunApp` | `<version>.zip` |
| 插件 | `<Pod>-<version>.zip` |

包内根目录与包名一致（如 `2.18.0-zhongherenshou.1/tingyunApp.xcframework`），podspec 用 `#{spec.version}` 插值。

### 发布

只发有变动的 pod，新增 `<Pod>/<new-version>/<Pod>.podspec` 即可，其他目录不动：

```bash
# 在 SDK 源码工作区执行
scripts/publish-podspec.sh --pod NBSCPUMonitorKit --dry-run
scripts/publish-podspec.sh --pod NBSCPUMonitorKit
scripts/publish-podspec.sh --all
```

前置条件：产物包已上传且可下载、源码仓已打对应 tag、版本一致性校验通过。同一个 pod 的同号版本不要在两个源里各放一份。
