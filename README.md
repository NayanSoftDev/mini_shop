# Mini Shop

Mini Shop is a small Flutter app for browsing products and managing a shopping cart. It runs on Android and iOS, and gets product data from the public [DummyJSON API](https://dummyjson.com/docs/products). No API key is needed. Prices are shown in US dollars.

## Screenshots

The app screenshots are saved in the `screenshots/` folder.

<img src="screenshots/Screenshot_1797926172.png" width="180"> <img src="screenshots/Screenshot_1797926179.png" width="180"> <img src="screenshots/Screenshot_1797926208.png" width="180"> <img src="screenshots/Screenshot_1797926219.png" width="180"> <img src="screenshots/Screenshot_1797926222.png" width="180">
<img src="screenshots/Screenshot_1797926232.png" width="180"> <img src="screenshots/Screenshot_1797926239.png" width="180"> <img src="screenshots/Screenshot_1797926244.png" width="180"> <img src="screenshots/Screenshot_1797926262.png" width="180"> <img src="screenshots/Screenshot_1797926265.png" width="180">

## Requirements

- Flutter 3.50.1 (stable) and Dart 3.14.0
- Android builds: Android SDK
- iOS builds: macOS and Xcode

## Run the app

```sh
flutter pub get
flutter run
```

Build a release package:

```sh
flutter build apk --release
flutter build ios --release
```

The iOS build command must be run on macOS with Xcode installed. Installing or distributing an iOS app also needs Apple signing set up in Xcode.

## Tests and analysis

```sh
flutter analyze
flutter test
```

## Features

- Browse products in a two-column grid. More products load as you scroll.
- Search with a 400 ms debounce, or filter by category. Search and category filters are used separately.
- View product images, details, discounts and stock availability.
- Add items to the cart, adjust quantities up to the available stock, or remove them.
- See the cart count on the product list and product details screens.
- Cart data is saved with `shared_preferences` and remains after restarting the app.
- Checkout shows the subtotal, $5 delivery fee and total. Placing an order clears the cart and opens a confirmation screen.
- Light and dark themes, cached product images, loading placeholders, empty states and error messages with retry actions.

## Project structure

The app uses Provider for screen state and follows a feature-first structure. Providers call domain use cases, which depend on repository interfaces. Data layer repositories connect those interfaces to the API and local storage.

```text
lib/
  main.dart, app.dart, injection.dart  App startup and dependency setup
  core/                                Shared utilities, theme, errors and widgets
  features/
    products/                          Product API, logic and screens
    cart/                              Cart logic, storage and screens
    theme/                             Saved light/dark theme preference
test/                                  Unit and widget tests
```

## Current limitations

DummyJSON doesn't provide a combined search-and-category filter, so only one can be active at a time. Orders are local to the app; there is no payment processing or order history.
