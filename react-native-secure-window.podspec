require 'json'

package = JSON.parse(File.read(File.join(__dir__, 'package.json')))

Pod::Spec.new do |s|
  s.name           = 'react-native-secure-window'
  s.version        = package['version']
  s.summary        = package['description']
  s.description    = package['description']
  s.license        = package['license']
  s.author         = { 'Author' => 'author@example.com' }
  s.homepage       = 'https://example.com'
  s.platform       = :ios, '12.0'
  s.source         = { :git => '' }
  s.source_files   = 'ios/**/*.{h,m,mm}'
  s.requires_arc   = true

  s.dependency 'React-Core'
end
