Pod::Spec.new do |s|
  s.name         = 'tingyunApp'
  s.version      = '2.17.11'
  s.summary      = '听云 App 性能监控 SDK'
  s.description  = '听云 iOS SDK 的基础库与可选插件，插件以 subspec 形式按需集成。'
  s.homepage     = 'https://www.tingyun.com'
  s.license      = { :type => 'Copyright', :text => '北京基调网络股份有限公司©2015' }
  s.author       = 'TingYun'
  s.platform     = :ios, '9.0'

  # 全量包：根目录 iOS_<version>/ 下是 6 个 xcframework（含所有插件）。
  # 按需集成只减少链接进 App 的代码，下载量仍是全量包。
  s.source       = { :http => "https://download.tingyun.com/tingyunapp/ios_agent/iOS_#{s.version}.zip" }

  # 6 个产物都是静态归档（file -> current ar archive），按静态库 pod 处理。
  s.static_framework = true

  # 不写 subspec 时只装基础库，与旧版 pod 'tingyunApp' 的行为一致。
  s.default_subspecs = ['core']

  s.subspec 'core' do |ss|
    ss.vendored_frameworks = "iOS_#{s.version}/tingyunApp.xcframework"
    ss.source_files = "iOS_#{s.version}/tingyunApp.xcframework/ios-arm64/tingyunApp.framework/Headers/**/*.{h}"
    ss.frameworks = 'SystemConfiguration', 'Security', 'CoreTelephony', 'WebKit',
                    'QuartzCore', 'CoreGraphics', 'CFNetwork', 'JavaScriptCore'
    ss.library = 'z', 'c++', 'resolv'
    # 静态框架里的 PrivacyInfo.xcprivacy 不会自动进 App bundle，必须显式作为 resource 暴露，
    # 否则 App Store 侧缺隐私清单。其余 5 个产物不带该文件。
    ss.resource = "iOS_#{s.version}/tingyunApp.xcframework/ios-arm64/tingyunApp.framework/PrivacyInfo.xcprivacy"
    # 本产物（iOS_2.17.10 实测）自带 arm64 模拟器切片，旧 podspec 里排除 arm64 模拟器的设置必须去掉，
    # 否则 Apple Silicon 机器无法跑模拟器。注意 NBSGMKit 的产物没有 arm64 模拟器切片。
  end

  # 国密：subspec 用正名 TYGMKit，产物与 module 名仍是 NBSGMKit，
  # 客户的 #import <NBSGMKit/...> 不变（docs/adr/0001）。
  s.subspec 'TYGMKit' do |ss|
    ss.dependency 'tingyunApp/core'
    ss.vendored_frameworks = "iOS_#{s.version}/NBSGMKit.xcframework"
    ss.source_files = "iOS_#{s.version}/NBSGMKit.xcframework/ios-arm64/NBSGMKit.framework/Headers/**/*.{h}"
    # NBSGMKit 的产物只有 ios-arm64 与 ios-x86_64-simulator 切片，没有 arm64 模拟器切片；
    # 保留旧 NBSGMKit/TYGMKit pod 的排除行为，否则 Apple Silicon 在模拟器上链接失败。
    # 构建侧补齐 arm64 模拟器切片后应删掉这两行（docs/structure-review.md 有记录）。
    ss.pod_target_xcconfig = { 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'arm64' }
    ss.user_target_xcconfig = { 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'arm64' }
  end

  s.subspec 'NBSOOM' do |ss|
    ss.dependency 'tingyunApp/core'
    ss.vendored_frameworks = "iOS_#{s.version}/NBSOOM.xcframework"
    # 产物无对外头文件，只提供 vendored framework。
    ss.library = 'c++'
  end

  s.subspec 'NBSReplayKit' do |ss|
    ss.dependency 'tingyunApp/core'
    ss.vendored_frameworks = "iOS_#{s.version}/NBSReplayKit.xcframework"
    ss.source_files = "iOS_#{s.version}/NBSReplayKit.xcframework/ios-arm64/NBSReplayKit.framework/Headers/**/*.{h}"
  end

  s.subspec 'NBSCPUMonitorKit' do |ss|
    ss.dependency 'tingyunApp/core'
    ss.vendored_frameworks = "iOS_#{s.version}/NBSCPUMonitorKit.xcframework"
    ss.source_files = "iOS_#{s.version}/NBSCPUMonitorKit.xcframework/ios-arm64/NBSCPUMonitorKit.framework/Headers/**/*.{h}"
  end

  s.subspec 'TingyunLog' do |ss|
    ss.dependency 'tingyunApp/core'
    ss.vendored_frameworks = "iOS_#{s.version}/TingyunLog.xcframework"
    ss.source_files = "iOS_#{s.version}/TingyunLog.xcframework/ios-arm64/TingyunLog.framework/Headers/**/*.{h}"
    # 产物用到 deflate/inflate，缺 libz 会链接失败。
    ss.library = 'z'
  end
end
