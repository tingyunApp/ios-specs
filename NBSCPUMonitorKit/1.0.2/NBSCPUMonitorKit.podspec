Pod::Spec.new do |spec|
  spec.name         = 'NBSCPUMonitorKit'
  spec.version      = '1.0.2'
  spec.summary      = 'A static library for CPU usage collection'
  spec.homepage     = 'https://www.tingyun.com'
  spec.license      = { :type => 'Copyright', :text => '北京基调网络股份有限公司©2015' }
  spec.author       = 'tingyun'
  spec.platform     = :ios, '9.0'
  spec.source       = { :http => "https://download.tingyun.com/tingyunapp/ios_agent/NBSCPUMonitorKit-#{spec.version}.zip" }
  spec.static_framework = true
  spec.vendored_frameworks = "NBSCPUMonitorKit-#{spec.version}/NBSCPUMonitorKit.xcframework"
  # 头文件取设备切片，避免 ios-arm64* 同时命中 ios-arm64_x86_64-simulator 造成重复复制。
  spec.source_files  = "NBSCPUMonitorKit-#{spec.version}/*/ios-arm64/**/*.{h}"

  # 只声明依赖、不写版本约束：core 的定制版号带客户名后缀（如 2.18.0-zhongherenshou.1），
  # 预发布版本按字符串比较，任何写死某个客户名的下限都会挡住其他客户（2.18.0-xxx.1 比
  # 2.18.0-zhongherenshou.1 小还是大取决于字母序），而 >= 2.18.0 又匹配不到这类预发布版本。
  # 兼容性（本插件需要 core >= 2.18.0）由发布说明与 SDK 侧的运行时版本检查保证，
  # 不要在这里补版本下限。
  spec.dependency 'tingyunApp'
end
