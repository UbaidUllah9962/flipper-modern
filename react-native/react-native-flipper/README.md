# react-native-flipper

This package exposes JavaScript bindings to talk from React Native JavaScript directly to flipper.

This package might also be required by other Flipper plugins for React Native.

## Installation

Run the following command in the root of your React Native project

`yarn add react-native-flipper`

Note that this package requires React Native 0.62 or higher.

### iOS Integration (React Native 0.74+)

React Native removed built-in Flipper support starting from version 0.74. To integrate Flipper in newer versions:

1. Add the following to your `ios/Podfile`:

```ruby
require_relative '../node_modules/react-native-flipper/use_flipper'

target 'YourApp' do
  # ... your other pods ...
  
  use_flipper!({'Flipper' => '0.273.0'})
  post_install do |installer|
    flipper_post_install(installer)
    # ... other post_install steps ...
  end
end
```

2. Run `pod install` in your `ios/` directory.

The version in `use_flipper!` should match the version of your Flipper desktop app.

### Yoga Version Conflicts (Expo / React Native 0.74+)

If you're using Expo or React Native 0.74+ and getting a Yoga version conflict error like:

```
[!] CocoaPods could not find compatible versions for pod "Yoga":
  FlipperKit/FlipperKitLayoutComponentKitSupport depends on ComponentKit (~> 0.31) which depends on Yoga (~> 1.14)
  expo-modules-core depends on Yoga (from React Native)
```

This is because `FlipperKitLayoutComponentKitSupport` depends on `ComponentKit`, which requires an older version of Yoga (1.14) that conflicts with React Native's Yoga 3.x.

**Solution:** Use `use_flipper_no_component_kit!` instead of `use_flipper!`:

```ruby
require_relative '../node_modules/react-native-flipper/use_flipper'

target 'YourApp' do
  # ... your other pods ...
  
  # Use this to avoid Yoga conflicts with Expo/RN 0.74+
  use_flipper_no_component_kit!({'Flipper' => '0.273.0'})
  post_install do |installer|
    flipper_post_install(installer)
    # ... other post_install steps ...
  end
end
```

This excludes the `FlipperKitLayoutComponentKitSupport` subspec which is only needed for ComponentKit-based apps (rarely used in modern React Native).

## Usage

How to build Flipper plugins is explained in the flipper documentation:
[Creating a Flipper plugin](https://fbflipper.com/docs/extending/index).
Building a Flipper plugin involves building a plugin for the Desktop app, and a plugin that runs on a Device (Native Android, Native IOS or React Native). This package is only needed for the plugin that runs on the mobile device, in React Native, and wants to use the JavaScript bridge.

This package exposes one method: `addPlugin`.
The `addPlugin` accepts a `plugin` parameter, that registers a client plugin and will fire the relevant callbacks if the corresponding desktop plugin is selected in the Flipper Desktop. The full plugin API is documented [here](https://fbflipper.com/docs/extending/create-plugin).

## Example

An example plugin can be found in [FlipperTicTacToe.js](https://github.com/facebook/flipper/blob/main/react-native/ReactNativeFlipperExample/FlipperTicTacToe.js).

The corresponding Desktop plugin ships by default in Flipper, so importing the above file and dropping the `<FlipperTicTacToe />` component somewhere in your application should work out of the box.

The sources of the corresponding Desktop plugin can be found [here](https://github.com/facebook/flipper/tree/main/desktop/plugins/rn-tic-tac-toe).
