# Reji

A macOS video app built with Flutter, designed so Claude can work with it over MCP.

> Early development. The project structure is in place; the features are still being built.

## Structure

| Path | Contents |
| --- | --- |
| `lib/` | The desktop app |
| `packages/reji_core` | Video model and templates |
| `packages/reji_mcp` | MCP commands |

## Getting started

You need Flutter 3.47 or later (Dart 3.13.7+), Xcode and CocoaPods.

```sh
git clone https://github.com/onurcanIsik/Reji.git
cd Reji
flutter pub get
flutter run -d macos
```

Run the checks before sending a change:

```sh
flutter analyze
flutter test
```

## Contributing

Issues and pull requests are welcome. For larger changes, please open an issue first.

## License

[MIT](LICENSE)
