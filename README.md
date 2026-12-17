<div align="center">

<img src="https://api.iconify.design/lucide/sparkles.svg?color=%239C2A5B" width="80" alt="DM Beauty" />

# DM Beauty

**Hair and cosmetics shopping app for Ethiopia, built with Flutter and Clean Architecture**

Wigs Â· Bundles Â· Braids Â· Hair care Â· Makeup Â· Skin care Â· Fragrance, priced in **Ethiopian Birr (ETB)**

<p>
  <img src="https://skillicons.dev/icons?i=flutter,dart,androidstudio,apple" alt="Tech icons" />
</p>

![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)
![iOS](https://img.shields.io/badge/iOS-000000?style=for-the-badge&logo=apple&logoColor=white)

![Dio](https://img.shields.io/badge/dio-5.11-4B8BBE?style=flat-square)
![get_it](https://img.shields.io/badge/get__it-9.3-8E44AD?style=flat-square)
![go_router](https://img.shields.io/badge/go__router-18.2-E67E22?style=flat-square)
![Currency](https://img.shields.io/badge/currency-ETB-9C2A5B?style=flat-square)
![Architecture](https://img.shields.io/badge/architecture-clean-2ECC71?style=flat-square)

</div>

---

## <img src="https://api.iconify.design/lucide/smartphone.svg?color=%239C2A5B" width="24" align="top" alt="" /> Screenshots

<div align="center">
  <img src="docs/screenshots/home.png" width="250" alt="Home screen" />
  &nbsp;
  <img src="docs/screenshots/product.png" width="250" alt="Product details" />
  &nbsp;
  <img src="docs/screenshots/notifications.png" width="250" alt="Notifications" />
</div>

## <img src="https://api.iconify.design/lucide/sparkles.svg?color=%239C2A5B" width="24" align="top" alt="" /> Features

| | Feature | Details |
| :---: | --- | --- |
| <img src="https://api.iconify.design/lucide/store.svg?color=%239C2A5B" width="22" alt="" /> | **Shop** | Search, category filters, promo banners and a 2-column product grid |
| <img src="https://api.iconify.design/lucide/flame.svg?color=%239C2A5B" width="22" alt="" /> | **Trending now** | The six most popular products, ranked by reviews and rating |
| <img src="https://api.iconify.design/lucide/image.svg?color=%239C2A5B" width="22" alt="" /> | **Product details** | Swipeable photo gallery (3â€“5 photos) with thumbnails and pinch-to-zoom, rating, ETB price with discount, stock status, quantity and highlights |
| <img src="https://api.iconify.design/lucide/heart.svg?color=%239C2A5B" width="22" alt="" /> | **Saved** | Heart any product to save it; saved items stay on the device after restarts |
| <img src="https://api.iconify.design/lucide/shopping-bag.svg?color=%239C2A5B" width="22" alt="" /> | **Cart** | Quantity changes, a free-delivery progress bar and a live total |
| <img src="https://api.iconify.design/lucide/clipboard-check.svg?color=%239C2A5B" width="22" alt="" /> | **Checkout** | Name, Ethiopian phone number check (09â€¦ / 07â€¦), city, address and rider note |
| <img src="https://api.iconify.design/lucide/wallet.svg?color=%239C2A5B" width="22" alt="" /> | **Payment options** | Cash on delivery, telebirr or CBE Birr |
| <img src="https://api.iconify.design/lucide/gift.svg?color=%239C2A5B" width="22" alt="" /> | **Gift wrapping** | Optional wrap with a ribbon and card for ETB 150, plus a gift message of up to 120 characters |
| <img src="https://api.iconify.design/lucide/truck.svg?color=%239C2A5B" width="22" alt="" /> | **Delivery** | ETB 150 in Addis Ababa, ETB 350 to other cities, free over ETB 10,000 |
| <img src="https://api.iconify.design/lucide/bell.svg?color=%239C2A5B" width="22" alt="" /> | **Notifications** | Clean list grouped by Today, Yesterday and Earlier, with tabs, product thumbnails, price-drop alerts, swipe to delete with undo, and an unread badge |
| <img src="https://api.iconify.design/lucide/receipt.svg?color=%239C2A5B" width="22" alt="" /> | **Orders** | Order history with status, items and totals |

**Cities:** Addis Ababa, Adama, Bahir Dar, Dire Dawa, Gondar, Hawassa, Jimma, Mekelle, Dessie, Harar.

## <img src="https://api.iconify.design/lucide/blocks.svg?color=%239C2A5B" width="24" align="top" alt="" /> Architecture

```
â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”
â”‚  Presentation   pages Â· widgets Â· controllers â”‚
â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”¬â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜
                        â”‚ calls
â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â–¼â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”
â”‚  Domain         entities Â· use cases Â·        â”‚
â”‚                 repository interfaces         â”‚
â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â–²â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜
                        â”‚ implements
â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”´â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”
â”‚  Data           models Â· data sources Â·       â”‚
â”‚                 repository implementations    â”‚
â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”˜
```

- **get_it** registers every layer in `core/di/injection.dart`.
- **go_router** uses a `StatefulShellRoute` for the bottom tabs (Shop, Saved, Cart, Orders).
- **Dio** is set up in `core/network/` for when the backend is ready.

## <img src="https://api.iconify.design/lucide/folder-tree.svg?color=%239C2A5B" width="24" align="top" alt="" /> Project structure

```
lib/
â”œâ”€â”€ core/
â”‚   â”œâ”€â”€ di/            # get_it setup
â”‚   â”œâ”€â”€ error/         # exceptions & failures
â”‚   â”œâ”€â”€ network/       # Dio client & endpoints
â”‚   â”œâ”€â”€ result/        # Result<T>: Ok / Err
â”‚   â”œâ”€â”€ router/        # GoRouter, bottom-nav shell, paths
â”‚   â”œâ”€â”€ theme/         # white Material 3 theme & colors
â”‚   â”œâ”€â”€ utils/         # ETB currency formatting
â”‚   â””â”€â”€ widgets/       # shared UI pieces
â”œâ”€â”€ features/
â”‚   â”œâ”€â”€ products/      # catalog, home, trending, details
â”‚   â”œâ”€â”€ favorites/     # saved products (shared_preferences)
â”‚   â”œâ”€â”€ cart/          # cart state & page
â”‚   â”œâ”€â”€ orders/        # checkout, delivery, payment, history
â”‚   â””â”€â”€ notifications/ # in-app notifications
assets/data/products.json   # product catalog (22 items, ETB prices)
```

## <img src="https://api.iconify.design/lucide/rocket.svg?color=%239C2A5B" width="24" align="top" alt="" /> Getting started

```bash
git clone https://github.com/Gemeda4927/DM.git
cd DM
flutter pub get
flutter run
```

```bash
flutter analyze
flutter test
```

## <img src="https://api.iconify.design/lucide/settings.svg?color=%239C2A5B" width="24" align="top" alt="" /> Connecting a backend

The catalog comes from `assets/data/products.json`. Orders and notifications are stored in memory for now. To use a real API:

1. Set `baseUrl` in `lib/core/network/api_endpoints.dart`.
2. Add remote data sources that call it with Dio (for example `ProductRemoteDataSource`).
3. Swap the bindings in `lib/core/di/injection.dart`. The domain and UI layers stay the same.

For push notifications, connect Firebase Cloud Messaging and send incoming messages to the notifications data source.

## <img src="https://api.iconify.design/lucide/camera.svg?color=%239C2A5B" width="24" align="top" alt="" /> Image credits

Product and banner photos are from [Unsplash](https://unsplash.com). Both banner photos were taken in Addis Ababa, Ethiopia. Brand names in the catalog are sample data.

<div align="center">

<img src="https://api.iconify.design/logos/flutter.svg" width="20" align="center" alt="" /> Built with Flutter by [Gemeda4927](https://github.com/Gemeda4927)

</div>
