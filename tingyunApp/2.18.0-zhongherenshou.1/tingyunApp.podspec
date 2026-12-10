Pod::Spec.new do |s|
  s.name         = 'tingyunApp'
  s.version      = '2.18.0-zhongherenshou.1'
  s.summary      = '听云 App 性能监控 SDK'
  s.description  = '听云 iOS SDK 的基础库，客户定制版本。插件（NBSOOM、TYGMKit、NBSReplayKit、NBSCPUMonitorKit、TingyunLog）各自是独立 pod，按需引入。'
  s.homepage     = 'https://www.tingyun.com'
  s.license      = { :type => 'Copyright', :text => '北京基调网络股份有限公司©2015' }
  s.author       = 'TingYun'
  s.platform     = :ios, '9.0'

  # 每个 pod 一个独立产物包，全量包不再作为任何 pod 的 source。
  # 基础库的包名就是版本号本身（与插件包的 <Pod>-<version>.zip 不同），包内根目录同名。
  s.source       = { :http => "https://download.tingyun.com/tingyunapp/ios_agent/#{s.version}.zip" }

  # 产物是静态归档（file -> current ar archive）。
  s.static_framework = true
  s.vendored_frameworks = "#{s.version}/tingyunApp.xcframework"
  # 头文件取设备切片：6 个产物都带 ios-arm64。不要用 ios-arm64*，它会同时命中
  # ios-arm64_x86_64-simulator，同一批头文件被复制两次。
  s.source_files = "#{s.version}/tingyunApp.xcframework/ios-arm64/tingyunApp.framework/Headers/**/*.{h}"

  # 静态框架里的 PrivacyInfo.xcprivacy 不会自动进 App bundle，需显式作为 resource 暴露，
  # 安装后应出现在 .app 根目录（发布前需实测确认落点）。
  s.resource = "#{s.version}/tingyunApp.xcframework/ios-arm64/tingyunApp.framework/PrivacyInfo.xcprivacy"

  s.frameworks = 'SystemConfiguration', 'Security', 'CoreTelephony', 'WebKit',
                 'QuartzCore', 'CoreGraphics', 'CFNetwork', 'JavaScriptCore'
  # z: 产物有 6 个 deflate/inflate 未定义符号；c++: 16 个 C++ 符号；
  # resolv: 产物引用 _res_9_ninit / _res_9_nclose / _res_9_ndestroy（两个切片都有）。
  s.library = 'z', 'c++', 'resolv'
end
