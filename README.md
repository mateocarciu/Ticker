# Ticker

Haptic scroll wheel for macOS. Feel every notch.

## Install

### Prerequisites

- macOS 13+
- Swift

### Setup

1. Clone/navigate to the project

2. Build the app:

   ```bash
   swift build
   ```

3. Run:

   ```bash
   swift run
   ```

4. Grant **Accessibility permission** when prompted (or manually in System Settings > Privacy & Security > Accessibility).

## Usage

- **Enable/Disable**: Use the switch in the status card
- **Quick Presets**: Ultra Light, Light, Medium, Heavy
- **Fine Tune**: Toggle "Advanced Settings" to adjust threshold, presence, and hardness

## Technical

- Global scroll interception via `CGEvent.tapCreate`
- Per-notch haptic feedback with configurable presence (2% to 100%)
- Emission accumulation for ultra-soft modes (skip N% of notches)
- Single global profile applied to all apps

## Requirements

- Accessibility permission must be granted in System Settings
- Works on MacBooks with Taptic Engine
