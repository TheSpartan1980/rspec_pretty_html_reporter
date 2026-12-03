# RSpec Pretty HTML Reporter Android Example

An example demonstrating how to use **RSpec Pretty HTML Reporter** with **Appium** for Android UI testing.

## Dependencies

- [Node.js](https://nodejs.org/en/) ≥ 18.x
- [Ruby](https://www.ruby-lang.org/en/) ≥ 3.3.0
- [Android SDK](https://developer.android.com/studio) with platform tools
- [ADB](https://developer.android.com/tools/adb) (included in Android SDK)
- Appium v2.x with `appium-uiautomator2-driver` installed

## Installation

### 1. Clone and Navigate

```bash
git clone git@github.com:thespartan1980/rspec_pretty_html_reporter.git
cd rspec_pretty_html_reporter/examples/android
```

### 2. Install Node.js Dependencies

```bash
npm install
```

`appium-uiautomator2-driver@4.0.0` is declared in `package.json`, so `npm install` installs the
driver alongside the server. You can confirm it with:

```bash
npx appium driver list --installed
```

### 3. Install Ruby Dependencies

```bash
bundle install

# If bundler is not installed
# gem install bundler
```

## Configuration

### Appium v2 Setup

For Appium v2, the driver is installed separately. The example uses:
- `appium@2.19.0` (server)
- `appium-uiautomator2-driver@4.0.0` (Android driver)
- `appium_lib@17.0.0` (Ruby bindings)

Appium 3 is the current major and the driver 9.x line targets it. This example is deliberately
pinned to Appium 2 for now; the Appium 3 move is a separate change.

### Android Requirements

Ensure you have the following:

1. Android SDK Platform Tools installed
2. A running Android emulator or connected device
3. `ANDROID_HOME` environment variable set
4. `android-sample-app.apk` in the `apks/` directory

See the [Appium Android Requirements](https://github.com/appium/appium#android-requirements) for details.

## Running Tests

### Run All Tests

```bash
bundle exec rake
```

### Run Specific Test Suites

```bash
# Addition tests
bundle exec rake spec:addition

# Subtraction tests
bundle exec rake spec:subtraction

# Multiplication tests
bundle exec rake spec:multiplication

# Division tests
bundle exec rake spec:division
```

### Run Without Reporter

```bash
bundle exec rspec --format documentation
```

## Reports

HTML reports are generated in the `./reports/` directory with timestamps:

```
reports/
├── 20241203-143022/
│   ├── overview.html
│   ├── addition.html
│   ├── subtraction.html
│   ├── multiplication.html
│   ├── division.html
│   ├── resources/           # Bootstrap, Chart.js, jQuery
│   ├── screenshots/         # Failed test screenshots
│   └── screenrecords/       # Test session recordings
```

### Report Features

- **Overview**: Summary of all test runs
- **Individual Test Reports**: Detailed results per feature file
- **Screenshots**: Captured by this example when an example fails
- **Screen Records**: Video recordings of test sessions
- **Bootstrap 4**: Responsive layout with the framework bundled by the reporter
- **Interactive Charts**: Visual test statistics

The reporter writes one timestamped directory per run under `REPORT_PATH` (default `./reports/`).
It does not support a `configure` block, and RSpec's `--out` is ignored; use `REPORT_PATH`.

### Custom Report Location

Set the `REPORT_PATH` environment variable to customize the output directory:

```bash
REPORT_PATH=./custom-reports bundle exec rake
```

## Troubleshooting

### Appium v2 Driver Issues

If you encounter driver compatibility errors:

```bash
# Reinstall the Android driver
npx appium driver uninstall uiautomator2
npx appium driver install uiautomator2@4.0.0
```

### Missing APK File

Ensure `apks/android-sample-app.apk` exists before running tests:

```bash
ls -la apks/android-sample-app.apk
```

### Ruby Version Mismatch

This example requires Ruby ≥ 3.3.0. Check your version:

```bash
ruby --version
# Should show 3.3.0 or higher
```

## Project Structure

```
android/
├── Gemfile              # Ruby dependencies
├── package.json         # Node.js dependencies
├── Rakefile             # Test runner tasks
├── .rspec               # RSpec configuration
├── spec/
│   ├── spec_helper.rb   # Appium setup
│   ├── features/
│   │   ├── addition_spec.rb
│   │   ├── subtraction_spec.rb
│   │   ├── multiplication_spec.rb
│   │   └── division_spec.rb
│   └── support/
│       └── utils/
│           ├── adb.rb       # ADB utility module
│           ├── path.rb      # Report-relative path helpers
│           └── screen.rb    # Screenshot/screenrecord helpers
└── reports/             # Generated HTML reports
```

## License

MIT License
