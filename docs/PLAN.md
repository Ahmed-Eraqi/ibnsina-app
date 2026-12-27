# IbnSina Pharma: Flutter App Plan

Last updated: 22 December 2026  
Status: Backend Batch 1, 2 & 3 + Flutter F1, F2, F3a, F3b & F4 complete; ready for Flutter F5 (Polish)

This file is the single source of truth for the Android app and for the remaining backend changes it needs. Anything marked **(proposed)** is a suggestion that has not been confirmed. Everything else is decided.

Local design reference: `docs/design_system.html`  
Online design reference: https://claude.ai/artifact/PoP7i8gttqKyF1znkKj64S

---

## 1. Overview

- **What:** an Android app where individual customers browse and order medicines and health products from IbnSina Pharma, which is the only provider. Admins are IbnSina staff and use the same app.
- **Customers are individuals, not pharmacies.** The "Name" field is the customer's full name.
- **Platform:** Android only, phone in portrait, English only. App name: **IbnSina Pharma**. Currency: **EGP**.
- **Backend:** the existing ASP.NET Core Web API (clean architecture, EF Core, SQL Server, JWT with rotating refresh tokens). The app never touches the database.
- **Demo catalog:** non-prescription items only. There is no Antibiotics category in the demo. A prescription flow is future work.
- **Data can be Arabic** (names, addresses are NVARCHAR). The app screens stay English.
- **Build style:** a mix of hand-typing (backend) and Antigravity's agent (Flutter), with small steps the learner can run and understand.
- **Deadline:** none fixed. Quality over speed.

---

## 2. Decisions log

### Flow
- First launch: 2 onboarding screens (using clean placeholder graphics for now), then a **unified 2-tab Auth screen** (`Sign In` / `Sign Up`) with a keyboard-aware collapsible blue header (morphing smoothly into a compact single-row bar when the keyboard opens) and a pinned bottom CTA bar. **Skip and browse products** always lands on Home (tab 0) as a guest (both on first launch and when opened from Cart, Orders, Profile, or Product Details).
- Later launches, logged out: open Home as a guest. A returning logged-in user restores the session.
- **Native launch & icon (done in Part A):** Custom adaptive app icon (`assets/images/logo.png` padded inside safe zone) and Android 12+ native splash (`#F3F3F3` background in both light and dark mode, centered rounded logo tile) fading smoothly into Flutter's `SplashScreen`.
- **Catalog visibility (confirmed):** Guests browse freely and see prices. Tapping **+ / Add to cart** sends them to Login, then the item is added automatically after they return.
- Cart, Orders and Profile tabs show a "Sign in" prompt for guests using the upgraded `AppEmptyState`.
- Customer bottom bar: **Home, Cart (count badge), Orders, Profile.** Styled as a **floating Frosted Liquid Glass capsule/pill** (`AppRadius.full` on all 4 corners, `AppSpace.l` horizontal margin, `AppSpace.m` above bottom safe area, `AppShadows.card`, `extendBody: true` with bottom list clearance, sliding active indicator pill, `HapticFeedback.selectionClick()`)—same floating capsule style for Admin bottom bar in F4.
- **Swipe-back navigation (done in Part A):** `CustomerShell` uses `PopScope` so swiping back on Cart, Orders, or Profile returns to the Home tab (exiting only when already on Home). Pushed detail screens pop back normally.
- Admins land on a **separate admin home** after login, with a "Switch to shopping" button. The shopping side shows "Back to admin" for admins.

### Home screen (top to bottom)
1. Logo row on the ambient background (scrolls away). Uses the refreshed gradient logo (`assets/images/logo.png`, white background—framed cleanly inside a soft white rounded tile on gradient headers). Right side: **Sign in** button for guests, avatar for logged-in users.
2. **Search bar** "Search products", **pinned** at the top while scrolling with Frosted Liquid Glass styling over a transparent sliver header.
3. **Slider:** live Admin-managed promotional banners from `GET /api/Banners` (rounded 28, auto-advancing when 2+ banners, dots, dark bottom scrim for crisp title/subtitle readability). Supports `None` (display-only), `Category` (filters Home to that category), and `Product` (opens Product Details) tap actions, and collapses cleanly when empty or while searching.
4. **Category buttons:** horizontally scrolling row, soft raised icon + label, with an "All" option.
5. **Product grid, 2 columns.**
- While the user types in search, the slider and category buttons collapse so results fill the screen.
- Search waits about 450 ms after typing stops before calling the API.
- Infinite scroll with 20 items per page.

### Product cards, discounts and product page
- Card: image tile (gradient placeholder when no image), stock badge, optional red discount badge (`-XX%`), name (2 lines max), price (or crossed-out `originalPrice` + red sale `price`), round gradient **+** button (40px visual circle inside a 48x48 tap area).
- **Discounts (Batch 2):** Server-driven via `Product.DiscountPrice`. API returns `price` (effective sale price), `originalPrice` (nullable), and `discountPercent` (nullable). When discounted, show a compact red `-XX%` badge (`AppColors.danger`), crossed-out `originalPrice` (`AppColors.textSecondary`), and sale `price` in `AppColors.danger`.
- **+ adds 1 to the cart immediately**, shows a short "Added to cart" toast and updates the badge. Tapping the rest of the card opens the product page.
- **Out of stock / unavailable:** fade only the image tile and disable/fade the **+** button—keep text, price, and badges at full opacity for readability. **Hidden (inactive) products never appear.**
- Stock labels shown to customers: **In stock / Low / Out of stock.** Low = 1 to 20 units, Out = 0. The server decides the label.
- Product page: **full screen.** Big image (`Hero` transition from Home), floating frosted round back button, stock badge, optional discount badge, category, name, price (with crossed-out original price if discounted), description, quantity stepper (max = stock). Total and "Add to cart" fixed in a frosted bottom bar.

### Cart
- Rows with image tile, name, price (with crossed-out `originalUnitPrice` + red `unitPrice` when discounted), quantity stepper, remove. "Clear cart" link. Total card with optional **"You save EGP XX.XX"** line when `totalSavings > 0`.
- Empty cart uses `AppEmptyState` with quick-jump live category chips that switch to Home pre-filtered to that category.
- A product hidden after being added shows with a faded image tile, "No longer available" label, and a Remove link. **Checkout stays disabled (`canCheckout == false`) until it is removed.**

### Checkout and orders
- Checkout asks for: delivery address, contact phone number, payment method.
- Address and phone are **prefilled from the account** and editable. `POST /api/Orders` supports optional `shippingAddress` (falls back to saved profile address), optional `contactPhone` (falls back to saved profile phone), `paymentMethod` (`CashOnDelivery` or `Card`), and `saveAddress` checkbox ("Save as my delivery address") that updates the account.
- Payment (Batch 2): **Cash on delivery** or **Card** (radio). Card shows a **fake card screen** (cardholder name, card number, expiry `MM/YY`, CVV) with local format checks. Card data is never stored or logged. Test cards: any valid 13–19 digit number (e.g. `4242 4242 4242 4242`) approves with a `FAKE-...` reference; any number ending in `0000` (e.g. `4242 4242 4242 0000`) declines.
- Order total = sum of discounted item subtotals. No delivery fee or tax for now. Keep the total calculation in one place so a fee can be added later.
- Order is created first, then paid (card). If payment fails the order stays `Pending` and `Unpaid`, and the user can retry or cancel.
- **Order status** (separate from payment): `Pending`, `Shipped`, `Delivered`, `Cancelled`. (`Paid` has been removed from `OrderStatus`.)
- **Payment status (Batch 2):** `Unpaid`, `Paid`, `Refunded`.
  - Card payment success: `Paid` immediately (with `paymentReference`).
  - Cash order: becomes `Paid` automatically when an admin marks it `Delivered`.
  - Unpaid card orders cannot be marked `Shipped` by an admin (`409 Conflict`).
  - Cancelled card order that was `Paid`: automatically refunded (`PaymentStatus = Refunded`).
- **Customers can cancel while the order is `Pending`** (until it ships). Cancel restores stock in one transaction and requires a confirmation dialog. Concurrency conflicts and repeat cancels return `409 Conflict`.
- Orders list: newest first, status chip + payment chip, pull to refresh. Order details: items (price snapshot), total, address, contact phone, payment method/status/reference, status.
- **Order again:** adds all still-available items to the cart and tells the user which were skipped.

### Profile & Register
- Profile: Full name, email, phone, address. Edit full name, phone, and address (`PUT /api/Auth/me`). Logout. Admins also see "Switch to admin".
- Register form: full name, email, **phone (optional)**, password (**min 8 characters, at least 1 uppercase, 1 lowercase, 1 number, and 1 special character**—matching backend `ValidationService`).

### Admin
First version includes:
- **Dashboard:** pending orders, low-stock and out-of-stock counts, **total sales (EGP, `Delivered` orders only)**, number of customers, last 5 orders, order counts by status.
- **Orders:** list with status filter, details (buyer name, email, phone, contact phone, payment method/status/reference), change status forward only (`Pending -> Shipped -> Delivered`), and **cancel while `Pending`** (restoring stock in one transaction).
- **Products:** list including hidden ones, search, add and edit (name, description, price, **optional discount price** validated `> 0` and `< price`, category dropdown, Gallery/Camera image upload via `POST /api/admin/uploads` with manual URL fallback, visible switch), show or hide, stock adjust (`PUT /api/admin/products/{id}/stock`).
- **Categories:** manage product categories (`GET/POST/PUT/DELETE /api/Categories`) — add, rename/edit description, and delete (surfacing `409 Conflict` for duplicate names or categories still assigned to products), reachable from Admin Products.
- **Banners:** manage Home promotional banners (`GET/POST/PUT/DELETE /api/admin/banners` + visibility toggle) with Gallery/Camera upload (`folder: 'banners'`), sort order, and `None`/`Category`/`Product` tap actions, reachable from the Admin Dashboard.
- **Low stock** list (Low and Out).
- **Users:** list, change role (cannot change own role).
- Admin bottom bar: Dashboard, Orders, Products, Users. Low stock reachable from the dashboard.

### Look and feel
- Blue and white, rounded, modern, not AI-looking. No emojis anywhere. Real Material icons only.
- Primary blue **#00518a**, background **#f3f3f3**, fields and cards **#ffffff**. Font **Nunito** (friendly and rounded).
- **Gradients, and only here:**
  - Primary gradient on main buttons, round add buttons, the unified Auth screen header, and the admin dashboard header: 135 degrees, `#00518a` to `#006aa8`.
  - **Ambient strong** (logo colors) on onboarding and splash.
  - **Ambient soft** (blues only) behind every other screen, admin included.
  - Product cards stay plain white `#FFFFFF`.
- Radii: 28 large surfaces, 20 buttons, fields and rows, fully round for chips and circles. Inner shapes use outer radius minus padding.
- Soft raised (neumorphic) style only on small round or square elements: back button, icon containers, stepper buttons, category buttons.
- Frosted Liquid Glass (`ClipRRect` + `BackdropFilter` blur + ~75–78% translucent white + 1.5px white rim + `AppShadows.card`) only on floating chrome: floating bottom nav capsule, pinned Home search bar, and Product Details floating back button + sticky bottom bar. Never on scrolling product cards (which stay solid white `#FFFFFF`).
- Every scrollable screen has the **bounce** effect at the end. Pull to refresh on products and orders.
- Loading: centered spinner, button spinner, and **grey skeleton cards** on the product grid.
- Touches included: pull to refresh, cart count badge, micro-haptics, subtle press bounce, Order again.

### Demo data
- 6 categories: Pain Relief, Vitamins and Supplements, Medical Supplies, Skin Care, Hair Care, Baby Care.
- About 25 non-prescription products with real brand names (for example Panadol), generic descriptions, EGP prices, and image files.
- One demo customer account and one demo admin account.
- Product photos of branded packaging belong to the brands: fine for a university demo, not for public use.

---

## 3. Backend status & remaining changes

### Live routes (verify exact DTO shapes in the backend repo or Swagger)
- **Auth:** `POST /api/Auth/register`, `POST /api/Auth/login`, `POST /api/Auth/refresh`, `POST /api/Auth/logout`, `GET /api/Auth/me`, `PUT /api/Auth/me`
- **Products:** `GET /api/Products` (paged: `{ items, total, page, pageSize }`, includes `price`, `originalPrice`, `discountPercent`), `GET /api/Products/{id}`, `POST /api/Products`, `PUT /api/Products/{id}` (accepts optional `discountPrice`), `DELETE /api/Products/{id}` (writes Admin only)
- **Categories:** `GET /api/Categories`, `GET /api/Categories/{id}`, `POST`, `PUT /{id}`, `DELETE /{id}` (writes Admin only)
- **Cart:** `GET /api/Cart` (`{ items, totalAmount, totalSavings, itemCount, canCheckout }`; each line has `unitPrice`, `originalUnitPrice`, `discountPercent`, `imageUrl`, `stock`, `isAvailable`), `POST /api/Cart`, `PUT /api/Cart/{id}`, `DELETE /api/Cart/{id}`, `DELETE /api/Cart`
- **Orders:** `POST /api/Orders` (`shippingAddress?`, `saveAddress`, `contactPhone?`, `paymentMethod`), `POST /api/Orders/{id}/pay` (`cardHolderName`, `cardNumber`, `expiry`, `cvv`), `GET /api/Orders`, `GET /api/Orders/{id}`, `POST /api/Orders/{id}/cancel`
- **Banners:** `GET /api/Banners` (public active banners ordered by `sortOrder`)
- **Admin:** `GET /api/admin/summary`, `GET /api/admin/orders`, `GET /api/admin/orders/{id}`, `PUT /api/admin/orders/{id}/status`, `POST /api/admin/orders/{id}/cancel`, `GET /api/admin/products`, `GET /api/admin/products/low-stock`, `PUT /api/admin/products/{id}/stock`, `PUT /api/admin/products/{id}/visibility`, `GET/POST/PUT/DELETE /api/admin/banners`, `PUT /api/admin/banners/{id}/visibility`, `POST /api/admin/uploads` (multipart `file` + `folder=products|banners`)
- **Users (Admin only):** `GET /api/Users`, `PUT /api/Users/{id}/role`

Error shapes the app must handle: `{ "message": "..." }` for 400 (`ArgumentException`) and 409 (`InvalidOperationException`), ASP.NET validation errors (`errors` dictionary), 401, 403, 404, 500, plus no network and timeouts.

### Batch 1: complete
- [x] **Products:** `ImageUrl` (NVARCHAR(500), nullable) added to SQL, entity, and DTOs.
- [x] **Image files:** `wwwroot/images/products/` created, `app.UseStaticFiles()` enabled, `UseHttpsRedirection()` skipped in Development.
- [x] **Pagination:** `GET /api/Products?page=1&pageSize=20` returns `{ items, total, page, pageSize }` (default 20, max 50).
- [x] **Stock status:** `stockStatus` (`InStock`, `Low`, `OutOfStock`) with `Inventory:LowStockThreshold = 20`.
- [x] **UTC dates:** all dates serialized as UTC with trailing `Z`.
- [x] **Users:** `Phone`, `Address`, `PUT /api/Auth/me`, and centralized `ValidationService` (password complexity, phone normalization, image URL validation).
- [x] **Code review fixes:** concurrency handling (409), SQL CHECK constraints (`Stock >= 0`, `Quantity > 0`), `PUT /api/Products/{id}` no longer overwrites stock, short standard JWT claims + Swagger auto-auth.
- [x] **Postman:** 36-request collection green; Local HTTPS, Local HTTP (LAN), and Production environments configured.
- [ ] **Load demo data:** run `IbnSinaDemoData.sql` (script ready, postponed by learner).

### Batch 2: complete (verified in Swagger)
- [x] **Statuses:** `OrderStatus` is `Pending`, `Shipped`, `Delivered`, `Cancelled` (`Paid` removed).
- [x] **Cancel:** `POST /api/Orders/{id}/cancel` (owner only, while `Pending`, restores stock in one transaction, 409 on repeat).
- [x] **Orders table (`IbnSinaBatch2.sql`):** added `PaymentMethod` (`CashOnDelivery`, `Card`), `PaymentStatus` (`Unpaid`, `Paid`, `Refunded`), `ContactPhone`, `PaymentReference` (future-proofed for real gateway IDs), and `RowVersion`.
- [x] **Product discounts (`IbnSinaBatch2.sql` + `ProductPricing`):** added `Products.DiscountPrice` with SQL CHECK constraint, `originalPrice`/`discountPercent` on Product DTOs, `originalUnitPrice`/`discountPercent`/`totalSavings` on Cart DTOs, and discounted price snapshotting at checkout.
- [x] **Checkout:** extended `POST /api/Orders` to accept `contactPhone` and `paymentMethod` (`CashOnDelivery` / `Card`).
- [x] **Fake payment:** `IPaymentService` + `FakePaymentService` (`POST /api/Orders/{id}/pay`). Approves valid cards with `FAKE-...` reference, declines cards ending in `0000`. Card data is never stored or logged.
- [x] **Cancel refund, unpaid card guard & COD auto-paid:** cancel refunds paid orders (`PaymentStatus = Refunded`), admin cannot ship unpaid Card orders (`409`), marking a `CashOnDelivery` order `Delivered` sets `PaymentStatus = Paid`, and `OrderRepository.SaveChangesAsync` catches `DbUpdateConcurrencyException` (`409`).
- [ ] **Update Postman:** add tests for new checkout body, pay, cancel refund, discounts, and admin 403 checks.

### Batch 3: complete (verified in Swagger)
- [x] `GET /api/admin/orders?status=&page=`, `GET /api/admin/orders/{id}` (includes buyer name, email, phone, contact phone, payment fields).
- [x] `PUT /api/admin/orders/{id}/status` (forward only: `Pending -> Shipped -> Delivered`, COD auto-paid on Delivered, unpaid Card blocked from Shipped).
- [x] `PUT /api/admin/products/{id}/stock` for stock adjustments.
- [x] **Admin cancel:** `POST /api/admin/orders/{id}/cancel` (while `Pending`, restores stock in one transaction, sets `Refunded` if paid card order).
- [x] `GET /api/admin/products` (includes hidden, search, paged) and `PUT /api/admin/products/{id}/visibility` show/hide toggle.
- [x] `GET /api/admin/products/low-stock` (stock <= 20, including 0).
- [x] `GET /api/admin/summary`: pending orders, low-stock count, out-of-stock count, **total sales (`Delivered` orders only)**, customers, last 5 orders, counts by status.
- [x] Everything under `/api/admin` has `[Authorize(Roles = Roles.Admin)]`.

---

## 4. Flutter app specification

### Setup
- Project created: `ibnsina_app` (`com.ibnsina.ibnsina_app`), separate Git repo from the backend. One commit per finished step.
- Test device: Samsung Galaxy S24 Ultra over USB.
- **Local dev connection:** use USB port forwarding:
  ```bash
  adb reverse tcp:5055 tcp:5055
  ```
  `api_config.dart` defaults to `http://localhost:5055`. (`UseHttpsRedirection()` is already disabled in Development, and Android cleartext traffic is enabled for debug builds.)
- **Optional unplugged fallback:** bind API to `0.0.0.0`, allow Windows Firewall port, and swap `api_config.dart` to `http://<PC-IP>:5055`.
- Hosting is decided at the end. A hosted API uses HTTPS and removes local setup.

### Packages (nothing else without asking)
`dio`, `flutter_secure_storage`, `shared_preferences`, `provider`, `google_fonts`, `intl`, `image_picker`.

### Folder structure
```
lib/
  main.dart
  core/
    config/api_config.dart
    theme/   app_colors.dart, app_text.dart, app_gradients.dart,
             app_radius.dart, app_shadows.dart, app_space.dart, app_theme.dart
    network/ api_client.dart, api_exception.dart, token_storage.dart
    utils/   formatters.dart, validators.dart, category_icons.dart
  models/      hand-written classes with fromJson
  services/    auth, product, cart, order, admin
  providers/   auth, cart, orders
  screens/     onboarding, auth, home, product, cart, checkout, orders, profile, admin
  widgets/     app_background, app_button, app_bottom_nav, app_empty_state,
               admin_image_picker, glass_surface, press_bounce, soft_surface,
               stock_badge, status_chip, product_card, quantity_selector,
               app_skeleton, ...
assets/images/ logo.png, slider/, onboarding/
```

### Networking and auth
- Tokens live in `flutter_secure_storage`. A `dio` interceptor adds `Authorization: Bearer <token>`.
- On a 401 the app refreshes once and retries. Refresh tokens **rotate**, so only **one refresh runs at a time** and other requests wait for it. If refresh fails, clear the session and return to guest Home.
- On app start, restore the session. The role from the login or refresh response decides the route: Admin goes to the admin home, everyone else to Home.
- Logout calls the API and clears storage.
- A single `ApiException` turns every failure into a readable message.
- Known limits: access tokens last 30 minutes and carry the role (a role change needs a new login or refresh). One refresh token per user, so keep a dedicated phone account separate from Swagger.

### Other rules
- Models are hand-written, no code generation.
- Dates: convert UTC (`Z`) to local time, format with `intl`.
- Prices: `EGP 38.00`, two decimals, currency first.
- Portrait only.
- One global scroll behavior gives the bounce effect and always-scrollable lists so pull to refresh works.
- Search is debounced (~450 ms). Lists paginate with infinite scroll.
- Every network screen has loading, empty and error states.
- **Offline font option (F5):** bundle static Nunito `.ttf` files in assets and set `GoogleFonts.config.allowRuntimeFetching = false` so the demo never depends on internet access.

---

## 5. Design tokens (Flutter names)

Full visual reference: `docs/design_system.html`. Values must match it.

### AppColors
| Token | Value | Use |
|---|---|---|
| primary | `#00518a` | actions, titles, selected |
| primaryEnd | `#006aa8` | gradient end |
| accent | `#0083bf` | icons, links (not behind white text) |
| sky | `#57c1e9` | light highlights |
| indigo | `#4d5fab` | secondary accent |
| background | `#f3f3f3` | all screens |
| surface | `#ffffff` | cards, fields |
| text | `#1b2733` | main text |
| textSecondary | `#5f6b7a` | secondary text |
| border | `#e3e6ea` | fields, dividers |
| badge | `#ad3190` | cart count |
| danger | `#b3261e` | errors, destructive, discount badge & sale price |

Semantic pairs (background / text): success `#e3f3ea` / `#1d5c3a`, low `#fde6e1` / `#8a3a2c`, muted `#e9ebee` / `#5f6b7a`, pending `#e1f3fb` / `#0b5d86`, info (Shipped) `#e6e9f6` / `#3a4a8f`, warn (Unpaid) `#fdf1d8` / `#7a5a0b`, accent (Refunded) `#f1e4f0` / `#7b3a76`.

Logo spectrum (onboarding, login, splash only): `#4d5fab`, `#9b97ca`, `#9f58a3`, `#c18dbf`, `#ad3190`, `#ca5ba2`, `#f48474`, `#57c1e9`, `#0083bf`.

### AppGradients
- `primary`: linear, 135 degrees, `#00518a` to `#006aa8`.
- `ambientStrong`: three radial washes on `#f3f3f3`: sky 40% at top left, `#ca5ba2` 24% at top right, indigo 28% at bottom right.
- `ambientSoft`: the same positions at lower strength and blues only: sky 22%, indigo 14%, `#0083bf` 14%.

### AppRadius, AppSpace
- `large` 28, `medium` 20, `full` 999.
- Space: 4, 8, 12, 16, 24, 32 (`xs`, `s`, `m`, `l`, `xl`, `xxl`). Screen edges 16, between cards 12, sections 24.

### AppShadows
- `card`: offset `(0, 8)`, blur 24, color `Color(0x14001E3C)`.
- `soft`: two shadows. Dark offset `(6, 6)`, blur 14, `Color(0x1A001E3C)`. Light offset `(-6, -6)`, blur 14, white.

### AppText (Nunito via google_fonts)
display 28/800, title 22/800, heading 18/700, body 15/400, label 13/700, caption 12/600, bodyStrong 15/700, price 15/800, button 16/700, badge 12/700. Line height 1.25 for names and headings, 1.5 for body. Product names wrap to 2 lines then ellipsis. Prices, chips, badges and buttons stay on one line.

### Contrast & touch-target rules
- White text is safe on `#00518a` (8.3:1) and `#006aa8` (5.8:1). Not on `#0083bf` (4.2:1) or any pastel. Status colors are always a soft background with dark text.
- Out-of-stock / unavailable cards: fade only the image tile and `+` button; keep text, price, and badges at full opacity.
- Every interactive control (including 40px add buttons, 34-44px steppers, and 36px chips) must have at least a **48x48** tap target.

---

## 6. Roadmap

Order: **B1 (Done)** -> **F1 (Done)** -> **F2 (Done)** -> **F3a + Part A (Done)** -> **B2 (Done)** -> **F3b (Done)** -> **B3 (Done)** -> **F4 (Done)** -> F5. Each step ends with something the learner can run.

| Step | What | Done when |
|---|---|---|
| **B1** | **Done.** Backend batch 1 (+ early B2/B3 endpoints) | Swagger shows image URL, paged products, stock status, phone/address, `PUT /me`. 36-request Postman suite passes. |
| **F1** | **Done.** Foundation: folders, theme files, API client, token storage, ambient background widget, bounce behavior | The S24 Ultra shows real categories from the API over `adb reverse`. |
| **F2** | **Done.** Onboarding (placeholders), login, register, session restore, refresh, logout | First launch shows onboarding once. Login, restart and refresh all work. Guest skip works. |
| **F3a** | **Done.** Home (logo row, pinned frosted search, placeholder slider, category buttons, grid, skeleton), product page, cart with badge, Frosted Liquid Glass chrome, plus Part A (adaptive icon, Android 12+ splash, `PopScope`, `AppEmptyState`) | Browse, search, filter, open a product, add to cart as guest and logged in. |
| **B2** | **Done.** Payment fields (`PaymentMethod`, `PaymentStatus`, `ContactPhone`, `PaymentReference`, `Orders.RowVersion`), `IPaymentService`/`FakePaymentService`, `POST /api/Orders/{id}/pay`, refund on cancel, COD auto-paid, unpaid card guard, and `Product.DiscountPrice` + `Cart.totalSavings` | Verified in Swagger and pushed to GitHub. |
| **F3b** | **Done.** Checkout (address, phone, Cash/Card), fake card screen, orders, order details, cancel, order again, profile with edit, plus red discount badges/strikethrough prices on Product Cards, Product Details & Cart (`You save EGP XX.XX`) | Place cash and card orders, cancel one, order again, edit phone and address, see discounts live. |
| **B3** | **Done.** Remaining backend batch 3 (admin cancel, admin products/low-stock/visibility/summary) | Verified in Swagger and pushed to GitHub. |
| **F4** | **Done.** Admin: dashboard, orders, products (with optional discount price), low stock, users, switch buttons | An admin manages the whole catalog and orders from the phone. |
| **F5** | Polish: real slider/onboarding images, offline fonts, README, screenshots, hosting decision, demo script | Clean install on a phone runs the full demo. |

### Test checklist for the demo
1. Guest browses, searches, filters by category, opens a product, sees discounted items with red badge and crossed-out price.
2. Guest taps `+` and is sent to login, then the item is in the cart.
3. Register with and without a phone (validating password rules). Login. Restart the app and stay logged in.
4. Add, change quantity, remove, clear. Badge matches; discounted cart shows `"You save EGP XX.XX"`.
5. A product hidden by the admin shows as unavailable in the cart and blocks checkout.
6. Cash order and card order (approved `4242 4242 4242 4242` and declined `...0000` test cards).
7. Cancel a Pending order: stock comes back (and paid card order becomes `Refunded`). Cancel again: fails cleanly (409).
8. Click Checkout twice quickly: one order only.
9. Admin: change status `Pending -> Shipped -> Delivered` (cash order becomes `Paid`, unpaid card blocked from `Shipped`), and cancel a `Pending` order.
10. Non-admin cannot reach admin screens or admin endpoints (403).

---

## 7. Rules for the Antigravity agent

1. Follow this plan. Do not redesign or add features. If something is missing or unclear, ask.
2. Use the token names exactly: `AppColors`, `AppText`, `AppGradients`, `AppRadius`, `AppShadows`, `AppSpace`. **No hard-coded colors, radii, shadows or font sizes inside widgets.**
3. Only the packages in section 4. Ask before adding anything else.
4. **No emojis** in the UI or code. Material icons only. No stock illustrations.
5. Gradients only where section 2 allows them. Product cards stay plain `#FFFFFF`.
6. Keep the code simple and readable for a beginner: small widgets, hand-written models, no code generation, no clever abstractions. Add short comments that explain why, not what.
7. Work in small steps. After each step, stop, tell the user what to run, and wait for confirmation.
8. Never store, log or print card data.
9. Do not change backend contracts silently. If the app needs a backend change, write it down for the backend list.
10. Every network screen has loading, empty and error states. Touch targets are at least 48x48.
11. All text is English. Money is shown as `EGP 38.00`.
12. Guests can browse. Anything that needs an account goes through login and then returns.
13. Admin screens are hidden for non-admins in the app, and the server enforces it too.

---

## 8. Later list

Sorting, multiple saved addresses, change password and forgot password, Arabic and right-to-left, push notifications, delivery fee or VAT, prescription handling (a flag or upload, and a prescription-only category), order status timeline, swipe to remove cart items, dark mode, automated tests, login rate limiting, a global exception handler with custom exception classes, hosting.

---

## 9. Open items

- Final onboarding illustrations—currently using clean placeholders until F5 (Home slider banners are now live and Admin-managed).
- Confirm "refund pending" wording when cancelling a paid card order.
- Hosting decision for the final demo (currently running locally via USB `adb reverse`).