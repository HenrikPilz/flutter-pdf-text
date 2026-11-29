#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint pdf_text.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'pdf_text'
  s.version          = '1.0.0'
  s.summary          = 'Read the text content of PDF documents.'
  s.description      = <<-DESC
A Flutter plugin to read the text content of PDF documents and convert it into strings.
                       DESC
  s.homepage         = 'https://github.com/AlessioLuciani/flutter-pdf-text'
  s.license          = { :file => '../LICENSE' }
  s.author           = 'Alessio Luciani'
  s.source           = { :path => '.' }
  s.source_files = 'pdf_text/Sources/pdf_text/**/*.swift'
  s.dependency 'Flutter'
  s.platform = :ios, '15.0'
  s.frameworks = 'PDFKit'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'
  s.resource_bundles = {'pdf_text_privacy' => ['pdf_text/Sources/pdf_text/PrivacyInfo.xcprivacy']}
end
