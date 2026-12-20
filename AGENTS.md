# IbnSina Pharma — Flutter App Instructions

## Workspace Map
- **Flutter repo (this folder):** Active code goes here (`lib/`, `assets/`).
- **Backend repo (second folder in this Project):** **READ-ONLY reference** unless I explicitly ask for a backend change. Always inspect the live C# Controllers and DTOs there to verify exact routes, JSON field names, and status codes.
- **App plan & roadmap:** Read `docs/PLAN.md` before starting any new milestone (`F1` through `F5`).
- **Design system:** Read `docs/design_system.html` before creating or editing theme files, screens, or UI widgets.
- **Project history & status:** See `docs/PROJECT_CONTEXT.md` if you need background context.

## How to Work With Me
- Work in **small steps** following the roadmap (`F1 -> F2 -> F3a -> B2 -> F3b -> B3 -> F4 -> F5`).
- After each step, **stop**, tell me what to run on my Android phone, and wait for my confirmation.
- Keep Flutter code beginner-friendly: small readable widgets, hand-written `fromJson` models, no code generation, no unnecessary abstractions. Add brief comments explaining *why*, not *what*.

## Hard Rules (from PLAN.md)
1. **Only use these packages** (ask before adding anything else): `dio`, `flutter_secure_storage`, `shared_preferences`, `provider`, `google_fonts`, `intl`.
2. **Exact design tokens only:** `AppColors`, `AppText`, `AppGradients`, `AppRadius`, `AppShadows`, `AppSpace`. Never hard-code colors, radii, shadows, or font sizes inside widgets.
3. **No emojis** in UI or code. Material icons only.
4. **Gradients only where allowed** in `docs/PLAN.md` (main buttons, round add buttons, admin header, ambient backgrounds). Product cards stay solid white `#FFFFFF`.
5. **Contrast fix for unavailable/out-of-stock cards:** Fade only the image tile and `+` button—keep text, price, and badges fully opaque.
6. **Touch targets:** Minimum 48x48 tap area on all interactive controls.
7. **Locale & formatting:** English UI, portrait only, currency as `EGP 38.00`, parse UTC dates (`Z`) to local time with `intl`.
8. **Never store, log, or print card data.**
9. **Every network screen** must handle loading, empty, and error states.

## Updated Decisions (Supersede Older Notes in PLAN.md)
- **Local dev connection:** Using USB `adb reverse tcp:<YOUR_HTTP_PORT> tcp:<YOUR_HTTP_PORT>`, so `api_config.dart` defaults to `http://localhost:<YOUR_HTTP_PORT>`.
- **Logo:** Refreshed gradient logo on white background lives at `assets/images/logo.png` (frame cleanly on gradient headers).
- **Onboarding & slider images:** Use clean placeholder widgets for now until real images are added.
- **Catalog:** Public browsing for guests; tapping `+` / Add to cart routes to Login and completes the add after returning.
- **Orders & Admin (for later batches):** `Paid` was removed from `OrderStatus` (`Pending`, `Shipped`, `Delivered`, `Cancelled`). Admin can cancel `Pending` orders (restoring stock), and Admin dashboard Total Sales counts `Delivered` orders only.
- **Backend endpoints already built ahead of schedule:** `PUT /api/admin/products/{id}/stock`, `POST /api/Orders/{id}/cancel`, `GET/PUT /api/admin/orders`, and optional `shippingAddress` + `saveAddress` on `POST /api/Orders`. Always check the live backend folder before assuming something is missing.