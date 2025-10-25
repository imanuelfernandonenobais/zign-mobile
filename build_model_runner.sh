#!/bin/bash

echo "🚀 Running build_runner..."
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs

echo "🌐 Generating localizations..."
flutter gen-l10n --arb-dir=lib/languages --output-dir=lib/languages --no-synthetic-package

echo "✅ Done!"
