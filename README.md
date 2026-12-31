# Product Explorer

A Flutter mobile application for browsing products and viewing detailed product information using the [FakeStore API](https://fakestoreapi.com), built with **BLoC** (`flutter_bloc`), offline caching, and a monochrome black-and-white Material 3 interface.

## Features

- **Product Listing**: Displays product image (with loading placeholder and `errorBuilder` fallback), title, and price.
- **Responsive Grid & List Views**: Defaults to a responsive 2-column grid on mobile (scaling to 3–4 columns on tablets/desktops via `MediaQuery`), with a toggle to switch to list view.
- **Search & Sorting**: Real-time debounced search by title and sorting (`Default`, `Price: Low to High`, `Price: High to Low`, `Title: A–Z`).
- **Resilient UI States**: Animated skeleton loading cards, empty state, error state with **Retry**, and pull-to-refresh.
- **Product Details**:
  - Product image gallery with tap-to-open full-screen pinch-to-zoom viewer (`InteractiveViewer`).
  - Product title, price card, and full description.
  - **Add to Cart** (`CartCubit`) and **Buy Now** quick-checkout bottom sheet.
- **Offline Support**: Caches fetched products and product details in `SharedPreferences`. When offline, cached data remains browsable, searchable, and sortable with an **Offline mode** banner and retry option.
- **Debug API Logging**: Logs HTTP requests, response payloads, and errors in debug mode via `dart:developer`.

## Screenshots & Demo

- **Screen Recording**: [Watch App Demo](https://drive.google.com/file/d/1qLnxGrGapCVt2-SXp9I-4p5OuCZjiYC6/view?usp=drive_link)
- **Android APK**: [Download APK](https://drive.google.com/file/d/1MA7rqk0tLM1CCndXjIfREqU_XDqw9xqi/view?usp=drive_link)

| Product Listing (Grid) | Product Listing (List) | Product Details |
| :---: | :---: | :---: |
| ![Product Listing Grid](./screenshots/product_listing_grid.png) | ![Product Listing List](./screenshots/product_listing_list.png) | ![Product Details](./screenshots/product_detail.png) |

## Tech Stack

- **Framework**: Flutter (`3.38.x`) & Dart (`3.10.x`)
- **State Management**: `flutter_bloc` (`ProductListBloc`, `ProductDetailCubit`, `CartCubit`) & `equatable`
- **Networking**: `http` (`ApiClient` with timeout, error mapping, and `kDebugMode` logging)
- **Local Persistence**: `shared_preferences`
- **Testing**: `flutter_test`, `bloc_test`, `mocktail`

## Architecture Overview

The project follows a feature-first, layered architecture (`data` → `bloc` → `presentation`) with modular files (`<= 150` lines each):

```text
lib/
├── main.dart                                        # App entry & RepositoryProvider / MultiBlocProvider setup
├── core/
│   ├── error/
│   │   └── exceptions.dart                          # ApiException & NetworkException
│   ├── network/
│   │   └── api_client.dart                          # HTTP client wrapper with debug logging & error mapping
│   └── theme/
│       └── app_theme.dart                           # Monochrome black & white Material 3 theme
└── features/
    └── products/
        ├── data/
        │   ├── datasources/
        │   │   ├── product_local_data_source.dart   # SharedPreferences JSON cache
        │   │   └── product_remote_data_source.dart  # FakeStore REST API data source
        │   ├── models/
        │   │   └── product.dart                     # Product model
        │   └── repositories/
        │       ├── offline_product_filter.dart      # Local search & sort filtering
        │       ├── product_repository.dart          # Coordinates remote API + offline cache fallback
        │       └── product_results.dart             # Result wrappers with cache indicator
        └── presentation/
            ├── bloc/
            │   ├── cart_cubit.dart                  # Shopping cart state
            │   ├── product_detail_cubit.dart        # Detail refresh state
            │   ├── product_list_bloc.dart           # Product list BLoC
            │   ├── product_list_event.dart          # Product list events
            │   ├── product_list_fetcher.dart        # Fetch & error mapping helper
            │   └── product_list_state.dart          # Equatable list state
            ├── screens/
            │   ├── product_detail_screen.dart
            │   └── product_list_screen.dart
            └── widgets/
                ├── empty_state_view.dart
                ├── error_state_view.dart
                ├── full_screen_image_carousel.dart
                ├── gallery_overlays.dart
                ├── gallery_thumbnail_strip.dart
                ├── loading_view.dart
                ├── offline_banner.dart
                ├── product_card.dart
                ├── product_detail_bottom_bar.dart
                ├── product_grid_card.dart
                ├── product_header_section.dart
                ├── product_image_gallery.dart
                ├── product_list_body.dart
                ├── product_list_header.dart
                ├── product_price_card.dart
                ├── product_sort_menu.dart
                ├── product_thumbnail.dart
                ├── quick_checkout_sheet.dart
                └── state_views.dart
```

## Setup Instructions

1. **Prerequisites**
   - Flutter SDK (`3.38.x` or compatible) and Dart (`3.10.x` or compatible)
   - Android Studio (Android SDK) or a connected Android device / emulator / Chrome

2. **Clone & install dependencies**
   ```bash
   git clone https://github.com/Nandini200012/product_manager.git
   cd product_manager
   flutter pub get
   ```

3. **Run the application**
   ```bash
   flutter run
   ```

## Running Tests & Static Analysis

All 19 automated unit, BLoC, and widget tests run completely offline using `mocktail` and `bloc_test`, without depending on live API availability.

```bash
# Run static analysis
flutter analyze

# Run all unit, BLoC, and widget tests
flutter test
```
