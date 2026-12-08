#!/bin/zsh
set -eu
cd "$(dirname "$0")"
mkdir -p "小小待办.app/Contents/MacOS"
cp Info.plist "小小待办.app/Contents/Info.plist"
sdk_path="$(xcrun --show-sdk-path)"
if [ -d /Library/Developer/CommandLineTools/SDKs/MacOSX15.4.sdk ]; then
    sdk_path=/Library/Developer/CommandLineTools/SDKs/MacOSX15.4.sdk
fi
swiftc -parse-as-library -O -target "$(uname -m)-apple-macosx14.0" -sdk "$sdk_path" -module-cache-path "${TMPDIR:-/tmp}/SwiftTodoModuleCache" -framework SwiftUI -framework AppKit main.swift -o "小小待办.app/Contents/MacOS/SwiftTodo"
codesign --force --sign - "小小待办.app"
if [[ "${1:-}" == "--test" ]]; then
    "小小待办.app/Contents/MacOS/SwiftTodo" --self-test
else
    open "小小待办.app"
fi
