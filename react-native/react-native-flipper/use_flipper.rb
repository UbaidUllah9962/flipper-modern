# Copyright (c) Meta Platforms, Inc. and affiliates.
#
# This source code is licensed under the MIT license found in the
# LICENSE file in the root directory of this source tree.

# This file provides use_flipper! and flipper_post_install methods
# for integrating Flipper in React Native projects after Flipper
# support was removed from React Native core (RN 0.74+).
#
# Usage in your Podfile:
#   require_relative '../node_modules/react-native-flipper/use_flipper'
#
#   target 'YourApp' do
#     # ... your other pods ...
#
#     use_flipper!({'Flipper' => '0.273.0'})
#     post_install do |installer|
#       flipper_post_install(installer)
#     end
#   end

def use_flipper!(versions = {})
  flipper_version = versions['Flipper'] || '0.273.0'

  # Store flipper version for use in flipper_post_install
  $flipper_version = flipper_version

  pod 'FlipperKit', '~>' + flipper_version, :configuration => 'Debug'
  pod 'Flipper', '~>' + flipper_version, :configuration => 'Debug'
end

# Alternative function that excludes ComponentKit support to avoid Yoga conflicts
# Use this if you're using Expo or React Native 0.74+ and getting Yoga version conflicts
def use_flipper_no_component_kit!(versions = {})
  flipper_version = versions['Flipper'] || '0.273.0'

  $flipper_version = flipper_version

  pod 'FlipperKit/Core', '~>' + flipper_version, :configuration => 'Debug'
  pod 'FlipperKit/FlipperKitLayoutPlugin', '~>' + flipper_version, :configuration => 'Debug'
  pod 'FlipperKit/FlipperKitNetworkPlugin', '~>' + flipper_version, :configuration => 'Debug'
  pod 'FlipperKit/FlipperKitUserDefaultsPlugin', '~>' + flipper_version, :configuration => 'Debug'
  pod 'Flipper', '~>' + flipper_version, :configuration => 'Debug'
end

def flipper_post_install(installer)
  # Find the Flipper pod
  flipper_pods = installer.pod_targets.select { |pod| pod.name == 'Flipper' || pod.name.start_with?('Flipper') }

  flipper_pods.each do |pod|
    if pod.respond_to?(:to_hash)
      pod_hash = pod.to_hash
      if pod_hash['build_settings']
        build_settings = pod_hash['build_settings']
        # Add Flipper definitions
        build_settings['GCC_PREPROCESSOR_DEFINITIONS'] ||= ['$(inherited)']
        build_settings['GCC_PREPROCESSOR_DEFINITIONS'] << 'FB_SONARKIT_ENABLED=1'
        build_settings['GCC_PREPROCESSOR_DEFINITIONS'] << 'FOLLY_NO_CONFIG=1'
        build_settings['GCC_PREPROCESSOR_DEFINITIONS'] << 'FOLLY_HAVE_CLOCK_GETTIME=1'
        build_settings['GCC_PREPROCESSOR_DEFINITIONS'] << 'FOLLY_USE_LIBCPP=1'
        build_settings['GCC_PREPROCESSOR_DEFINITIONS'] << 'FOLLY_HAVE_LIBGFLAGS=0'
        build_settings['GCC_PREPROCESSOR_DEFINITIONS'] << 'FOLLY_HAVE_PREADV=0'
        build_settings['GCC_PREPROCESSOR_DEFINITIONS'] << 'FOLLY_HAVE_PWRITEV=0'
      end
    end
  end

  # Handle FlipperKit framework search paths
  installer.pods_project.targets.each do |target|
    if target.name == 'FlipperKit' || target.name.start_with?('Flipper')
      target.build_configurations.each do |config|
        config.build_settings['CLANG_CXX_LANGUAGE_STANDARD'] = 'c++14'
      end
    end
  end
end
