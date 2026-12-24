# Product Explorer

A Flutter mobile application for browsing products and viewing detailed product information using the [DummyJSON Products API](https://dummyjson.com/docs/products), built with **BLoC** (`flutter_bloc`), offline caching, and a monochrome black-and-white Material 3 interface.

## Features

- **Product Listing**: Displays product thumbnails (with loading and `errorBuilder` fallbacks), category, title, brand, discounted and original prices, discount percentage, and rating badges.
- **Grid & List Views**: Toggle seamlessly between a horizontal list view and a responsive 2/3-column grid view (`MediaQuery`-aware for all mobile screen sizes).
- **Search, Categories, Sorting & Pagination**:
  - Infinite scroll pagination (`limit` and `skip`).
  - Debounced search (`/products/search?q=...`).
  - Category filter chips (`/products/categories` and `/products/category/{slug}`).
  - Sorting (`Default`, `Price: Low to High`, `Price: High to Low`, `Top Rated`, `Title: A–Z`).
- **Resilient UI States**: Animated skeleton loading cards, empty state, error state with **Retry**, and pull-to-refresh.
- **Product Details**:
  - Swipeable image gallery with page indicator dots and thumbnail strip.
  - Tap any image to open a full-screen swipeable & pinch-to-zoom carousel (`InteractiveViewer`).
  - Price summary card with discount badge and stock availability chip.
  - Full specifications (SKU, minimum order quantity, weight, dimensions, warranty, shipping, return policy, barcode), tags, and customer reviews.
  - **Add to Cart** (`CartCubit`) and **Buy Now** quick-checkout bottom sheet.
- **Offline Support**: Caches fetched products, product details, and categories in `SharedPreferences`. When offline, cached data remains browsable, searchable, and sortable with an **Offline mode** banner and retry option.
- **Debug API Logging**: Logs HTTP requests, response payloads, and errors in debug mode via `dart:developer`.

## Screenshots & Demo

- **Screen Recording**: [Watch App Demo](https://drive.google.com/file/d/1KjiMHmZFe2JFMuRH3q45Mg_eJo3BSnRO/view?usp=sharing)
- **Android APK**: [Download APK](https://drive.google.com/file/d/12kG28pm5n3hdr7aRIlAEWRvvRPVWc8ze/view?usp=sharing)

| Product Listing | Product Details |
| :---: | :---: |
| ![Product Listing](./screenshots/product_listing_page.jpeg) | ![Product Details](./screenshots/product_detail_page.jpeg) |

| Product Details (Specs & Reviews) | Offline Mode |
| :---: | :---: |
| ![Product Details Specs](./screenshots/product_detail_page2.jpeg) | ![Offline Mode](./screenshots/offline_page.jpeg) |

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
        │   │   └── product_remote_data_source.dart  # DummyJSON REST API data source
        │   ├── models/
        │   │   ├── product.dart                     # Product model
        │   │   ├── product_category.dart            # ProductCategory model
        │   │   ├── product_metadata.dart            # Dimensions, ProductReview, ProductMeta
        │   │   └── products_response.dart           # Paginated API response
        │   └── repositories/
        │       ├── offline_product_filter.dart      # Local search/category/sort filtering
        │       ├── product_repository.dart          # Coordinates remote API + offline cache fallback
        │       └── product_results.dart             # Result wrappers with cache indicator
        └── presentation/
            ├── bloc/
            │   ├── cart_cubit.dart                  # Shopping cart state
            │   ├── product_detail_cubit.dart        # Detail refresh state
            │   ├── product_list_bloc.dart           # Product list BLoC
            │   ├── product_list_event.dart          # Product list events
            │   ├── product_list_fetcher.dart        # Page fetch & error mapping helper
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
                ├── info_row.dart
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
                ├── product_spec_section.dart
                ├── product_thumbnail.dart
                ├── quick_checkout_sheet.dart
                ├── rating_badge.dart
                ├── review_card.dart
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

All 23 automated unit, BLoC, and widget tests run completely offline using `mocktail` and `bloc_test`, without depending on live API availability.

```bash
# Run static analysis
flutter analyze

# Run all unit, BLoC, and widget tests
flutter test
```
