Pod::Spec.new do |s|
  s.name             = 'nizam_ios'
  s.version          = '1.0.0'
  s.summary          = 'Location and compass bridges for Nizam on iOS.'
  s.homepage         = 'https://github.com/Flux-Egy/Nizam'
  s.license          = { :type => 'Proprietary' }
  s.author           = { 'Nizam' => 'nizam@example.invalid' }
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.dependency 'Flutter'
  s.frameworks       = 'CoreLocation'
  s.platform         = :ios, '13.0'
  s.swift_version    = '5.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
end
