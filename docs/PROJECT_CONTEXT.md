# PROJECT_CONTEXT.md

**Purpose of this file:** a complete record of everything built, decided and explained so far in a long tutoring conversation, written so that **any AI agent (or human) can read it and continue helping this learner correctly**, without having seen the original chat.

**Last updated:** 27 December 2026 (new: Section 21 — Flutter Milestone F4 complete [Admin Dashboard, Orders, Products, Low Stock, Users, Categories], Unified Keyboard-Aware Collapsible Auth Header + Pinned CTA Bar, Step 1A/1B Shared Admin Image Upload [`POST /api/admin/uploads`, `IFileStorageService`, `LocalFileStorageService`, `image_picker`, `AdminImagePicker`, safe Dio `FormData` 401 retry], and Step 2A/2B Admin-Managed Home Banners [`IbnSinaBanners.sql`, `Banners` table, `GET /api/Banners`, `/api/admin/banners` CRUD + visibility, live tappable `HomeTab` carousel, `AdminBannersScreen` + `AdminBannerFormScreen`]. All in-place code blocks in Sections 7.2, 14.1, and 15.1 are synced to the latest code.)

**How to use it (for an AI agent):**
1. Read **Section 1** first. It describes the learner and *how* they must be taught. Ignoring it will frustrate them.
2. Read **Section 2** for the big picture and the current status.
3. The active work is the **Ibn Sina API (Sections 7, 14, 15, 17, 18, 19, 20, 21)** and the **Flutter Android app (Sections 16, 19.2, 20.2, 21.2)**. Section 16 also **corrects earlier assumptions** (customers are individuals, not pharmacies). **All code blocks in 7.2, 14.1, and 15.1 are kept current.** Section 21.4 tells you where the current code of every file in the solution lives.
4. **Section 8** is the roadmap. **Section 10** lists the do's and don'ts for future help.

---

## Table of contents

1. The learner and how to teach them
2. Big picture, timeline and current status
3. Technology and environment facts
4. Phase A: OOP School Management System (C#) — completed archive
5. Phase B: Data Structures session and the DataStructuresLab project — completed archive
6. Phase C: Backend Session 9 (slides) and the Products spec
7. Phase D: The Ibn Sina pharma API (ASP.NET Core, Clean Architecture) **(ACTIVE)**
8. Roadmap and suggested future additions
9. Troubleshooting: errors met or likely
10. Rules for any AI continuing this work
11. Glossary
12. Reference material created during the chat
13. Session 2 PDF (course "Session 10"): review, coverage check and the full database schema
14. Session 3 PDF (course "Session 11"): authentication, roles, refresh tokens, Cart, .NET version decision
15. Session 4 PDF (course "Session 12"): Orders, transactions, stock safety, shared Postman collection
16. Phase 2: the IbnSina Pharma Android app (Flutter plan), design system, plan review
17. Backend Batch 1 (images, stock status, pagination, profile, UTC dates, cart details, demo data, Postman) **(DONE)**
18. Supervisor Review Refinements (clean JWT claims, ValidationService, Swagger auto-auth, Stock cycle, Admin orders, Saved-address checkout) **(DONE)**
19. Backend Batch 2 (Payments, Discounts & Concurrency) + Flutter F1–F3a **(DONE)**
20. Backend Batch 3 (Admin Products, Admin Cancel & Dashboard Summary) + Flutter F3b **(DONE)**
21. Flutter F4, Keyboard-Aware Auth, Step 1 (Admin Image Uploads) & Step 2 (Admin-Managed Home Banners) **(DONE — LATEST)**

---

## 1. The learner and how to teach them

**Who:** a recent graduate doing an internship, new to backend development. They studied mostly **C++** at university (and some Java), but have forgotten much of it. They are **new to C#, .NET, ASP.NET Core, REST, SQL Server and Entity Framework**. They use mobile apps at times, so long walls of text are hard to read, and they copy and type code by hand into **Visual Studio 2022**.

**What they asked for, repeatedly:**
- **Simple and straight.** "No unnecessary complex stuff, no weird stuff." They do **not** want the perfect, most advanced solution. They want an easy-to-understand one.
- **Line-by-line explanations** of every piece of code, including what keywords such as `public`, `?`, `=>`, `async`, `record` and `_age` mean, and **why** each design choice was made, plus **easier alternatives**.
- **Step by step.** Give one small step, let them build and confirm "0 errors", then continue. They report results ("Build succeeded", "4 succeeded, 0 failed") and say "next" or "continue".
- To **type the code themselves** to learn, rather than receiving a zip. They prefer file-by-file instructions with the full file contents.
- **Clean code and SOLID**, but kept light. Only apply what fits. Dependency inversion is used only where Clean Architecture needs it.
- They get overwhelmed easily ("I am kinda lost bro"). Reassure them briefly, then give the next concrete action.
- They sometimes swear when frustrated. Do not mirror it. Stay calm, warm and concrete.

**Teaching style that worked:**
1. Answer the direct question first.
2. Give a **real-life analogy** (restaurant or pharmacy: frontend is the front counter, backend is the pharmacist/brain, repository is the storage room).
3. Show **complete file contents** (not fragments) unless the change is tiny, and say exactly *where* to put snippets.
4. After the code, explain each non-obvious line in bullets.
5. End with a **verification step** ("Press Ctrl+Shift+B, you should see 0 errors") and a clear next step.
6. When they paste an error, ask for the **exact message** and fix only that.
7. Say what is **unverified**. Assistants have **no .NET SDK** available, so none of the code was compiled by the assistant. The learner's own builds are the verification.

**Working with several assistants:** the learner alternates between assistants (usage limits) and uses the **Antigravity agent** to write the Flutter code from `docs/PLAN.md`. Verify pasted replies against this file and the real code, keep step numbering consistent, and never redo a step that is recorded as done.

**Things to avoid:** big-bang answers with many unrelated steps, unexplained jargon, premature advanced patterns (MediatR, CQRS, AutoMapper, generic repositories, unit of work), and assuming knowledge of C# syntax.

---

## 2. Big picture, timeline and current status

### Timeline (in order)

1. **OOP exercise** (C#/.NET School Management System). Built file by file, confirmed working.
2. **Data Structures PDF** (Session 3) and `DataStructuresLab` console project.
3. **Backend Session 9–12** (ASP.NET Core Web API, Clean Architecture): Products, Categories, SQL Server LocalDB (`IbnSinaPharma`), JWT Auth with SHA-256 rotating refresh tokens, Admin/User roles, Cart CRUD, Orders with transactional checkout & `RowVersion` optimistic concurrency, and Postman E2E suite.
4. **Phase 2 Planning (8–10 Dec 2026):** `PLAN.md` (Flutter Android app) and `IbnSina Pharma design system(4).html` (v4 visual reference) created and reviewed.
5. **Backend Batch 1 (10–14 Dec 2026):** B1.1–B1.8 built and verified (`ImageUrl`, `wwwroot` static files, `StockStatus`, `ProductUpdateDto`, 409 concurrency, pagination, `Phone`/`Address` + `PUT /api/Auth/me`, UTC `Z` dates, Cart details `imageUrl`/`stock`/`isAvailable`/`itemCount`/`canCheckout`). B1.9 delivered 36-request Postman collection (run green by learner on 14 Dec) and `IbnSinaDemoData.sql` (deliberately not run yet).
6. **Supervisor Code Review & Refinements (20 Dec 2026 — Section 18):** Clean JWT claims, `ValidationService`, Swagger auto-auth, `PUT /api/admin/products/{id}/stock`, `POST /api/Orders/{id}/cancel`, `AdminOrdersController`, Checkout `SaveAddress` + profile-address fallback.
7. **Flutter F1, F2, F3a & Part A (20–21 Dec 2026):** Foundation, Onboarding/Auth/Session lifecycle, Home (pinned frosted search, banner, categories, 2-col grid, skeletons), Product Details (`Hero`, frosted chrome), Cart + `CartProvider`, floating Frosted Liquid Glass `AppBottomNav` with sliding pill & haptics, `PopScope` swipe-back to Home, redesigned `AppEmptyState` with quick-jump categories, custom adaptive app icon, and Android 12+ native splash (`#F3F3F3`). Verified on Samsung Galaxy S24 Ultra.
8. **Backend Batch 2 (21 Dec 2026 — Section 19):** `IbnSinaBatch2.sql`, `PaymentMethods`/`PaymentStatuses`, `Order` payment/phone/`PaymentReference`/`RowVersion`, `IPaymentService`/`FakePaymentService`, `POST /api/Orders/{id}/pay`, refund on cancel, unpaid card shipping guard, COD auto-paid on `Delivered`, `Product.DiscountPrice` + `ProductPricing` + `CartDto.TotalSavings`. Verified in Swagger and pushed to GitHub (`origin/master`).
9. **Flutter F3b + UX Polish (21–22 Dec 2026 — Section 20.2):** Discount UI (`-XX%` badge, stacked crossed-out price, Cart `"You save"` pill), Checkout (`CashOnDelivery`/`Card`, `saveAddress`, 11-digit phone cap, switch to Orders tab on order creation), `FakeCardScreen` (16-digit card cap, live Visa/Mastercard `CardBrandBadge`, keyboard-friendly top form + sticky frosted bottom CTA), Orders tab + `OrderDetailScreen` (Pay now, Cancel + Refund, per-item Order again), Profile tab + Edit Profile. Verified on S24 Ultra.
10. **Backend Batch 3 (22 Dec 2026 — Section 20.1):** `AdminProductDto`, `UpdateVisibilityDto`, `AdminSummaryDto` + `OrderStatusCountsDto`, `GET /api/admin/products`, `GET /api/admin/products/low-stock`, `PUT /api/admin/products/{id}/visibility`, `POST /api/admin/orders/{id}/cancel` (shared `CancelLoadedOrderAsync`), `GET /api/admin/summary`, and hidden-product edit fix in `ProductService.UpdateAsync`. Zero SQL changes needed. Verified in Swagger and pushed to GitHub.
11. **Flutter F4 + Admin Categories + Keyboard-Aware Auth (22–26 Dec 2026 — Section 21.1):** Completed full Admin suite (`AdminShell`, Dashboard, Orders, Products, Low Stock, Users, Categories management) plus pagination `_requestGen` guard. Upgraded unified 2-tab Auth screen (`login_screen.dart`) with a smooth keyboard-aware collapsible blue header (stacked logo/title morphing into a single centered horizontal row aligned with the back button) and a pinned bottom CTA bar (`_PinnedCtaBar`). Verified smooth 120Hz performance in `flutter run --profile` on S24 Ultra.
12. **Step 1A/1B — Shared Admin Image Upload (26–27 Dec 2026 — Section 21.2):** Added `POST /api/admin/uploads?folder=products|banners` (`UploadResponseDto`, `IFileStorageService`, `LocalFileStorageService` with 5 MB limit, allowlisted folders, extension + magic-byte signature validation, GUID filenames, `AdminUploadsController`). Added `image_picker` (`^1.2.4`) in Flutter, safe `FormData` 401 refresh-retry in `ApiClient`, `413` handling in `ApiException`, reusable `AdminImagePicker` widget (Gallery/Camera with `maxWidth: 1200, imageQuality: 85`, upload overlay, inline error preserving previous image, collapsible manual URL fallback), and integrated it into `AdminProductFormScreen`. Verified on S24 Ultra.
13. **Step 2A/2B — Admin-Managed Home Banners (27 Dec 2026 — Section 21.3):** Added `Banners` SQL table (`IbnSinaBanners.sql`), `BannerActionTypes`, `Banner`, `BannerDto`, `BannerInputDto`, `IBannerRepository`, `BannerRepository`, `BannerService`, `BannersController` (`GET /api/Banners`), and `AdminBannersController` (`/api/admin/banners` CRUD + visibility toggle). Built `PromoBanner` model, live tappable `HomeTab` carousel (auto-advance when 2+ banners, dark bottom scrim, `Category` filter jump, `Product` detail open with 404 guard, clean collapse when empty/error/searching), `AdminBannersScreen`, `AdminBannerFormScreen` (reusing `AdminImagePicker` with `folder: 'banners'` & `previewAspectRatio: 2.0`), and Dashboard **Home banners** quick action. Verified on S24 Ultra (`flutter analyze`: 0 issues; `flutter test`: 30/30 passed).

### Current status (important)

| Item | Status |
|---|---|
| Solution with 4 projects (`Domain`, `Application`, `Infrastructure`, `IbnSina` API) | **Backend Batches 1–3 + Step 1A (Uploads) + Step 2A (Banners) COMPLETE.** Built, 0 errors. Clean Architecture intact. |
| Database (`(localdb)\MSSQLLocalDB`, `IbnSinaPharma`) | Schema up to date through `IbnSinaBatch2.sql` + `IbnSinaBanners.sql` (7 tables: `Categories`, `Products`, `Users`, `CartItems`, `Orders`, `OrderItems`, `Banners`). Holds original seed data (`IbnSinaDemoData.sql` deliberately postponed until F5). |
| Auth & Users (JWT clean claims, rotating refresh tokens, `ValidationService`, profile `GET`/`PUT /api/Auth/me`, Admin role management) | **Done & verified.** |
| Products, Categories & Uploads (paged public `GET`, `ImageUrl`, `StockStatus`, `DiscountPrice` + `ProductPricing`, Admin-only writes incl. editing hidden products, `GET /api/admin/products`, `GET /api/admin/products/low-stock`, `PUT /api/admin/products/{id}/stock`, `PUT /api/admin/products/{id}/visibility`, `POST /api/admin/uploads`) | **Done & verified.** |
| Home Banners (`GET /api/Banners` public active sorted; `/api/admin/banners` full CRUD + visibility toggle, `None`/`Category`/`Product` action validation) | **Done & verified.** |
| Cart (scoped CRUD, discounted `unitPrice`/`originalUnitPrice`/`discountPercent`, `totalSavings`, `imageUrl`, `stock`, `isAvailable`, `itemCount`, `canCheckout`) | **Done & verified.** |
| Orders & Admin Summary (transactional checkout with `SaveAddress`, `ContactPhone`, `PaymentMethod`, discounted price snapshot, `POST /{id}/pay`, customer & admin `cancel` with stock restore & refund, `Orders.RowVersion` 409 safety, Admin list/detail & forward-only status with COD auto-paid & unpaid-card guard, `GET /api/admin/summary`) | **Done & verified.** |
| Swagger Auto-Authorize (`swagger-auto-auth.js` + `EnablePersistAuthorization`) | **Done & verified.** |
| Flutter Android App (`ibnsina_app`, separate Git repo) | **F1, F2, F3a, Part A, F3b, F4, Keyboard-Aware Auth, Step 1B (Product Photo Upload) & Step 2B (Live Home Banners + Admin Banners) DONE & verified on S24 Ultra.** (`flutter analyze`: 0 issues; `flutter test`: 30/30 passed; zero hardcoded `Colors.*`). Ready for **Milestone F5 (Final Polish)**. |

**Next immediate tasks:**
1. Execute **Milestone F5 (Final Polish)**:
   - Load clean demo catalog (`IbnSinaDemoData.sql` + master `IbnSinaFullSetup.sql`) and product photos.
   - Add real graphics for Onboarding screens and Home promo banners.
   - Bundle offline static Nunito `.ttf` fonts (`GoogleFonts.config.allowRuntimeFetching = false`).
   - Add `--dart-define=API_BASE_URL=...` support in `ApiConfig` for clean dev/release switching.
   - Optional free live hosting on **MonsterASP.NET** + standalone release APK (`flutter build apk --release`).
   - Final QA pass, `README.md` with S24 Ultra screenshots, and 3-minute demo script.
2. *(Long-term future work)* Production multi-branch pharmacy ERP-integrated version — full architecture, security hardening, ERP read-only sync, and accounting reconciliation plan saved separately in `pharmacy_production_blueprint.md`.

---

## 3. Technology and environment facts

- **IDE:** Visual Studio 2022 targeting **.NET 7**.
- **NuGet packages:**
  - `Infrastructure`: `Microsoft.EntityFrameworkCore.SqlServer` 7.x, `BCrypt.Net-Next` (latest stable), `System.IdentityModel.Tokens.Jwt` **6.35.0**.
  - `IbnSina` (API): `Microsoft.AspNetCore.Authentication.JwtBearer` 7.x, `Swashbuckle.AspNetCore` 6.x.
  - `Application` and `Domain`: zero NuGet packages.
- **Database:** SQL Server LocalDB `(localdb)\MSSQLLocalDB`, database `IbnSinaPharma`.
- **Static files (`wwwroot`):** `IbnSina/wwwroot/images/products/` (product photos), `IbnSina/wwwroot/images/banners/` (banner graphics), and `IbnSina/wwwroot/swagger-auto-auth.js` (Swagger dev auto-auth). Served via `app.UseStaticFiles()`.
- **Secrets:** `Jwt:Key` (32+ chars) stored in **.NET User Secrets** (`secrets.json`), never committed to GitHub. `appsettings.json` holds `"Key": "SET-THIS-IN-USER-SECRETS"`.
- **Phase 2 stack (active):** Flutter (Android, portrait, English UI), `dio`, `flutter_secure_storage`, `shared_preferences`, `provider`, `google_fonts`, `intl`, `image_picker` (`^1.2.4`). Pragmatic MVVM with `Provider`.
- **Exact solution namespaces:** `Domain.Entities`, `Domain.Constants`, `Application.DTOs`, `Application.Interfaces`, `Application.Services`, `Application.Settings`, `Infrastructure.Auth`, `Infrastructure.Data`, `Infrastructure.Payments`, `Infrastructure.Repositories`, `Infrastructure.Storage`, `IbnSina.Controllers`, `IbnSina.Extensions`.

---

## 4. Phase A: OOP School Management System (C#) — completed archive

Completed earlier in the internship and confirmed working by the learner. Demonstrated C# OOP: abstract `Person`, `Student` / `Teacher` inheritance, `ILoggable`, `IComparable<Student>`, `IEnumerable<Student>`, `Course` overloading with `HashSet<int>`, `DepartmentType` enum, `School` composition + LINQ, `JsonStorage` DTO serialization, and console menu with `TryParse` helpers. *(Archived — not part of the IbnSina solution.)*

---

## 5. Phase B: Data Structures session and the DataStructuresLab project — completed archive

Completed earlier in the internship (`DataStructuresLab` console project covering Array/List, LinkedList, Stack, Queue/PriorityQueue/BFS, BST/`SortedSet`, Dictionary, HashSet, and `Stopwatch` benchmarks for O(N) vs O(1) lookups and `List.RemoveAt(0)` vs `Queue.Dequeue()`). *(Archived — not part of the IbnSina solution.)*

---

## 6. Phase C: Backend Session 9 (slides) and the Products spec

"Intern Online Orders" 4-session mini-course mapped onto the **IbnSina Pharma** project:
- **S9:** HTTP, REST, client-server, Products spec.
- **S10:** SQL Server + EF Core connection, Products GET/search/filter, Categories.
- **S11:** JWT Auth (register, login, me, refresh, logout), Roles, Cart CRUD.
- **S12:** Orders checkout with transactions, `RowVersion` stock safety, Postman E2E.

---

## 7. Phase D: The Ibn Sina pharma API (ASP.NET Core, Clean Architecture) **(ACTIVE)**

### 7.1 Clean Architecture dependency rule

```text
IbnSina (API)  ------>  Application  ------>  Domain
      |                      ^
      +----> Infrastructure -+
```
*(API also references `Domain` for `Domain.Constants.Roles`.)*

### 7.2 Current full code — Domain, Products, Categories, Banners, Uploads & Admin Summary

*(All files below are synced to 27 December 2026 — Batch 3 + Step 1A + Step 2A.)*

#### `Domain/Entities/Category.cs`
```csharp
namespace Domain.Entities;

public class Category
{
    public int Id { get; set; }
    public string Name { get; set; } = "";
    public string? Description { get; set; }
    public List<Product> Products { get; set; } = new();
}
```

#### `Domain/Entities/Product.cs`
```csharp
namespace Domain.Entities;

public class Product
{
    public int Id { get; set; }
    public int CategoryId { get; set; }
    public Category? Category { get; set; }
    public string Name { get; set; } = "";
    public string? Description { get; set; }
    public decimal Price { get; set; }
    public decimal? DiscountPrice { get; set; }
    public int Stock { get; set; }
    public bool IsActive { get; set; }
    public string? ImageUrl { get; set; }
    public byte[] RowVersion { get; set; } = Array.Empty<byte>();
}
```

#### `Domain/Constants/BannerActionTypes.cs`
```csharp
namespace Domain.Constants;

public static class BannerActionTypes
{
    public const string None = "None";
    public const string Category = "Category";
    public const string Product = "Product";

    public static bool IsValid(string actionType)
    {
        return actionType == None
            || actionType == Category
            || actionType == Product;
    }
}
```

#### `Domain/Entities/Banner.cs`
```csharp
using Domain.Constants;

namespace Domain.Entities;

public class Banner
{
    public int Id { get; set; }
    public string Title { get; set; } = "";
    public string? Subtitle { get; set; }
    public string ImageUrl { get; set; } = "";
    public string ActionType { get; set; } = BannerActionTypes.None;
    public int? TargetId { get; set; }
    public int SortOrder { get; set; }
    public bool IsActive { get; set; } = true;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
```

#### `Domain/Constants/StockStatus.cs`
```csharp
namespace Domain.Constants;

public static class StockStatus
{
    public const string InStock = "InStock";
    public const string Low = "Low";
    public const string OutOfStock = "OutOfStock";

    public static string From(int stock, int lowThreshold)
    {
        if (stock <= 0)
            return OutOfStock;

        if (stock <= lowThreshold)
            return Low;

        return InStock;
    }
}
```

#### `Application/Settings/InventorySettings.cs`
```csharp
namespace Application.Settings;

public class InventorySettings
{
    public int LowStockThreshold { get; set; } = 20;
}
```

#### `Application/DTOs/PagedResult.cs`
```csharp
namespace Application.DTOs;

public record PagedResult<T>(List<T> Items, int Total, int Page, int PageSize);
```

#### `Application/DTOs/UploadResponseDto.cs`
```csharp
namespace Application.DTOs;

public record UploadResponseDto(string Url);
```

#### `Application/DTOs/BannerDto.cs`
```csharp
using Domain.Entities;

namespace Application.DTOs;

public record BannerDto(
    int Id,
    string Title,
    string? Subtitle,
    string ImageUrl,
    string ActionType,
    int? TargetId,
    int SortOrder,
    bool IsActive)
{
    public static BannerDto From(Banner banner)
    {
        return new BannerDto(
            banner.Id,
            banner.Title,
            banner.Subtitle,
            banner.ImageUrl,
            banner.ActionType,
            banner.TargetId,
            banner.SortOrder,
            banner.IsActive);
    }
}
```

#### `Application/DTOs/BannerInputDto.cs`
```csharp
using System.ComponentModel.DataAnnotations;
using Domain.Constants;

namespace Application.DTOs;

public class BannerInputDto
{
    [Required]
    [StringLength(100)]
    public string Title { get; set; } = "";

    [StringLength(200)]
    public string? Subtitle { get; set; }

    [Required]
    [StringLength(500)]
    public string ImageUrl { get; set; } = "";

    [StringLength(20)]
    public string ActionType { get; set; } = BannerActionTypes.None;

    public int? TargetId { get; set; }

    [Range(0, 1000)]
    public int SortOrder { get; set; }

    public bool IsActive { get; set; } = true;
}
```

#### `Application/DTOs/ProductListItemDto.cs`
```csharp
namespace Application.DTOs;

public record ProductListItemDto(
    int Id,
    string Name,
    decimal Price,
    decimal? OriginalPrice,
    int? DiscountPercent,
    int Stock,
    string Category,
    int CategoryId,
    string? ImageUrl,
    string StockStatus);
```

#### `Application/DTOs/ProductDetailDto.cs`
```csharp
namespace Application.DTOs;

public record ProductDetailDto(
    int Id,
    string Name,
    string? Description,
    decimal Price,
    decimal? OriginalPrice,
    int? DiscountPercent,
    int Stock,
    string Category,
    int CategoryId,
    string? ImageUrl,
    string StockStatus);
```

#### `Application/DTOs/AdminProductDto.cs`
```csharp
namespace Application.DTOs;

public record AdminProductDto(
    int Id,
    string Name,
    string? Description,
    decimal Price,
    decimal? OriginalPrice,
    int? DiscountPercent,
    int Stock,
    string Category,
    int CategoryId,
    string? ImageUrl,
    string StockStatus,
    bool IsActive);
```

#### `Application/DTOs/ProductInputDto.cs`
```csharp
using System.ComponentModel.DataAnnotations;

namespace Application.DTOs;

public class ProductInputDto
{
    [Required]
    [StringLength(150)]
    public string Name { get; set; } = "";

    public string? Description { get; set; }

    [Range(0.01, 1000000)]
    public decimal Price { get; set; }

    [Range(0.01, 1000000)]
    public decimal? DiscountPrice { get; set; }

    [Range(0, int.MaxValue)]
    public int Stock { get; set; }

    [Range(1, int.MaxValue)]
    public int CategoryId { get; set; }

    [StringLength(500)]
    public string? ImageUrl { get; set; }
}
```

#### `Application/DTOs/ProductUpdateDto.cs`
```csharp
using System.ComponentModel.DataAnnotations;

namespace Application.DTOs;

public class ProductUpdateDto
{
    [Required]
    [StringLength(150)]
    public string Name { get; set; } = "";

    public string? Description { get; set; }

    [Range(0.01, 1000000)]
    public decimal Price { get; set; }

    [Range(0.01, 1000000)]
    public decimal? DiscountPrice { get; set; }

    [Range(1, int.MaxValue)]
    public int CategoryId { get; set; }

    [StringLength(500)]
    public string? ImageUrl { get; set; }
}
```

#### `Application/DTOs/UpdateStockDto.cs`
```csharp
using System.ComponentModel.DataAnnotations;

namespace Application.DTOs;

public class UpdateStockDto
{
    [Range(0, int.MaxValue)]
    public int Stock { get; set; }
}
```

#### `Application/DTOs/UpdateVisibilityDto.cs`
```csharp
namespace Application.DTOs;

public class UpdateVisibilityDto
{
    public bool IsActive { get; set; }
}
```

#### `Application/DTOs/AdminSummaryDto.cs`
```csharp
namespace Application.DTOs;

public record OrderStatusCountsDto(
    int Pending,
    int Shipped,
    int Delivered,
    int Cancelled);

public record AdminSummaryDto(
    int PendingOrders,
    int LowStockCount,
    int OutOfStockCount,
    decimal TotalSales,
    int CustomerCount,
    OrderStatusCountsDto OrdersByStatus,
    List<AdminOrderSummaryDto> RecentOrders);
```

#### `Application/DTOs/CategoryDto.cs`
```csharp
namespace Application.DTOs;

public record CategoryDto(int Id, string Name, string? Description);
```

#### `Application/DTOs/CategoryInputDto.cs`
```csharp
using System.ComponentModel.DataAnnotations;

namespace Application.DTOs;

public class CategoryInputDto
{
    [Required]
    [StringLength(100)]
    public string Name { get; set; } = "";

    [StringLength(255)]
    public string? Description { get; set; }
}
```

#### `Application/Interfaces/IFileStorageService.cs`
```csharp
namespace Application.Interfaces;

public interface IFileStorageService
{
    Task<string> SaveImageAsync(Stream fileStream, string fileName, long fileSize, string folder);
}
```

#### `Application/Interfaces/IBannerRepository.cs`
```csharp
using Domain.Entities;

namespace Application.Interfaces;

public interface IBannerRepository
{
    Task<List<Banner>> GetActiveAsync();
    Task<List<Banner>> GetAllAsync();
    Task<Banner?> GetByIdAsync(int id);
    Task AddAsync(Banner banner);
    Task DeleteAsync(Banner banner);
    Task SaveChangesAsync();
}
```

#### `Application/Interfaces/IProductRepository.cs`
```csharp
using Application.DTOs;
using Domain.Entities;

namespace Application.Interfaces;

public interface IProductRepository
{
    Task<PagedResult<Product>> GetActivePageAsync(string? search, int? categoryId, int page, int pageSize);
    Task<PagedResult<Product>> GetAdminPageAsync(string? search, int? categoryId, bool? isActive, int page, int pageSize);
    Task<List<Product>> GetLowStockAsync(int lowThreshold);
    Task<Product?> GetActiveByIdAsync(int id);
    Task<Product?> GetByIdAsync(int id);
    Task AddAsync(Product product);
    Task SaveChangesAsync();
}
```

#### `Application/Interfaces/ICategoryRepository.cs`
```csharp
using Domain.Entities;

namespace Application.Interfaces;

public interface ICategoryRepository
{
    Task<List<Category>> GetAllAsync();
    Task<Category?> GetByIdAsync(int id);
    Task<bool> NameExistsAsync(string name, int? excludeId);
    Task<bool> HasProductsAsync(int id);
    Task AddAsync(Category category);
    Task DeleteAsync(Category category);
    Task SaveChangesAsync();
}
```

#### `Application/Interfaces/IAdminSummaryRepository.cs`
```csharp
using Application.DTOs;

namespace Application.Interfaces;

public interface IAdminSummaryRepository
{
    Task<AdminSummaryDto> GetSummaryAsync(int lowStockThreshold);
}
```

#### `Application/Services/ValidationService.cs`
```csharp
using System.Text.RegularExpressions;

namespace Application.Services;

public class ValidationService
{
    private static readonly Regex PasswordRegex = new(
        @"^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^a-zA-Z0-9]).{8,100}$",
        RegexOptions.Compiled);

    private static readonly Regex PhoneRegex = new(
        @"^\+?[0-9]{8,15}$",
        RegexOptions.Compiled);

    public void ValidatePassword(string password)
    {
        if (string.IsNullOrWhiteSpace(password) || !PasswordRegex.IsMatch(password))
            throw new ArgumentException(
                "Password must be 8-100 characters and include an uppercase letter, a lowercase letter, a number, and a special character.");
    }

    public string? CleanPhone(string? phone)
    {
        if (string.IsNullOrWhiteSpace(phone))
            return null;

        string cleaned = new string(phone.Where(c => char.IsDigit(c) || c == '+').ToArray());

        if (!PhoneRegex.IsMatch(cleaned))
            throw new ArgumentException("Enter a valid phone number.");

        return cleaned;
    }

    public string? CleanImageUrl(string? url)
    {
        if (string.IsNullOrWhiteSpace(url))
            return null;

        string cleaned = url.Trim();

        bool valid = cleaned.StartsWith("/")
            || cleaned.StartsWith("http://")
            || cleaned.StartsWith("https://");

        if (!valid)
            throw new ArgumentException("Image URL must start with / or http.");

        return cleaned;
    }
}
```

#### `Application/Services/ProductPricing.cs`
```csharp
namespace Application.Services;

public static class ProductPricing
{
    public static decimal GetEffectivePrice(decimal price, decimal? discountPrice)
    {
        return discountPrice ?? price;
    }

    public static decimal? GetOriginalPrice(decimal price, decimal? discountPrice)
    {
        return discountPrice.HasValue ? price : null;
    }

    public static int? GetDiscountPercent(decimal price, decimal? discountPrice)
    {
        if (!discountPrice.HasValue || price <= 0)
            return null;

        int percent = (int)Math.Round(
            ((price - discountPrice.Value) / price) * 100m,
            MidpointRounding.AwayFromZero);

        return percent > 0 ? percent : null;
    }

    public static void ValidateDiscount(decimal price, decimal? discountPrice)
    {
        if (!discountPrice.HasValue)
            return;

        if (discountPrice.Value <= 0)
            throw new ArgumentException("Discount price must be greater than 0.");

        if (discountPrice.Value >= price)
            throw new ArgumentException("Discount price must be less than the regular price.");
    }
}
```

#### `Application/Services/BannerService.cs`
```csharp
using Application.DTOs;
using Application.Interfaces;
using Domain.Constants;
using Domain.Entities;

namespace Application.Services;

public class BannerService
{
    private readonly IBannerRepository _bannerRepository;
    private readonly ICategoryRepository _categoryRepository;
    private readonly IProductRepository _productRepository;
    private readonly ValidationService _validationService;

    public BannerService(
        IBannerRepository bannerRepository,
        ICategoryRepository categoryRepository,
        IProductRepository productRepository,
        ValidationService validationService)
    {
        _bannerRepository = bannerRepository;
        _categoryRepository = categoryRepository;
        _productRepository = productRepository;
        _validationService = validationService;
    }

    public async Task<List<BannerDto>> GetActiveAsync()
    {
        List<Banner> banners = await _bannerRepository.GetActiveAsync();
        return banners.Select(BannerDto.From).ToList();
    }

    public async Task<List<BannerDto>> GetAllForAdminAsync()
    {
        List<Banner> banners = await _bannerRepository.GetAllAsync();
        return banners.Select(BannerDto.From).ToList();
    }

    public async Task<BannerDto?> GetByIdAsync(int id)
    {
        Banner? banner = await _bannerRepository.GetByIdAsync(id);
        return banner == null ? null : BannerDto.From(banner);
    }

    public async Task<BannerDto> CreateAsync(BannerInputDto input)
    {
        (string cleanImageUrl, string actionType, int? targetId) = await ValidateInputAsync(input);

        Banner banner = new Banner
        {
            Title = input.Title.Trim(),
            Subtitle = string.IsNullOrWhiteSpace(input.Subtitle) ? null : input.Subtitle.Trim(),
            ImageUrl = cleanImageUrl,
            ActionType = actionType,
            TargetId = targetId,
            SortOrder = input.SortOrder,
            IsActive = input.IsActive
        };

        await _bannerRepository.AddAsync(banner);
        return BannerDto.From(banner);
    }

    public async Task<BannerDto?> UpdateAsync(int id, BannerInputDto input)
    {
        Banner? banner = await _bannerRepository.GetByIdAsync(id);
        if (banner == null)
            return null;

        (string cleanImageUrl, string actionType, int? targetId) = await ValidateInputAsync(input);

        banner.Title = input.Title.Trim();
        banner.Subtitle = string.IsNullOrWhiteSpace(input.Subtitle) ? null : input.Subtitle.Trim();
        banner.ImageUrl = cleanImageUrl;
        banner.ActionType = actionType;
        banner.TargetId = targetId;
        banner.SortOrder = input.SortOrder;
        banner.IsActive = input.IsActive;

        await _bannerRepository.SaveChangesAsync();
        return BannerDto.From(banner);
    }

    public async Task<BannerDto?> UpdateVisibilityAsync(int id, bool isActive)
    {
        Banner? banner = await _bannerRepository.GetByIdAsync(id);
        if (banner == null)
            return null;

        banner.IsActive = isActive;
        await _bannerRepository.SaveChangesAsync();
        return BannerDto.From(banner);
    }

    public async Task<bool> DeleteAsync(int id)
    {
        Banner? banner = await _bannerRepository.GetByIdAsync(id);
        if (banner == null)
            return false;

        await _bannerRepository.DeleteAsync(banner);
        return true;
    }

    private async Task<(string ImageUrl, string ActionType, int? TargetId)> ValidateInputAsync(BannerInputDto input)
    {
        string? imageUrl = _validationService.CleanImageUrl(input.ImageUrl);
        if (string.IsNullOrWhiteSpace(imageUrl))
            throw new ArgumentException("Please choose a banner image.");

        string actionType = string.IsNullOrWhiteSpace(input.ActionType)
            ? BannerActionTypes.None
            : input.ActionType.Trim();

        if (!BannerActionTypes.IsValid(actionType))
            throw new ArgumentException("ActionType must be None, Category, or Product.");

        if (actionType == BannerActionTypes.None)
            return (imageUrl, actionType, null);

        if (!input.TargetId.HasValue || input.TargetId.Value <= 0)
            throw new ArgumentException($"Please select a valid {actionType.ToLowerInvariant()} target.");

        if (actionType == BannerActionTypes.Category)
        {
            Category? category = await _categoryRepository.GetByIdAsync(input.TargetId.Value);
            if (category == null)
                throw new ArgumentException("The selected category does not exist.");
        }
        else if (actionType == BannerActionTypes.Product)
        {
            Product? product = await _productRepository.GetByIdAsync(input.TargetId.Value);
            if (product == null)
                throw new ArgumentException("The selected product does not exist.");
        }

        return (imageUrl, actionType, input.TargetId.Value);
    }
}
```

#### `Application/Services/ProductService.cs`
```csharp
using Application.DTOs;
using Application.Interfaces;
using Application.Settings;
using Domain.Constants;
using Domain.Entities;

namespace Application.Services;

public class ProductService
{
    private readonly IProductRepository _productRepository;
    private readonly ICategoryRepository _categoryRepository;
    private readonly InventorySettings _inventory;
    private readonly ValidationService _validationService;

    public ProductService(
        IProductRepository productRepository,
        ICategoryRepository categoryRepository,
        InventorySettings inventory,
        ValidationService validationService)
    {
        _productRepository = productRepository;
        _categoryRepository = categoryRepository;
        _inventory = inventory;
        _validationService = validationService;
    }

    public async Task<PagedResult<ProductListItemDto>> GetAllAsync(string? search, int? categoryId, int page, int pageSize)
    {
        page = Math.Max(page, 1);
        pageSize = Math.Clamp(pageSize, 1, 50);

        PagedResult<Product> result = await _productRepository.GetActivePageAsync(search, categoryId, page, pageSize);

        List<ProductListItemDto> items = result.Items.Select(ToListItem).ToList();
        return new PagedResult<ProductListItemDto>(items, result.Total, result.Page, result.PageSize);
    }

    public async Task<PagedResult<AdminProductDto>> GetAllForAdminAsync(
        string? search, int? categoryId, bool? isActive, int page, int pageSize)
    {
        page = Math.Max(page, 1);
        pageSize = Math.Clamp(pageSize, 1, 50);

        PagedResult<Product> result = await _productRepository.GetAdminPageAsync(search, categoryId, isActive, page, pageSize);

        List<AdminProductDto> items = result.Items.Select(ToAdminDto).ToList();
        return new PagedResult<AdminProductDto>(items, result.Total, result.Page, result.PageSize);
    }

    public async Task<List<AdminProductDto>> GetLowStockAsync()
    {
        List<Product> products = await _productRepository.GetLowStockAsync(_inventory.LowStockThreshold);
        return products.Select(ToAdminDto).ToList();
    }

    public async Task<ProductDetailDto?> GetByIdAsync(int id)
    {
        Product? product = await _productRepository.GetActiveByIdAsync(id);
        if (product == null)
            return null;

        return ToDetail(product);
    }

    public async Task<ProductDetailDto> CreateAsync(ProductInputDto input)
    {
        ProductPricing.ValidateDiscount(input.Price, input.DiscountPrice);
        Category category = await GetCategoryOrThrowAsync(input.CategoryId);

        Product product = new Product
        {
            Name = input.Name.Trim(),
            Description = string.IsNullOrWhiteSpace(input.Description) ? null : input.Description.Trim(),
            Price = input.Price,
            DiscountPrice = input.DiscountPrice,
            Stock = input.Stock,
            ImageUrl = _validationService.CleanImageUrl(input.ImageUrl),
            CategoryId = category.Id,
            Category = category,
            IsActive = true
        };

        await _productRepository.AddAsync(product);
        return ToDetail(product);
    }

    public async Task<ProductDetailDto?> UpdateAsync(int id, ProductUpdateDto input)
    {
        ProductPricing.ValidateDiscount(input.Price, input.DiscountPrice);

        // Uses GetByIdAsync so admins can edit hidden products too
        Product? product = await _productRepository.GetByIdAsync(id);
        if (product == null)
            return null;

        Category category = await GetCategoryOrThrowAsync(input.CategoryId);

        product.Name = input.Name.Trim();
        product.Description = string.IsNullOrWhiteSpace(input.Description) ? null : input.Description.Trim();
        product.Price = input.Price;
        product.DiscountPrice = input.DiscountPrice;
        product.ImageUrl = _validationService.CleanImageUrl(input.ImageUrl);
        product.CategoryId = category.Id;
        product.Category = category;
        // Stock is NOT changed here. It uses PUT /api/admin/products/{id}/stock.

        await _productRepository.SaveChangesAsync();
        return ToDetail(product);
    }

    public async Task<ProductDetailDto?> UpdateStockAsync(int id, int stock)
    {
        if (stock < 0)
            throw new ArgumentException("Stock cannot be negative.");

        Product? product = await _productRepository.GetByIdAsync(id);
        if (product == null)
            return null;

        product.Stock = stock;
        await _productRepository.SaveChangesAsync();
        return ToDetail(product);
    }

    public async Task<AdminProductDto?> UpdateVisibilityAsync(int id, bool isActive)
    {
        Product? product = await _productRepository.GetByIdAsync(id);
        if (product == null)
            return null;

        product.IsActive = isActive;
        await _productRepository.SaveChangesAsync();
        return ToAdminDto(product);
    }

    public async Task<bool> DeleteAsync(int id)
    {
        Product? product = await _productRepository.GetActiveByIdAsync(id);
        if (product == null)
            return false;

        product.IsActive = false;
        await _productRepository.SaveChangesAsync();
        return true;
    }

    private async Task<Category> GetCategoryOrThrowAsync(int categoryId)
    {
        Category? category = await _categoryRepository.GetByIdAsync(categoryId);
        if (category == null)
            throw new ArgumentException("This category does not exist.");

        return category;
    }

    private ProductListItemDto ToListItem(Product product)
    {
        return new ProductListItemDto(
            product.Id,
            product.Name,
            ProductPricing.GetEffectivePrice(product.Price, product.DiscountPrice),
            ProductPricing.GetOriginalPrice(product.Price, product.DiscountPrice),
            ProductPricing.GetDiscountPercent(product.Price, product.DiscountPrice),
            product.Stock,
            product.Category?.Name ?? "",
            product.CategoryId,
            product.ImageUrl,
            StockStatus.From(product.Stock, _inventory.LowStockThreshold));
    }

    private ProductDetailDto ToDetail(Product product)
    {
        return new ProductDetailDto(
            product.Id,
            product.Name,
            product.Description,
            ProductPricing.GetEffectivePrice(product.Price, product.DiscountPrice),
            ProductPricing.GetOriginalPrice(product.Price, product.DiscountPrice),
            ProductPricing.GetDiscountPercent(product.Price, product.DiscountPrice),
            product.Stock,
            product.Category?.Name ?? "",
            product.CategoryId,
            product.ImageUrl,
            StockStatus.From(product.Stock, _inventory.LowStockThreshold));
    }

    private AdminProductDto ToAdminDto(Product product)
    {
        return new AdminProductDto(
            product.Id,
            product.Name,
            product.Description,
            ProductPricing.GetEffectivePrice(product.Price, product.DiscountPrice),
            ProductPricing.GetOriginalPrice(product.Price, product.DiscountPrice),
            ProductPricing.GetDiscountPercent(product.Price, product.DiscountPrice),
            product.Stock,
            product.Category?.Name ?? "",
            product.CategoryId,
            product.ImageUrl,
            StockStatus.From(product.Stock, _inventory.LowStockThreshold),
            product.IsActive);
    }
}
```

#### `Application/Services/CategoryService.cs`
```csharp
using Application.DTOs;
using Application.Interfaces;
using Domain.Entities;

namespace Application.Services;

public class CategoryService
{
    private readonly ICategoryRepository _categoryRepository;

    public CategoryService(ICategoryRepository categoryRepository)
    {
        _categoryRepository = categoryRepository;
    }

    public async Task<List<CategoryDto>> GetAllAsync()
    {
        List<Category> categories = await _categoryRepository.GetAllAsync();
        return categories.Select(ToDto).ToList();
    }

    public async Task<CategoryDto?> GetByIdAsync(int id)
    {
        Category? category = await _categoryRepository.GetByIdAsync(id);
        if (category == null)
            return null;

        return ToDto(category);
    }

    public async Task<CategoryDto> CreateAsync(CategoryInputDto input)
    {
        if (await _categoryRepository.NameExistsAsync(input.Name, null))
            throw new InvalidOperationException("A category with this name already exists.");

        Category category = new Category
        {
            Name = input.Name,
            Description = input.Description
        };

        await _categoryRepository.AddAsync(category);
        return ToDto(category);
    }

    public async Task<CategoryDto?> UpdateAsync(int id, CategoryInputDto input)
    {
        Category? category = await _categoryRepository.GetByIdAsync(id);
        if (category == null)
            return null;

        if (await _categoryRepository.NameExistsAsync(input.Name, id))
            throw new InvalidOperationException("A category with this name already exists.");

        category.Name = input.Name;
        category.Description = input.Description;

        await _categoryRepository.SaveChangesAsync();
        return ToDto(category);
    }

    public async Task<bool> DeleteAsync(int id)
    {
        Category? category = await _categoryRepository.GetByIdAsync(id);
        if (category == null)
            return false;

        if (await _categoryRepository.HasProductsAsync(id))
            throw new InvalidOperationException("This category still has products. Move or remove them first.");

        await _categoryRepository.DeleteAsync(category);
        return true;
    }

    private static CategoryDto ToDto(Category category)
    {
        return new CategoryDto(category.Id, category.Name, category.Description);
    }
}
```

#### `Application/Services/AdminSummaryService.cs`
```csharp
using Application.DTOs;
using Application.Interfaces;
using Application.Settings;

namespace Application.Services;

public class AdminSummaryService
{
    private readonly IAdminSummaryRepository _adminSummaryRepository;
    private readonly InventorySettings _inventory;

    public AdminSummaryService(
        IAdminSummaryRepository adminSummaryRepository,
        InventorySettings inventory)
    {
        _adminSummaryRepository = adminSummaryRepository;
        _inventory = inventory;
    }

    public async Task<AdminSummaryDto> GetSummaryAsync()
    {
        return await _adminSummaryRepository.GetSummaryAsync(_inventory.LowStockThreshold);
    }
}
```

#### `Infrastructure/Storage/LocalFileStorageService.cs`
```csharp
using Application.Interfaces;

namespace Infrastructure.Storage;

public class LocalFileStorageService : IFileStorageService
{
    private const long MaxFileBytes = 5 * 1024 * 1024; // 5 MB

    private static readonly HashSet<string> AllowedFolders = new(StringComparer.OrdinalIgnoreCase)
    {
        "products",
        "banners"
    };

    private static readonly HashSet<string> AllowedExtensions = new(StringComparer.OrdinalIgnoreCase)
    {
        ".jpg",
        ".jpeg",
        ".png",
        ".webp"
    };

    private readonly string _webRootPath;

    public LocalFileStorageService(string webRootPath)
    {
        _webRootPath = webRootPath;
    }

    public async Task<string> SaveImageAsync(Stream fileStream, string fileName, long fileSize, string folder)
    {
        string cleanFolder = (folder ?? "").Trim().ToLowerInvariant();
        if (!AllowedFolders.Contains(cleanFolder))
            throw new ArgumentException("Folder must be products or banners.");

        if (fileSize <= 0)
            throw new ArgumentException("Please choose an image file.");

        if (fileSize > MaxFileBytes)
            throw new ArgumentException("Image must be 5 MB or smaller.");

        string extension = Path.GetExtension(fileName ?? "").ToLowerInvariant();
        if (!AllowedExtensions.Contains(extension))
            throw new ArgumentException("Only JPG, PNG, and WebP images are allowed.");

        byte[] header = new byte[12];
        int bytesRead = 0;

        while (bytesRead < header.Length)
        {
            int read = await fileStream.ReadAsync(header.AsMemory(bytesRead, header.Length - bytesRead));
            if (read == 0)
                break;

            bytesRead += read;
        }

        if (!HasValidImageSignature(extension, header, bytesRead))
            throw new ArgumentException("The uploaded file is not a valid JPG, PNG, or WebP image.");

        string targetFolder = Path.Combine(_webRootPath, "images", cleanFolder);
        Directory.CreateDirectory(targetFolder);

        string safeFileName = $"{Guid.NewGuid():N}{extension}";
        string fullPath = Path.Combine(targetFolder, safeFileName);

        await using FileStream output = File.Create(fullPath);
        await output.WriteAsync(header.AsMemory(0, bytesRead));
        await fileStream.CopyToAsync(output);

        return $"/images/{cleanFolder}/{safeFileName}";
    }

    private static bool HasValidImageSignature(string extension, byte[] header, int bytesRead)
    {
        if (extension is ".jpg" or ".jpeg")
        {
            return bytesRead >= 3
                && header[0] == 0xFF
                && header[1] == 0xD8
                && header[2] == 0xFF;
        }

        if (extension == ".png")
        {
            return bytesRead >= 8
                && header[0] == 0x89
                && header[1] == 0x50
                && header[2] == 0x4E
                && header[3] == 0x47
                && header[4] == 0x0D
                && header[5] == 0x0A
                && header[6] == 0x1A
                && header[7] == 0x0A;
        }

        if (extension == ".webp")
        {
            return bytesRead >= 12
                && header[0] == 0x52 && header[1] == 0x49 && header[2] == 0x46 && header[3] == 0x46
                && header[8] == 0x57 && header[9] == 0x45 && header[10] == 0x42 && header[11] == 0x50;
        }

        return false;
    }
}
```

#### `Infrastructure/Repositories/BannerRepository.cs`
```csharp
using Application.Interfaces;
using Domain.Entities;
using Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace Infrastructure.Repositories;

public class BannerRepository : IBannerRepository
{
    private readonly AppDbContext _context;

    public BannerRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<List<Banner>> GetActiveAsync()
    {
        return await _context.Banners
            .AsNoTracking()
            .Where(b => b.IsActive)
            .OrderBy(b => b.SortOrder)
            .ThenBy(b => b.Id)
            .ToListAsync();
    }

    public async Task<List<Banner>> GetAllAsync()
    {
        return await _context.Banners
            .AsNoTracking()
            .OrderBy(b => b.SortOrder)
            .ThenBy(b => b.Id)
            .ToListAsync();
    }

    public async Task<Banner?> GetByIdAsync(int id)
    {
        return await _context.Banners.FirstOrDefaultAsync(b => b.Id == id);
    }

    public async Task AddAsync(Banner banner)
    {
        _context.Banners.Add(banner);
        await _context.SaveChangesAsync();
    }

    public async Task DeleteAsync(Banner banner)
    {
        _context.Banners.Remove(banner);
        await _context.SaveChangesAsync();
    }

    public async Task SaveChangesAsync()
    {
        await _context.SaveChangesAsync();
    }
}
```

#### `Infrastructure/Repositories/ProductRepository.cs`
```csharp
using Application.DTOs;
using Application.Interfaces;
using Domain.Entities;
using Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace Infrastructure.Repositories;

public class ProductRepository : IProductRepository
{
    private readonly AppDbContext _context;

    public ProductRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<PagedResult<Product>> GetActivePageAsync(string? search, int? categoryId, int page, int pageSize)
    {
        IQueryable<Product> query = _context.Products
            .AsNoTracking()
            .Include(p => p.Category)
            .Where(p => p.IsActive);

        if (!string.IsNullOrWhiteSpace(search))
        {
            string term = search.Trim();
            query = query.Where(p => p.Name.Contains(term)
                || (p.Description != null && p.Description.Contains(term)));
        }

        if (categoryId.HasValue)
        {
            query = query.Where(p => p.CategoryId == categoryId.Value);
        }

        int total = await query.CountAsync();

        List<Product> items = await query
            .OrderBy(p => p.Name)
            .ThenBy(p => p.Id)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync();

        return new PagedResult<Product>(items, total, page, pageSize);
    }

    public async Task<PagedResult<Product>> GetAdminPageAsync(string? search, int? categoryId, bool? isActive, int page, int pageSize)
    {
        IQueryable<Product> query = _context.Products
            .AsNoTracking()
            .Include(p => p.Category);

        if (isActive.HasValue)
        {
            query = query.Where(p => p.IsActive == isActive.Value);
        }

        if (!string.IsNullOrWhiteSpace(search))
        {
            string term = search.Trim();
            query = query.Where(p => p.Name.Contains(term)
                || (p.Description != null && p.Description.Contains(term)));
        }

        if (categoryId.HasValue)
        {
            query = query.Where(p => p.CategoryId == categoryId.Value);
        }

        int total = await query.CountAsync();

        List<Product> items = await query
            .OrderBy(p => p.Name)
            .ThenBy(p => p.Id)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync();

        return new PagedResult<Product>(items, total, page, pageSize);
    }

    public async Task<List<Product>> GetLowStockAsync(int lowThreshold)
    {
        return await _context.Products
            .AsNoTracking()
            .Include(p => p.Category)
            .Where(p => p.IsActive && p.Stock <= lowThreshold)
            .OrderBy(p => p.Stock)
            .ThenBy(p => p.Name)
            .ToListAsync();
    }

    public async Task<Product?> GetActiveByIdAsync(int id)
    {
        return await _context.Products
            .Include(p => p.Category)
            .FirstOrDefaultAsync(p => p.Id == id && p.IsActive);
    }

    public async Task<Product?> GetByIdAsync(int id)
    {
        return await _context.Products
            .Include(p => p.Category)
            .FirstOrDefaultAsync(p => p.Id == id);
    }

    public async Task AddAsync(Product product)
    {
        _context.Products.Add(product);
        await _context.SaveChangesAsync();
    }

    public async Task SaveChangesAsync()
    {
        try
        {
            await _context.SaveChangesAsync();
        }
        catch (DbUpdateConcurrencyException)
        {
            throw new InvalidOperationException("This product was changed by someone else. Reload it and try again.");
        }
    }
}
```

#### `Infrastructure/Repositories/CategoryRepository.cs`
```csharp
using Application.Interfaces;
using Domain.Entities;
using Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace Infrastructure.Repositories;

public class CategoryRepository : ICategoryRepository
{
    private readonly AppDbContext _context;

    public CategoryRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<List<Category>> GetAllAsync()
    {
        return await _context.Categories.OrderBy(c => c.Name).ToListAsync();
    }

    public async Task<Category?> GetByIdAsync(int id)
    {
        return await _context.Categories.FirstOrDefaultAsync(c => c.Id == id);
    }

    public async Task<bool> NameExistsAsync(string name, int? excludeId)
    {
        IQueryable<Category> query = _context.Categories.Where(c => c.Name == name);

        if (excludeId.HasValue)
            query = query.Where(c => c.Id != excludeId.Value);

        return await query.AnyAsync();
    }

    public async Task<bool> HasProductsAsync(int id)
    {
        return await _context.Products.AnyAsync(p => p.CategoryId == id);
    }

    public async Task AddAsync(Category category)
    {
        _context.Categories.Add(category);
        await _context.SaveChangesAsync();
    }

    public async Task DeleteAsync(Category category)
    {
        _context.Categories.Remove(category);
        await _context.SaveChangesAsync();
    }

    public async Task SaveChangesAsync()
    {
        await _context.SaveChangesAsync();
    }
}
```

#### `Infrastructure/Repositories/AdminSummaryRepository.cs`
```csharp
using Application.DTOs;
using Application.Interfaces;
using Domain.Constants;
using Domain.Entities;
using Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace Infrastructure.Repositories;

public class AdminSummaryRepository : IAdminSummaryRepository
{
    private readonly AppDbContext _context;

    public AdminSummaryRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<AdminSummaryDto> GetSummaryAsync(int lowStockThreshold)
    {
        var statusCounts = await _context.Orders
            .AsNoTracking()
            .GroupBy(o => o.Status)
            .Select(g => new { Status = g.Key, Count = g.Count() })
            .ToListAsync();

        int pending = statusCounts.FirstOrDefault(x => x.Status == OrderStatus.Pending)?.Count ?? 0;
        int shipped = statusCounts.FirstOrDefault(x => x.Status == OrderStatus.Shipped)?.Count ?? 0;
        int delivered = statusCounts.FirstOrDefault(x => x.Status == OrderStatus.Delivered)?.Count ?? 0;
        int cancelled = statusCounts.FirstOrDefault(x => x.Status == OrderStatus.Cancelled)?.Count ?? 0;

        int lowStockCount = await _context.Products
            .AsNoTracking()
            .CountAsync(p => p.IsActive && p.Stock > 0 && p.Stock <= lowStockThreshold);

        int outOfStockCount = await _context.Products
            .AsNoTracking()
            .CountAsync(p => p.IsActive && p.Stock <= 0);

        decimal totalSales = await _context.Orders
            .AsNoTracking()
            .Where(o => o.Status == OrderStatus.Delivered)
            .SumAsync(o => (decimal?)o.TotalAmount) ?? 0m;

        int customerCount = await _context.Users
            .AsNoTracking()
            .CountAsync(u => u.Role == Roles.User);

        List<Order> recentEntities = await _context.Orders
            .AsNoTracking()
            .Include(o => o.User)
            .Include(o => o.Items)
            .OrderByDescending(o => o.OrderDate)
            .ThenByDescending(o => o.Id)
            .Take(5)
            .ToListAsync();

        List<AdminOrderSummaryDto> recentOrders = recentEntities
            .Select(AdminOrderSummaryDto.From)
            .ToList();

        return new AdminSummaryDto(
            pending,
            lowStockCount,
            outOfStockCount,
            totalSales,
            customerCount,
            new OrderStatusCountsDto(pending, shipped, delivered, cancelled),
            recentOrders);
    }
}
```

#### `IbnSina/Controllers/AdminUploadsController.cs`
```csharp
using Application.DTOs;
using Application.Interfaces;
using Domain.Constants;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace IbnSina.Controllers;

[ApiController]
[Route("api/admin/uploads")]
[Authorize(Roles = Roles.Admin)]
public class AdminUploadsController : ControllerBase
{
    private readonly IFileStorageService _fileStorageService;

    public AdminUploadsController(IFileStorageService fileStorageService)
    {
        _fileStorageService = fileStorageService;
    }

    [HttpPost]
    [Consumes("multipart/form-data")]
    [RequestSizeLimit(6 * 1024 * 1024)]
    [ProducesResponseType(typeof(UploadResponseDto), StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<UploadResponseDto>> Upload(
        IFormFile? file,
        [FromQuery] string folder = "products")
    {
        if (file == null || file.Length == 0)
            return BadRequest(new { message = "Please choose an image file." });

        try
        {
            await using Stream stream = file.OpenReadStream();
            string url = await _fileStorageService.SaveImageAsync(stream, file.FileName, file.Length, folder);
            return Created(url, new UploadResponseDto(url));
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }
}
```

#### `IbnSina/Controllers/BannersController.cs`
```csharp
using Application.DTOs;
using Application.Services;
using Microsoft.AspNetCore.Mvc;

namespace IbnSina.Controllers;

[ApiController]
[Route("api/[controller]")]
public class BannersController : ControllerBase
{
    private readonly BannerService _bannerService;

    public BannersController(BannerService bannerService)
    {
        _bannerService = bannerService;
    }

    [HttpGet]
    public async Task<ActionResult<List<BannerDto>>> GetActive()
    {
        var banners = await _bannerService.GetActiveAsync();
        return Ok(banners);
    }
}
```

#### `IbnSina/Controllers/AdminBannersController.cs`
```csharp
using Application.DTOs;
using Application.Services;
using Domain.Constants;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace IbnSina.Controllers;

[ApiController]
[Route("api/admin/banners")]
[Authorize(Roles = Roles.Admin)]
public class AdminBannersController : ControllerBase
{
    private readonly BannerService _bannerService;

    public AdminBannersController(BannerService bannerService)
    {
        _bannerService = bannerService;
    }

    [HttpGet]
    [ProducesResponseType(typeof(List<BannerDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<List<BannerDto>>> GetAll()
    {
        var banners = await _bannerService.GetAllForAdminAsync();
        return Ok(banners);
    }

    [HttpGet("{id}")]
    [ProducesResponseType(typeof(BannerDto), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<BannerDto>> GetById(int id)
    {
        var banner = await _bannerService.GetByIdAsync(id);
        if (banner == null)
            return NotFound(new { message = "Banner not found." });

        return Ok(banner);
    }

    [HttpPost]
    [ProducesResponseType(typeof(BannerDto), StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<BannerDto>> Create(BannerInputDto input)
    {
        try
        {
            var created = await _bannerService.CreateAsync(input);
            return CreatedAtAction(nameof(GetById), new { id = created.Id }, created);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpPut("{id}")]
    [ProducesResponseType(typeof(BannerDto), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<BannerDto>> Update(int id, BannerInputDto input)
    {
        try
        {
            var updated = await _bannerService.UpdateAsync(id, input);
            if (updated == null)
                return NotFound(new { message = "Banner not found." });

            return Ok(updated);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpPut("{id}/visibility")]
    [ProducesResponseType(typeof(BannerDto), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<BannerDto>> UpdateVisibility(int id, UpdateVisibilityDto input)
    {
        var updated = await _bannerService.UpdateVisibilityAsync(id, input.IsActive);
        if (updated == null)
            return NotFound(new { message = "Banner not found." });

        return Ok(updated);
    }

    [HttpDelete("{id}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Delete(int id)
    {
        bool deleted = await _bannerService.DeleteAsync(id);
        if (!deleted)
            return NotFound(new { message = "Banner not found." });

        return NoContent();
    }
}
```

#### `IbnSina/Controllers/ProductsController.cs`
```csharp
using Application.DTOs;
using Application.Services;
using Domain.Constants;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace IbnSina.Controllers;

[ApiController]
[Route("api/[controller]")]
public class ProductsController : ControllerBase
{
    private readonly ProductService _productService;

    public ProductsController(ProductService productService)
    {
        _productService = productService;
    }

    [HttpGet]
    public async Task<ActionResult<PagedResult<ProductListItemDto>>> GetAll(
        string? search, int? categoryId, int page = 1, int pageSize = 20)
    {
        var result = await _productService.GetAllAsync(search, categoryId, page, pageSize);
        return Ok(result);
    }

    [HttpGet("{id}")]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<ProductDetailDto>> GetById(int id)
    {
        var product = await _productService.GetByIdAsync(id);

        if (product == null)
            return NotFound();

        return Ok(product);
    }

    [HttpPost]
    [Authorize(Roles = Roles.Admin)]
    [ProducesResponseType(typeof(ProductDetailDto), StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<ProductDetailDto>> Create(ProductInputDto input)
    {
        try
        {
            var created = await _productService.CreateAsync(input);
            return CreatedAtAction(nameof(GetById), new { id = created.Id }, created);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpPut("{id}")]
    [Authorize(Roles = Roles.Admin)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<ProductDetailDto>> Update(int id, ProductUpdateDto input)
    {
        try
        {
            var updated = await _productService.UpdateAsync(id, input);

            if (updated == null)
                return NotFound();

            return Ok(updated);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
        catch (InvalidOperationException ex)
        {
            return Conflict(new { message = ex.Message });
        }
    }

    [HttpDelete("{id}")]
    [Authorize(Roles = Roles.Admin)]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<IActionResult> Delete(int id)
    {
        try
        {
            bool deleted = await _productService.DeleteAsync(id);

            if (!deleted)
                return NotFound();

            return NoContent();
        }
        catch (InvalidOperationException ex)
        {
            return Conflict(new { message = ex.Message });
        }
    }
}
```

#### `IbnSina/Controllers/AdminProductsController.cs`
```csharp
using Application.DTOs;
using Application.Services;
using Domain.Constants;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace IbnSina.Controllers;

[ApiController]
[Route("api/admin/products")]
[Authorize(Roles = Roles.Admin)]
public class AdminProductsController : ControllerBase
{
    private readonly ProductService _productService;

    public AdminProductsController(ProductService productService)
    {
        _productService = productService;
    }

    [HttpGet]
    [ProducesResponseType(typeof(PagedResult<AdminProductDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<PagedResult<AdminProductDto>>> GetAll(
        string? search, int? categoryId, bool? isActive, int page = 1, int pageSize = 20)
    {
        var result = await _productService.GetAllForAdminAsync(search, categoryId, isActive, page, pageSize);
        return Ok(result);
    }

    [HttpGet("low-stock")]
    [ProducesResponseType(typeof(List<AdminProductDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<List<AdminProductDto>>> GetLowStock()
    {
        var products = await _productService.GetLowStockAsync();
        return Ok(products);
    }

    [HttpPut("{id}/stock")]
    [ProducesResponseType(typeof(ProductDetailDto), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<ProductDetailDto>> UpdateStock(int id, UpdateStockDto input)
    {
        try
        {
            var updated = await _productService.UpdateStockAsync(id, input.Stock);

            if (updated == null)
                return NotFound(new { message = "Product not found." });

            return Ok(updated);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
        catch (InvalidOperationException ex)
        {
            return Conflict(new { message = ex.Message });
        }
    }

    [HttpPut("{id}/visibility")]
    [ProducesResponseType(typeof(AdminProductDto), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<AdminProductDto>> UpdateVisibility(int id, UpdateVisibilityDto input)
    {
        try
        {
            var updated = await _productService.UpdateVisibilityAsync(id, input.IsActive);

            if (updated == null)
                return NotFound(new { message = "Product not found." });

            return Ok(updated);
        }
        catch (InvalidOperationException ex)
        {
            return Conflict(new { message = ex.Message });
        }
    }
}
```

#### `IbnSina/Controllers/AdminSummaryController.cs`
```csharp
using Application.DTOs;
using Application.Services;
using Domain.Constants;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace IbnSina.Controllers;

[ApiController]
[Route("api/admin/summary")]
[Authorize(Roles = Roles.Admin)]
public class AdminSummaryController : ControllerBase
{
    private readonly AdminSummaryService _adminSummaryService;

    public AdminSummaryController(AdminSummaryService adminSummaryService)
    {
        _adminSummaryService = adminSummaryService;
    }

    [HttpGet]
    [ProducesResponseType(typeof(AdminSummaryDto), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<AdminSummaryDto>> GetSummary()
    {
        var summary = await _adminSummaryService.GetSummaryAsync();
        return Ok(summary);
    }
}
```

#### `IbnSina/Controllers/CategoriesController.cs`
```csharp
using Application.DTOs;
using Application.Services;
using Domain.Constants;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace IbnSina.Controllers;

[ApiController]
[Route("api/[controller]")]
public class CategoriesController : ControllerBase
{
    private readonly CategoryService _categoryService;

    public CategoriesController(CategoryService categoryService)
    {
        _categoryService = categoryService;
    }

    [HttpGet]
    public async Task<ActionResult<List<CategoryDto>>> GetAll()
    {
        var categories = await _categoryService.GetAllAsync();
        return Ok(categories);
    }

    [HttpGet("{id}")]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<CategoryDto>> GetById(int id)
    {
        var category = await _categoryService.GetByIdAsync(id);

        if (category == null)
            return NotFound();

        return Ok(category);
    }

    [HttpPost]
    [Authorize(Roles = Roles.Admin)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(CategoryDto), StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<CategoryDto>> Create(CategoryInputDto input)
    {
        try
        {
            var created = await _categoryService.CreateAsync(input);
            return CreatedAtAction(nameof(GetById), new { id = created.Id }, created);
        }
        catch (InvalidOperationException ex)
        {
            return Conflict(new { message = ex.Message });
        }
    }

    [HttpPut("{id}")]
    [Authorize(Roles = Roles.Admin)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<CategoryDto>> Update(int id, CategoryInputDto input)
    {
        try
        {
            var updated = await _categoryService.UpdateAsync(id, input);

            if (updated == null)
                return NotFound();

            return Ok(updated);
        }
        catch (InvalidOperationException ex)
        {
            return Conflict(new { message = ex.Message });
        }
    }

    [HttpDelete("{id}")]
    [Authorize(Roles = Roles.Admin)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<IActionResult> Delete(int id)
    {
        try
        {
            bool deleted = await _categoryService.DeleteAsync(id);

            if (!deleted)
                return NotFound();

            return NoContent();
        }
        catch (InvalidOperationException ex)
        {
            return Conflict(new { message = ex.Message });
        }
    }
}
```

---

## 8. Roadmap and suggested future additions

Active roadmap follows `docs/PLAN.md`:
- **B1 + Supervisor Refinements:** **DONE**
- **Flutter F1 → F2 → F3a (+ Part A):** **DONE**
- **B2 (Payments, Discounts, `RowVersion`):** **DONE**
- **Flutter F3b (+ UX Polish):** **DONE**
- **B3 (Admin Products, Visibility, Low-Stock, Admin Cancel, Dashboard Summary):** **DONE**
- **Flutter F4 (Admin Screens + Categories + Keyboard-Aware Auth):** **DONE**
- **Step 1A/1B (Shared Admin Image Upload + Product Photo Picker):** **DONE**
- **Step 2A/2B (Admin-Managed Tappable Home Banners):** **DONE**
- **Flutter F5 (Next):** Polish (load `IbnSinaDemoData.sql` + `IbnSinaFullSetup.sql`, real product/onboarding/banner graphics, offline static Nunito `.ttf` fonts, `--dart-define=API_BASE_URL=...`, optional free live hosting on MonsterASP.NET + standalone release APK, `README.md` with S24 Ultra screenshots, and 3-minute demo script).
- **Future Production Blueprint (Post-Internship):** `pharmacy_production_blueprint.md` documents the full plan for evolving this codebase into a real multi-branch pharmacy app (`.NET 10` LTS upgrade, `BranchAdmin` role, `Branches` + `BranchProducts` tables, FCM push alerts, rate limiting + 2FA + instant demotion revocation, curated allowlist + barcode read-only ERP sync, and ERP invoice-discount reconciliation).

---

## 9. Troubleshooting: errors met or likely

- **Visual Studio freezes on a line while Swagger spins:** A breakpoint (red dot) was set by mistake. Click the red dot (or press **F9**) and press **F5** to continue, or launch with **Ctrl + F5** (*Start Without Debugging*).
- **API refuses to start (`Jwt:Key is missing...`):** Set `{ "Jwt:Key": "<32+ chars>" }` in User Secrets.
- **`401` after changing a user's role in SQL:** The role is inside the JWT. Log in again to get a fresh token.
- **`400` on register password:** `ValidationService` requires 8–100 chars with at least 1 uppercase, 1 lowercase, 1 digit, and 1 special character (e.g. `Passw0rd!`).
- **Phone cannot reach local API:** Re-run `adb reverse tcp:5055 tcp:5055` and confirm with `adb reverse --list` (USB wiggles drop port forwarding). Use the plain `http` launch profile (`UseHttpsRedirection()` is disabled in Development).
- **Animations look laggy/stuttery on S24 Ultra 120Hz in `flutter run`:** Plain `flutter run` uses Debug JIT mode. Run `flutter run --profile` (AOT compiled) to verify true production smoothness.
- **Swagger auto-auth not firing:** Hard-refresh Swagger (**Ctrl + Shift + R**) so the browser loads `/swagger-auto-auth.js`.
- **`413 Payload Too Large` on image upload:** Kestrel rejects files over 6 MB before the controller runs (no JSON body). Handled explicitly in Flutter's `ApiException` with a friendly message.
- **`wwwroot` on fresh server deploy:** Ensure `wwwroot/` exists at startup (e.g., contains `swagger-auto-auth.js` or a placeholder) so `app.UseStaticFiles()` initializes properly, and keep *"Remove additional files at destination"* unchecked in Visual Studio Publish so uploaded photos aren't wiped.
- **`DBCC CHECKIDENT (..., RESEED, 0)` on an empty table:** Gives Id `0` on the first insert. Use conditional reseed before running `IbnSinaDemoData.sql`.

---

## 10. Rules for any AI continuing this work

- Follow Section 1 (simple, step-by-step, complete file contents, explain *why*, state when unverified).
- Preserve exact project/namespace/class names. Keep Clean Architecture boundaries (`Domain` → nothing; `Application` → `Domain`; `Infrastructure` → `Application`; `IbnSina` → `Application`, `Infrastructure`, `Domain`).
- Keep `.NET 7` / EF Core `7.x` / `System.IdentityModel.Tokens.Jwt` `6.35.0` unless the learner asks to upgrade.
- Never commit secrets (`secrets.json`), never return `PasswordHash` or `RefreshTokenHash`, never store/log card numbers, never trust `userId` from request bodies (always `User.GetUserId()`).
- Orders and cancellations must be atomic transactions; other users' orders/cart lines always return `404` (never `403`).
- `docs/PLAN.md` is the owner's source of truth for Flutter; propose changes explicitly rather than altering contracts silently.

---

## 11. Glossary

Standard terms established across Sessions 9–12 and Phase 2: REST, DTO, Entity, Repository, Service, Controller, DI (`AddScoped`/`AddSingleton`), EF Core (`DbContext`, `AsNoTracking`, Value Converters), Soft Delete, JWT (`sub`, `email`, `name`, `role`, `jti`), Refresh Token Rotation, BCrypt, User Secrets, Transaction, Optimistic Concurrency (`RowVersion` → `409`), IDOR (`404`), `PagedResult`, `StockStatus`, `wwwroot` static files, CHECK constraints, `IPaymentService`, `ProductPricing`, `AdminSummaryDto`, `IFileStorageService`, magic-byte validation, multipart `FormData` 401 retry, `flutter run --profile` (AOT vs JIT).

---

## 12. Reference material created during the chat

- SQL scripts: `IbnSinaDatabase.sql`, `IbnSinaUsersAndCart.sql`, `IbnSinaOrders.sql`, `IbnSinaBatch1.sql`, `IbnSinaBatch2.sql`, `IbnSinaBanners.sql`, `IbnSinaDemoData.sql` (not yet run).
- Postman: `IbnSina.postman_collection.json` (36 requests) & `IbnSina.postman_environment.json`.
- Flutter docs & previews: `docs/PLAN.md`, `docs/design_system.html` (v4), `docs/auth_keyboard_preview.html`.
- Future production reference: `pharmacy_production_blueprint.md`.

---

## 13. Session 2 PDF (course "Session 10"): database schema notes

Database `IbnSinaPharma` on `(localdb)\MSSQLLocalDB`. Tables (7): `Categories`, `Products`, `Users`, `CartItems`, `Orders`, `OrderItems`, `Banners`. PascalCase columns matching EF Core entities directly.

---

## 14. Session 3 (course "Session 11"): Auth, Roles, Refresh Tokens and Cart

### 14.1 Current full code — Auth, Users, Cart, Infrastructure & API Wiring

*(All files below are synced to 27 December 2026 — Batch 3 + Step 1A + Step 2A.)*

#### `Domain/Constants/Roles.cs`
```csharp
namespace Domain.Constants;

public static class Roles
{
    public const string User = "User";
    public const string Admin = "Admin";

    public static bool IsValid(string role)
    {
        return role == User || role == Admin;
    }
}
```

#### `Domain/Entities/User.cs`
```csharp
using Domain.Constants;

namespace Domain.Entities;

public class User
{
    public int Id { get; set; }
    public string FullName { get; set; } = "";
    public string Email { get; set; } = "";
    public string PasswordHash { get; set; } = "";
    public string Role { get; set; } = Roles.User;
    public string? Phone { get; set; }
    public string? Address { get; set; }
    public string? RefreshTokenHash { get; set; }
    public DateTime? RefreshTokenExpiresAt { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
```

#### `Domain/Entities/CartItem.cs`
```csharp
namespace Domain.Entities;

public class CartItem
{
    public int Id { get; set; }
    public int UserId { get; set; }
    public int ProductId { get; set; }
    public Product? Product { get; set; }
    public int Quantity { get; set; }
    public DateTime AddedAt { get; set; } = DateTime.UtcNow;
}
```

#### `Application/DTOs/RegisterDto.cs`
```csharp
using System.ComponentModel.DataAnnotations;

namespace Application.DTOs;

public class RegisterDto
{
    [Required, StringLength(100)]
    public string FullName { get; set; } = "";

    [Required, EmailAddress, StringLength(150)]
    public string Email { get; set; } = "";

    [Required, StringLength(100, MinimumLength = 8)]
    public string Password { get; set; } = "";

    [StringLength(30)]
    public string? Phone { get; set; }
}
```

#### `Application/DTOs/LoginDto.cs`
```csharp
using System.ComponentModel.DataAnnotations;

namespace Application.DTOs;

public class LoginDto
{
    [Required, EmailAddress]
    public string Email { get; set; } = "";

    [Required]
    public string Password { get; set; } = "";
}
```

#### `Application/DTOs/RefreshRequestDto.cs`
```csharp
using System.ComponentModel.DataAnnotations;

namespace Application.DTOs;

public class RefreshRequestDto
{
    [Required]
    public string RefreshToken { get; set; } = "";
}
```

#### `Application/DTOs/UpdateRoleDto.cs`
```csharp
using System.ComponentModel.DataAnnotations;

namespace Application.DTOs;

public class UpdateRoleDto
{
    [Required]
    public string Role { get; set; } = "";
}
```

#### `Application/DTOs/UserDto.cs`
```csharp
using Domain.Entities;

namespace Application.DTOs;

public record UserDto(int Id, string FullName, string Email, string Role, DateTime CreatedAt, string? Phone, string? Address)
{
    public static UserDto From(User user)
    {
        return new UserDto(user.Id, user.FullName, user.Email, user.Role, user.CreatedAt, user.Phone, user.Address);
    }
}
```

#### `Application/DTOs/UpdateProfileDto.cs`
```csharp
using System.ComponentModel.DataAnnotations;

namespace Application.DTOs;

public class UpdateProfileDto
{
    [Required, StringLength(100)]
    public string FullName { get; set; } = "";

    [StringLength(30)]
    public string? Phone { get; set; }

    [StringLength(300)]
    public string? Address { get; set; }
}
```

#### `Application/DTOs/AuthResponseDto.cs`
```csharp
namespace Application.DTOs;

public record AuthResponseDto(string Token, DateTime ExpiresAt, string RefreshToken, UserDto User);
```

#### `Application/DTOs/AddToCartDto.cs`
```csharp
using System.ComponentModel.DataAnnotations;

namespace Application.DTOs;

public class AddToCartDto
{
    [Range(1, int.MaxValue)]
    public int ProductId { get; set; }

    [Range(1, int.MaxValue)]
    public int Quantity { get; set; }
}
```

#### `Application/DTOs/UpdateCartItemDto.cs`
```csharp
using System.ComponentModel.DataAnnotations;

namespace Application.DTOs;

public class UpdateCartItemDto
{
    [Range(1, int.MaxValue)]
    public int Quantity { get; set; }
}
```

#### `Application/DTOs/CartItemDto.cs`
```csharp
namespace Application.DTOs;

public record CartItemDto(
    int Id,
    int ProductId,
    string ProductName,
    decimal UnitPrice,
    decimal? OriginalUnitPrice,
    int? DiscountPercent,
    int Quantity,
    decimal LineTotal,
    string? ImageUrl,
    int Stock,
    bool IsAvailable);
```

#### `Application/DTOs/CartDto.cs`
```csharp
namespace Application.DTOs;

public record CartDto(
    List<CartItemDto> Items,
    decimal TotalAmount,
    decimal TotalSavings,
    int ItemCount,
    bool CanCheckout);
```

#### `Application/Interfaces/IUserRepository.cs`
```csharp
using Domain.Entities;

namespace Application.Interfaces;

public interface IUserRepository
{
    Task<User?> GetByIdAsync(int id);
    Task<User?> GetByEmailAsync(string email);
    Task<User?> GetByRefreshTokenHashAsync(string hash);
    Task<bool> EmailExistsAsync(string email);
    Task<List<User>> GetAllAsync();
    Task AddAsync(User user);
    Task SaveChangesAsync();
}
```

#### `Application/Interfaces/IPasswordHasher.cs`
```csharp
namespace Application.Interfaces;

public interface IPasswordHasher
{
    string Hash(string password);
    bool Verify(string password, string hash);
}
```

#### `Application/Interfaces/ITokenService.cs`
```csharp
using Domain.Entities;

namespace Application.Interfaces;

public interface ITokenService
{
    (string Token, DateTime ExpiresAt) CreateAccessToken(User user);
    string CreateRefreshToken();
    string HashToken(string token);
    DateTime GetRefreshTokenExpiry();
}
```

#### `Application/Interfaces/ICartRepository.cs`
```csharp
using Domain.Entities;

namespace Application.Interfaces;

public interface ICartRepository
{
    Task<List<CartItem>> GetByUserAsync(int userId);
    Task<CartItem?> GetByIdForUserAsync(int id, int userId);
    Task<CartItem?> GetByUserAndProductAsync(int userId, int productId);
    Task AddAsync(CartItem item);
    Task RemoveAsync(CartItem item);
    Task RemoveAllForUserAsync(int userId);
    Task SaveChangesAsync();
}
```

#### `Application/Services/AuthService.cs`
```csharp
using Application.DTOs;
using Application.Interfaces;
using Domain.Constants;
using Domain.Entities;

namespace Application.Services;

public class AuthService
{
    private readonly IUserRepository _userRepository;
    private readonly IPasswordHasher _passwordHasher;
    private readonly ITokenService _tokenService;
    private readonly ValidationService _validationService;

    public AuthService(
        IUserRepository userRepository,
        IPasswordHasher passwordHasher,
        ITokenService tokenService,
        ValidationService validationService)
    {
        _userRepository = userRepository;
        _passwordHasher = passwordHasher;
        _tokenService = tokenService;
        _validationService = validationService;
    }

    public async Task<AuthResponseDto> RegisterAsync(RegisterDto input)
    {
        _validationService.ValidatePassword(input.Password);

        string email = input.Email.Trim().ToLowerInvariant();

        if (await _userRepository.EmailExistsAsync(email))
            throw new ArgumentException("An account with this email already exists.");

        User user = new User
        {
            FullName = input.FullName.Trim(),
            Email = email,
            Phone = _validationService.CleanPhone(input.Phone),
            PasswordHash = _passwordHasher.Hash(input.Password),
            Role = Roles.User
        };

        await _userRepository.AddAsync(user);
        return await CreateAuthResponseAsync(user);
    }

    public async Task<AuthResponseDto?> LoginAsync(LoginDto input)
    {
        string email = input.Email.Trim().ToLowerInvariant();

        User? user = await _userRepository.GetByEmailAsync(email);
        if (user == null || !_passwordHasher.Verify(input.Password, user.PasswordHash))
            return null;

        return await CreateAuthResponseAsync(user);
    }

    public async Task<AuthResponseDto?> RefreshAsync(string refreshToken)
    {
        string hash = _tokenService.HashToken(refreshToken);

        User? user = await _userRepository.GetByRefreshTokenHashAsync(hash);
        if (user == null
            || user.RefreshTokenExpiresAt == null
            || user.RefreshTokenExpiresAt <= DateTime.UtcNow)
            return null;

        return await CreateAuthResponseAsync(user);
    }

    public async Task LogoutAsync(int userId)
    {
        User? user = await _userRepository.GetByIdAsync(userId);
        if (user == null)
            return;

        user.RefreshTokenHash = null;
        user.RefreshTokenExpiresAt = null;
        await _userRepository.SaveChangesAsync();
    }

    public async Task<UserDto?> GetProfileAsync(int userId)
    {
        User? user = await _userRepository.GetByIdAsync(userId);
        if (user == null)
            return null;

        return UserDto.From(user);
    }

    public async Task<UserDto?> UpdateProfileAsync(int userId, UpdateProfileDto input)
    {
        User? user = await _userRepository.GetByIdAsync(userId);
        if (user == null)
            return null;

        user.FullName = input.FullName.Trim();
        user.Phone = _validationService.CleanPhone(input.Phone);
        user.Address = string.IsNullOrWhiteSpace(input.Address) ? null : input.Address.Trim();

        await _userRepository.SaveChangesAsync();
        return UserDto.From(user);
    }

    private async Task<AuthResponseDto> CreateAuthResponseAsync(User user)
    {
        var access = _tokenService.CreateAccessToken(user);
        string refreshToken = _tokenService.CreateRefreshToken();

        user.RefreshTokenHash = _tokenService.HashToken(refreshToken);
        user.RefreshTokenExpiresAt = _tokenService.GetRefreshTokenExpiry();
        await _userRepository.SaveChangesAsync();

        return new AuthResponseDto(access.Token, access.ExpiresAt, refreshToken, UserDto.From(user));
    }
}
```

#### `Application/Services/UserService.cs`
```csharp
using Application.DTOs;
using Application.Interfaces;
using Domain.Constants;
using Domain.Entities;

namespace Application.Services;

public class UserService
{
    private readonly IUserRepository _userRepository;

    public UserService(IUserRepository userRepository)
    {
        _userRepository = userRepository;
    }

    public async Task<List<UserDto>> GetAllAsync()
    {
        List<User> users = await _userRepository.GetAllAsync();
        return users.Select(UserDto.From).ToList();
    }

    public async Task<UserDto?> UpdateRoleAsync(int currentUserId, int targetUserId, string role)
    {
        if (!Roles.IsValid(role))
            throw new ArgumentException("Role must be User or Admin.");

        if (currentUserId == targetUserId)
            throw new ArgumentException("You cannot change your own role.");

        User? user = await _userRepository.GetByIdAsync(targetUserId);
        if (user == null)
            return null;

        user.Role = role;
        await _userRepository.SaveChangesAsync();
        return UserDto.From(user);
    }
}
```

#### `Application/Services/CartService.cs`
```csharp
using Application.DTOs;
using Application.Interfaces;
using Domain.Entities;

namespace Application.Services;

public class CartService
{
    private readonly ICartRepository _cartRepository;
    private readonly IProductRepository _productRepository;

    public CartService(ICartRepository cartRepository, IProductRepository productRepository)
    {
        _cartRepository = cartRepository;
        _productRepository = productRepository;
    }

    public async Task<CartDto> GetCartAsync(int userId)
    {
        List<CartItem> items = await _cartRepository.GetByUserAsync(userId);
        List<CartItemDto> lines = items.Select(ToItemDto).ToList();

        decimal total = lines.Where(l => l.IsAvailable).Sum(l => l.LineTotal);
        decimal totalSavings = lines
            .Where(l => l.IsAvailable && l.OriginalUnitPrice.HasValue)
            .Sum(l => (l.OriginalUnitPrice!.Value - l.UnitPrice) * l.Quantity);
        int itemCount = lines.Sum(l => l.Quantity);
        bool canCheckout = lines.Count > 0 && lines.All(l => l.IsAvailable && l.Quantity <= l.Stock);

        return new CartDto(lines, total, totalSavings, itemCount, canCheckout);
    }

    public async Task<CartItemDto?> AddAsync(int userId, AddToCartDto input)
    {
        Product? product = await _productRepository.GetActiveByIdAsync(input.ProductId);
        if (product == null)
            return null;

        CartItem? item = await _cartRepository.GetByUserAndProductAsync(userId, product.Id);
        int newQuantity = (item?.Quantity ?? 0) + input.Quantity;
        CheckStock(product, newQuantity);

        if (item == null)
        {
            item = new CartItem
            {
                UserId = userId,
                ProductId = product.Id,
                Quantity = newQuantity
            };
            await _cartRepository.AddAsync(item);
        }
        else
        {
            item.Quantity = newQuantity;
            await _cartRepository.SaveChangesAsync();
        }

        item.Product = product;
        return ToItemDto(item);
    }

    public async Task<CartItemDto?> UpdateAsync(int userId, int itemId, int quantity)
    {
        CartItem? item = await _cartRepository.GetByIdForUserAsync(itemId, userId);
        if (item == null)
            return null;

        if (!item.Product!.IsActive)
            throw new ArgumentException($"{item.Product.Name} is no longer available. Remove it from your cart.");

        CheckStock(item.Product!, quantity);

        item.Quantity = quantity;
        await _cartRepository.SaveChangesAsync();
        return ToItemDto(item);
    }

    public async Task<bool> RemoveAsync(int userId, int itemId)
    {
        CartItem? item = await _cartRepository.GetByIdForUserAsync(itemId, userId);
        if (item == null)
            return false;

        await _cartRepository.RemoveAsync(item);
        return true;
    }

    public async Task ClearAsync(int userId)
    {
        await _cartRepository.RemoveAllForUserAsync(userId);
    }

    private static void CheckStock(Product product, int quantity)
    {
        if (quantity > product.Stock)
            throw new ArgumentException($"Only {product.Stock} in stock for {product.Name}.");
    }

    private static CartItemDto ToItemDto(CartItem item)
    {
        Product product = item.Product!;
        bool isAvailable = product.IsActive && product.Stock > 0;
        decimal unitPrice = ProductPricing.GetEffectivePrice(product.Price, product.DiscountPrice);

        return new CartItemDto(
            item.Id,
            item.ProductId,
            product.Name,
            unitPrice,
            ProductPricing.GetOriginalPrice(product.Price, product.DiscountPrice),
            ProductPricing.GetDiscountPercent(product.Price, product.DiscountPrice),
            item.Quantity,
            unitPrice * item.Quantity,
            product.ImageUrl,
            product.Stock,
            isAvailable);
    }
}
```

#### `Infrastructure/Auth/JwtSettings.cs`
```csharp
namespace Infrastructure.Auth;

public class JwtSettings
{
    public string Key { get; set; } = "";
    public string Issuer { get; set; } = "";
    public string Audience { get; set; } = "";
    public int AccessTokenMinutes { get; set; } = 30;
    public int RefreshTokenDays { get; set; } = 7;
}
```

#### `Infrastructure/Auth/BCryptPasswordHasher.cs`
```csharp
using Application.Interfaces;

namespace Infrastructure.Auth;

public class BCryptPasswordHasher : IPasswordHasher
{
    public string Hash(string password)
    {
        return BCrypt.Net.BCrypt.HashPassword(password);
    }

    public bool Verify(string password, string hash)
    {
        return BCrypt.Net.BCrypt.Verify(password, hash);
    }
}
```

#### `Infrastructure/Auth/JwtTokenService.cs`
```csharp
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using Application.Interfaces;
using Domain.Entities;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.Tokens;

namespace Infrastructure.Auth;

public class JwtTokenService : ITokenService
{
    private readonly JwtSettings _settings;

    public JwtTokenService(IOptions<JwtSettings> options)
    {
        _settings = options.Value;
    }

    public (string Token, DateTime ExpiresAt) CreateAccessToken(User user)
    {
        List<Claim> claims = new List<Claim>
        {
            new Claim(JwtRegisteredClaimNames.Sub, user.Id.ToString()),
            new Claim(JwtRegisteredClaimNames.Email, user.Email),
            new Claim(JwtRegisteredClaimNames.Name, user.FullName),
            new Claim("role", user.Role),
            new Claim(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString())
        };

        SymmetricSecurityKey key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_settings.Key));
        SigningCredentials credentials = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);
        DateTime expiresAt = DateTime.UtcNow.AddMinutes(_settings.AccessTokenMinutes);

        JwtSecurityToken token = new JwtSecurityToken(
            issuer: _settings.Issuer,
            audience: _settings.Audience,
            claims: claims,
            expires: expiresAt,
            signingCredentials: credentials);

        string tokenText = new JwtSecurityTokenHandler().WriteToken(token);
        return (tokenText, expiresAt);
    }

    public string CreateRefreshToken()
    {
        return Convert.ToBase64String(RandomNumberGenerator.GetBytes(64));
    }

    public string HashToken(string token)
    {
        byte[] hash = SHA256.HashData(Encoding.UTF8.GetBytes(token));
        return Convert.ToBase64String(hash);
    }

    public DateTime GetRefreshTokenExpiry()
    {
        return DateTime.UtcNow.AddDays(_settings.RefreshTokenDays);
    }
}
```

#### `Infrastructure/Data/UtcDateTimeConverters.cs`
```csharp
using Microsoft.EntityFrameworkCore.Storage.ValueConversion;

namespace Infrastructure.Data;

public class UtcDateTimeConverter : ValueConverter<DateTime, DateTime>
{
    public UtcDateTimeConverter()
        : base(v => v, v => DateTime.SpecifyKind(v, DateTimeKind.Utc))
    {
    }
}

public class NullableUtcDateTimeConverter : ValueConverter<DateTime?, DateTime?>
{
    public NullableUtcDateTimeConverter()
        : base(
            v => v,
            v => v.HasValue ? DateTime.SpecifyKind(v.Value, DateTimeKind.Utc) : v)
    {
    }
}
```

#### `Infrastructure/Data/AppDbContext.cs`
```csharp
using Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace Infrastructure.Data;

public class AppDbContext : DbContext
{
    public AppDbContext(DbContextOptions<AppDbContext> options) : base(options)
    {
    }

    public DbSet<Product> Products => Set<Product>();
    public DbSet<Category> Categories => Set<Category>();
    public DbSet<User> Users => Set<User>();
    public DbSet<CartItem> CartItems => Set<CartItem>();
    public DbSet<Order> Orders => Set<Order>();
    public DbSet<OrderItem> OrderItems => Set<OrderItem>();
    public DbSet<Banner> Banners => Set<Banner>();

    protected override void ConfigureConventions(ModelConfigurationBuilder configurationBuilder)
    {
        configurationBuilder.Properties<DateTime>().HaveConversion<UtcDateTimeConverter>();
        configurationBuilder.Properties<DateTime?>().HaveConversion<NullableUtcDateTimeConverter>();
    }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Product>().Property(p => p.Price).HasPrecision(10, 2);
        modelBuilder.Entity<Product>().Property(p => p.DiscountPrice).HasPrecision(10, 2);
        modelBuilder.Entity<Product>().Property(p => p.RowVersion).IsRowVersion();

        modelBuilder.Entity<Order>().Property(o => o.TotalAmount).HasPrecision(10, 2);
        modelBuilder.Entity<Order>().Property(o => o.RowVersion).IsRowVersion();

        modelBuilder.Entity<OrderItem>().Property(i => i.UnitPrice).HasPrecision(10, 2);
        modelBuilder.Entity<OrderItem>().Property(i => i.Subtotal).HasPrecision(10, 2);
    }
}
```

#### `Infrastructure/Repositories/UserRepository.cs`
```csharp
using Application.Interfaces;
using Domain.Entities;
using Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace Infrastructure.Repositories;

public class UserRepository : IUserRepository
{
    private readonly AppDbContext _context;

    public UserRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<User?> GetByIdAsync(int id)
    {
        return await _context.Users.FirstOrDefaultAsync(u => u.Id == id);
    }

    public async Task<User?> GetByEmailAsync(string email)
    {
        return await _context.Users.FirstOrDefaultAsync(u => u.Email == email);
    }

    public async Task<User?> GetByRefreshTokenHashAsync(string hash)
    {
        return await _context.Users.FirstOrDefaultAsync(u => u.RefreshTokenHash == hash);
    }

    public async Task<bool> EmailExistsAsync(string email)
    {
        return await _context.Users.AnyAsync(u => u.Email == email);
    }

    public async Task<List<User>> GetAllAsync()
    {
        return await _context.Users.OrderBy(u => u.Id).ToListAsync();
    }

    public async Task AddAsync(User user)
    {
        _context.Users.Add(user);
        await _context.SaveChangesAsync();
    }

    public async Task SaveChangesAsync()
    {
        await _context.SaveChangesAsync();
    }
}
```

#### `Infrastructure/Repositories/CartRepository.cs`
```csharp
using Application.Interfaces;
using Domain.Entities;
using Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace Infrastructure.Repositories;

public class CartRepository : ICartRepository
{
    private readonly AppDbContext _context;

    public CartRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<List<CartItem>> GetByUserAsync(int userId)
    {
        return await _context.CartItems
            .Include(c => c.Product)
            .Where(c => c.UserId == userId)
            .OrderBy(c => c.AddedAt)
            .ToListAsync();
    }

    public async Task<CartItem?> GetByIdForUserAsync(int id, int userId)
    {
        return await _context.CartItems
            .Include(c => c.Product)
            .FirstOrDefaultAsync(c => c.Id == id && c.UserId == userId);
    }

    public async Task<CartItem?> GetByUserAndProductAsync(int userId, int productId)
    {
        return await _context.CartItems
            .FirstOrDefaultAsync(c => c.UserId == userId && c.ProductId == productId);
    }

    public async Task AddAsync(CartItem item)
    {
        _context.CartItems.Add(item);
        await _context.SaveChangesAsync();
    }

    public async Task RemoveAsync(CartItem item)
    {
        _context.CartItems.Remove(item);
        await _context.SaveChangesAsync();
    }

    public async Task RemoveAllForUserAsync(int userId)
    {
        List<CartItem> items = await _context.CartItems
            .Where(c => c.UserId == userId)
            .ToListAsync();

        _context.CartItems.RemoveRange(items);
        await _context.SaveChangesAsync();
    }

    public async Task SaveChangesAsync()
    {
        await _context.SaveChangesAsync();
    }
}
```

#### `IbnSina/Extensions/ClaimsPrincipalExtensions.cs`
```csharp
using System.Security.Claims;

namespace IbnSina.Extensions;

public static class ClaimsPrincipalExtensions
{
    public static int GetUserId(this ClaimsPrincipal user)
    {
        string? value = user.FindFirstValue("sub")
            ?? user.FindFirstValue(ClaimTypes.NameIdentifier);

        if (!int.TryParse(value, out int id))
            throw new InvalidOperationException("The token has no valid user id.");

        return id;
    }
}
```

#### `IbnSina/Controllers/AuthController.cs`
```csharp
using Application.DTOs;
using Application.Services;
using IbnSina.Extensions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace IbnSina.Controllers;

[ApiController]
[Route("api/[controller]")]
public class AuthController : ControllerBase
{
    private readonly AuthService _authService;

    public AuthController(AuthService authService)
    {
        _authService = authService;
    }

    [HttpPost("register")]
    [ProducesResponseType(typeof(AuthResponseDto), StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<ActionResult<AuthResponseDto>> Register(RegisterDto input)
    {
        try
        {
            var result = await _authService.RegisterAsync(input);
            return Created("/api/Auth/me", result);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpPost("login")]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<AuthResponseDto>> Login(LoginDto input)
    {
        var result = await _authService.LoginAsync(input);

        if (result == null)
            return Unauthorized(new { message = "Invalid email or password." });

        return Ok(result);
    }

    [HttpPost("refresh")]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<AuthResponseDto>> Refresh(RefreshRequestDto input)
    {
        var result = await _authService.RefreshAsync(input.RefreshToken);

        if (result == null)
            return Unauthorized(new { message = "Invalid or expired refresh token." });

        return Ok(result);
    }

    [Authorize]
    [HttpGet("me")]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<UserDto>> Me()
    {
        var profile = await _authService.GetProfileAsync(User.GetUserId());

        if (profile == null)
            return Unauthorized();

        return Ok(profile);
    }

    [Authorize]
    [HttpPut("me")]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<UserDto>> UpdateMe(UpdateProfileDto input)
    {
        try
        {
            var updated = await _authService.UpdateProfileAsync(User.GetUserId(), input);

            if (updated == null)
                return Unauthorized();

            return Ok(updated);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [Authorize]
    [HttpPost("logout")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> Logout()
    {
        await _authService.LogoutAsync(User.GetUserId());
        return NoContent();
    }
}
```

#### `IbnSina/Controllers/UsersController.cs`
```csharp
using Application.DTOs;
using Application.Services;
using Domain.Constants;
using IbnSina.Extensions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace IbnSina.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize(Roles = Roles.Admin)]
public class UsersController : ControllerBase
{
    private readonly UserService _userService;

    public UsersController(UserService userService)
    {
        _userService = userService;
    }

    [HttpGet]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<List<UserDto>>> GetAll()
    {
        var users = await _userService.GetAllAsync();
        return Ok(users);
    }

    [HttpPut("{id}/role")]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<UserDto>> UpdateRole(int id, UpdateRoleDto input)
    {
        try
        {
            var updated = await _userService.UpdateRoleAsync(User.GetUserId(), id, input.Role);

            if (updated == null)
                return NotFound();

            return Ok(updated);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }
}
```

#### `IbnSina/Controllers/CartController.cs`
```csharp
using Application.DTOs;
using Application.Services;
using IbnSina.Extensions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace IbnSina.Controllers;

[Authorize]
[ApiController]
[Route("api/[controller]")]
public class CartController : ControllerBase
{
    private readonly CartService _cartService;

    public CartController(CartService cartService)
    {
        _cartService = cartService;
    }

    [HttpGet]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<CartDto>> GetCart()
    {
        var cart = await _cartService.GetCartAsync(User.GetUserId());
        return Ok(cart);
    }

    [HttpPost]
    [ProducesResponseType(typeof(CartItemDto), StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<CartItemDto>> Add(AddToCartDto input)
    {
        try
        {
            var item = await _cartService.AddAsync(User.GetUserId(), input);

            if (item == null)
                return NotFound(new { message = "Product not found." });

            return Created("/api/Cart", item);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpPut("{id}")]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<CartItemDto>> Update(int id, UpdateCartItemDto input)
    {
        try
        {
            var item = await _cartService.UpdateAsync(User.GetUserId(), id, input.Quantity);

            if (item == null)
                return NotFound(new { message = "Cart line not found." });

            return Ok(item);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpDelete("{id}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Remove(int id)
    {
        bool removed = await _cartService.RemoveAsync(User.GetUserId(), id);

        if (!removed)
            return NotFound(new { message = "Cart line not found." });

        return NoContent();
    }

    [HttpDelete]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> Clear()
    {
        await _cartService.ClearAsync(User.GetUserId());
        return NoContent();
    }
}
```

#### `IbnSina/wwwroot/swagger-auto-auth.js`
```javascript
(function () {
    const originalFetch = window.fetch;

    window.fetch = async function (...args) {
        const response = await originalFetch.apply(this, args);

        try {
            const url = (typeof args[0] === "string" ? args[0] : args[0]?.url || "").toLowerCase();

            if (
                response.ok &&
                (url.includes("/api/auth/login") ||
                    url.includes("/api/auth/register") ||
                    url.includes("/api/auth/refresh"))
            ) {
                const data = await response.clone().json();
                if (data && data.token && window.ui) {
                    window.ui.preauthorizeApiKey("Bearer", data.token);
                    console.log("[Swagger Auto-Auth] Bearer token applied.");
                }
            }

            if (response.ok && url.includes("/api/auth/logout") && window.ui) {
                window.ui.authActions.logout(["Bearer"]);
                console.log("[Swagger Auto-Auth] Bearer token cleared.");
            }
        } catch (err) {
            console.warn("[Swagger Auto-Auth] Skipped:", err);
        }

        return response;
    };
})();
```

#### `IbnSina/appsettings.json`
```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=(localdb)\\MSSQLLocalDB;Database=IbnSinaPharma;Trusted_Connection=True;TrustServerCertificate=True;"
  },
  "Jwt": {
    "Key": "SET-THIS-IN-USER-SECRETS",
    "Issuer": "IbnSinaApi",
    "Audience": "IbnSinaClients",
    "AccessTokenMinutes": 30,
    "RefreshTokenDays": 7
  },
  "Inventory": {
    "LowStockThreshold": 20
  },
  "Logging": {
    "LogLevel": {
      "Default": "Information",
      "Microsoft.AspNetCore": "Warning"
    }
  },
  "AllowedHosts": "*"
}
```

#### `IbnSina/Program.cs`
```csharp
using System.Text;
using Application.Interfaces;
using Application.Services;
using Application.Settings;
using Infrastructure.Auth;
using Infrastructure.Data;
using Infrastructure.Payments;
using Infrastructure.Repositories;
using Infrastructure.Storage;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Diagnostics;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();

builder.Services.AddSwaggerGen(options =>
{
    options.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
    {
        Name = "Authorization",
        Type = SecuritySchemeType.Http,
        Scheme = "bearer",
        BearerFormat = "JWT",
        In = ParameterLocation.Header,
        Description = "Paste only the token. Swagger adds the word Bearer for you."
    });

    options.AddSecurityRequirement(new OpenApiSecurityRequirement
    {
        {
            new OpenApiSecurityScheme
            {
                Reference = new OpenApiReference
                {
                    Type = ReferenceType.SecurityScheme,
                    Id = "Bearer"
                }
            },
            Array.Empty<string>()
        }
    });
});

builder.Services.AddDbContext<AppDbContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection")));

JwtSettings jwtSettings = builder.Configuration.GetSection("Jwt").Get<JwtSettings>() ?? new JwtSettings();
if (string.IsNullOrWhiteSpace(jwtSettings.Key) || jwtSettings.Key.Length < 32)
    throw new InvalidOperationException("Jwt:Key is missing or shorter than 32 characters. Set it with User Secrets.");

builder.Services.Configure<JwtSettings>(builder.Configuration.GetSection("Jwt"));

builder.Services.AddScoped<IProductRepository, ProductRepository>();
builder.Services.AddScoped<ICategoryRepository, CategoryRepository>();
builder.Services.AddScoped<IBannerRepository, BannerRepository>();
builder.Services.AddScoped<IUserRepository, UserRepository>();
builder.Services.AddScoped<ICartRepository, CartRepository>();
builder.Services.AddScoped<IOrderRepository, OrderRepository>();
builder.Services.AddScoped<IAdminSummaryRepository, AdminSummaryRepository>();
builder.Services.AddScoped<IPasswordHasher, BCryptPasswordHasher>();
builder.Services.AddScoped<ITokenService, JwtTokenService>();
builder.Services.AddScoped<IPaymentService, FakePaymentService>();

builder.Services.AddSingleton(new InventorySettings
{
    LowStockThreshold = builder.Configuration.GetValue<int>("Inventory:LowStockThreshold", 20)
});

string webRootPath = builder.Environment.WebRootPath
    ?? Path.Combine(builder.Environment.ContentRootPath, "wwwroot");

builder.Services.AddSingleton<IFileStorageService>(
    new LocalFileStorageService(webRootPath));

builder.Services.AddSingleton<ValidationService>();
builder.Services.AddScoped<ProductService>();
builder.Services.AddScoped<CategoryService>();
builder.Services.AddScoped<BannerService>();
builder.Services.AddScoped<AuthService>();
builder.Services.AddScoped<UserService>();
builder.Services.AddScoped<CartService>();
builder.Services.AddScoped<OrderService>();
builder.Services.AddScoped<AdminSummaryService>();

builder.Services
    .AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.MapInboundClaims = false;

        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidIssuer = jwtSettings.Issuer,
            ValidateAudience = true,
            ValidAudience = jwtSettings.Audience,
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtSettings.Key)),
            ValidateLifetime = true,
            ClockSkew = TimeSpan.Zero,
            NameClaimType = "name",
            RoleClaimType = "role"
        };
    });

builder.Services.AddAuthorization();

var app = builder.Build();

app.UseExceptionHandler(errorApp =>
{
    errorApp.Run(async context =>
    {
        var feature = context.Features.Get<IExceptionHandlerFeature>();
        var logger = context.RequestServices.GetRequiredService<ILogger<Program>>();
        logger.LogError(feature?.Error, "Unhandled error on {Path}", context.Request.Path);

        context.Response.StatusCode = StatusCodes.Status500InternalServerError;
        await context.Response.WriteAsJsonAsync(new { message = "Something went wrong on the server." });
    });
});

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI(options =>
    {
        options.EnablePersistAuthorization();
        options.InjectJavascript("/swagger-auto-auth.js");
    });
}
else
{
    app.UseHttpsRedirection();
}

app.UseStaticFiles();
app.UseAuthentication();
app.UseAuthorization();
app.MapControllers();

app.Run();
```

---

## 15. Session 4 (course "Session 12"): Orders, Payments, Transactions, Cancel & Admin Orders

### 15.1 Current full code — Orders & Payments (Customer + Admin)

*(All files below are synced to 27 December 2026.)*

#### `Domain/Constants/OrderStatus.cs`
```csharp
namespace Domain.Constants;

public static class OrderStatus
{
    public const string Pending = "Pending";
    public const string Shipped = "Shipped";
    public const string Delivered = "Delivered";
    public const string Cancelled = "Cancelled";

    public static bool IsValid(string status)
    {
        return status == Pending
            || status == Shipped
            || status == Delivered
            || status == Cancelled;
    }

    public static bool CanAdvance(string currentStatus, string nextStatus)
    {
        return (currentStatus == Pending && nextStatus == Shipped)
            || (currentStatus == Shipped && nextStatus == Delivered);
    }
}
```

#### `Domain/Constants/PaymentMethods.cs`
```csharp
namespace Domain.Constants;

public static class PaymentMethods
{
    public const string CashOnDelivery = "CashOnDelivery";
    public const string Card = "Card";

    public static bool IsValid(string method)
    {
        return method == CashOnDelivery || method == Card;
    }
}
```

#### `Domain/Constants/PaymentStatuses.cs`
```csharp
namespace Domain.Constants;

public static class PaymentStatuses
{
    public const string Unpaid = "Unpaid";
    public const string Paid = "Paid";
    public const string Refunded = "Refunded";

    public static bool IsValid(string status)
    {
        return status == Unpaid
            || status == Paid
            || status == Refunded;
    }
}
```

#### `Domain/Entities/Order.cs`
```csharp
using Domain.Constants;

namespace Domain.Entities;

public class Order
{
    public int Id { get; set; }
    public string OrderNumber { get; set; } = "";
    public int UserId { get; set; }
    public User? User { get; set; }
    public DateTime OrderDate { get; set; } = DateTime.UtcNow;
    public string Status { get; set; } = OrderStatus.Pending;
    public decimal TotalAmount { get; set; }
    public string ShippingAddress { get; set; } = "";
    public string? ContactPhone { get; set; }
    public string PaymentMethod { get; set; } = PaymentMethods.CashOnDelivery;
    public string PaymentStatus { get; set; } = PaymentStatuses.Unpaid;
    public string? PaymentReference { get; set; }
    public byte[] RowVersion { get; set; } = Array.Empty<byte>();
    public List<OrderItem> Items { get; set; } = new();
}
```

#### `Domain/Entities/OrderItem.cs`
```csharp
namespace Domain.Entities;

public class OrderItem
{
    public int Id { get; set; }
    public int OrderId { get; set; }
    public int ProductId { get; set; }
    public Product? Product { get; set; }
    public string ProductName { get; set; } = "";
    public decimal UnitPrice { get; set; }
    public int Quantity { get; set; }
    public decimal Subtotal { get; set; }
}
```

#### `Application/DTOs/CheckoutDto.cs`
```csharp
using System.ComponentModel.DataAnnotations;
using Domain.Constants;

namespace Application.DTOs;

public class CheckoutDto
{
    [StringLength(300)]
    public string? ShippingAddress { get; set; }

    public bool SaveAddress { get; set; }

    [StringLength(30)]
    public string? ContactPhone { get; set; }

    [StringLength(20)]
    public string PaymentMethod { get; set; } = PaymentMethods.CashOnDelivery;
}
```

#### `Application/DTOs/PayOrderDto.cs`
```csharp
using System.ComponentModel.DataAnnotations;

namespace Application.DTOs;

public class PayOrderDto
{
    [Required, StringLength(100)]
    public string CardHolderName { get; set; } = "";

    [Required, StringLength(25)]
    public string CardNumber { get; set; } = "";

    [Required, StringLength(7)]
    public string Expiry { get; set; } = "";

    [Required, StringLength(4, MinimumLength = 3)]
    public string Cvv { get; set; } = "";
}
```

#### `Application/DTOs/OrderItemDto.cs`
```csharp
namespace Application.DTOs;

public record OrderItemDto(int ProductId, string ProductName, decimal UnitPrice, int Quantity, decimal Subtotal);
```

#### `Application/DTOs/OrderDto.cs`
```csharp
using Domain.Entities;

namespace Application.DTOs;

public record OrderDto(
    int Id,
    string OrderNumber,
    DateTime OrderDate,
    string Status,
    decimal TotalAmount,
    string ShippingAddress,
    string? ContactPhone,
    string PaymentMethod,
    string PaymentStatus,
    string? PaymentReference,
    List<OrderItemDto> Items)
{
    public static OrderDto From(Order order)
    {
        List<OrderItemDto> items = order.Items
            .Select(i => new OrderItemDto(i.ProductId, i.ProductName, i.UnitPrice, i.Quantity, i.Subtotal))
            .ToList();

        return new OrderDto(
            order.Id,
            order.OrderNumber,
            order.OrderDate,
            order.Status,
            order.TotalAmount,
            order.ShippingAddress,
            order.ContactPhone,
            order.PaymentMethod,
            order.PaymentStatus,
            order.PaymentReference,
            items);
    }
}
```

#### `Application/DTOs/OrderSummaryDto.cs`
```csharp
using Domain.Entities;

namespace Application.DTOs;

public record OrderSummaryDto(
    int Id,
    string OrderNumber,
    DateTime OrderDate,
    string Status,
    decimal TotalAmount,
    int ItemCount,
    string PaymentMethod,
    string PaymentStatus)
{
    public static OrderSummaryDto From(Order order)
    {
        return new OrderSummaryDto(
            order.Id,
            order.OrderNumber,
            order.OrderDate,
            order.Status,
            order.TotalAmount,
            order.Items.Count,
            order.PaymentMethod,
            order.PaymentStatus);
    }
}
```

#### `Application/DTOs/UpdateOrderStatusDto.cs`
```csharp
using System.ComponentModel.DataAnnotations;

namespace Application.DTOs;

public class UpdateOrderStatusDto
{
    [Required]
    public string Status { get; set; } = "";
}
```

#### `Application/DTOs/AdminOrderSummaryDto.cs`
```csharp
using Domain.Entities;

namespace Application.DTOs;

public record AdminOrderSummaryDto(
    int Id,
    string OrderNumber,
    DateTime OrderDate,
    string Status,
    decimal TotalAmount,
    int ItemCount,
    string PaymentMethod,
    string PaymentStatus,
    string CustomerName,
    string CustomerEmail,
    string? CustomerPhone)
{
    public static AdminOrderSummaryDto From(Order order)
    {
        return new AdminOrderSummaryDto(
            order.Id,
            order.OrderNumber,
            order.OrderDate,
            order.Status,
            order.TotalAmount,
            order.Items.Count,
            order.PaymentMethod,
            order.PaymentStatus,
            order.User?.FullName ?? "",
            order.User?.Email ?? "",
            order.User?.Phone);
    }
}
```

#### `Application/DTOs/AdminOrderDto.cs`
```csharp
using Domain.Entities;

namespace Application.DTOs;

public record AdminOrderDto(
    int Id,
    string OrderNumber,
    DateTime OrderDate,
    string Status,
    decimal TotalAmount,
    string ShippingAddress,
    string? ContactPhone,
    string PaymentMethod,
    string PaymentStatus,
    string? PaymentReference,
    string CustomerName,
    string CustomerEmail,
    string? CustomerPhone,
    List<OrderItemDto> Items)
{
    public static AdminOrderDto From(Order order)
    {
        List<OrderItemDto> items = order.Items
            .Select(i => new OrderItemDto(i.ProductId, i.ProductName, i.UnitPrice, i.Quantity, i.Subtotal))
            .ToList();

        return new AdminOrderDto(
            order.Id,
            order.OrderNumber,
            order.OrderDate,
            order.Status,
            order.TotalAmount,
            order.ShippingAddress,
            order.ContactPhone,
            order.PaymentMethod,
            order.PaymentStatus,
            order.PaymentReference,
            order.User?.FullName ?? "",
            order.User?.Email ?? "",
            order.User?.Phone,
            items);
    }
}
```

#### `Application/Interfaces/IPaymentService.cs`
```csharp
using Application.DTOs;

namespace Application.Interfaces;

public record PaymentResult(bool Succeeded, string? Reference, string? ErrorMessage);

public interface IPaymentService
{
    Task<PaymentResult> ChargeAsync(decimal amount, PayOrderDto card);
    Task<PaymentResult> RefundAsync(string? paymentReference, decimal amount);
}
```

#### `Application/Interfaces/IOrderRepository.cs`
```csharp
using Application.DTOs;
using Domain.Entities;

namespace Application.Interfaces;

public interface IOrderRepository
{
    Task<List<Order>> GetByUserAsync(int userId);
    Task<Order?> GetByIdForUserAsync(int id, int userId);
    Task<Order?> GetByIdForUserTrackedAsync(int id, int userId);
    Task<Order?> GetByIdForUserWithProductsAsync(int id, int userId);
    Task<PagedResult<Order>> GetAllPageAsync(string? status, int page, int pageSize);
    Task<Order?> GetByIdForAdminAsync(int id);
    Task<Order?> GetByIdForAdminWithProductsAsync(int id);
    Task PlaceOrderAsync(Order order, List<CartItem> cartLines);
    Task CancelOrderAsync(Order order);
    Task SaveChangesAsync();
}
```

#### `Infrastructure/Payments/FakePaymentService.cs`
```csharp
using Application.DTOs;
using Application.Interfaces;

namespace Infrastructure.Payments;

public class FakePaymentService : IPaymentService
{
    public Task<PaymentResult> ChargeAsync(decimal amount, PayOrderDto card)
    {
        if (amount <= 0)
            return Task.FromResult(new PaymentResult(false, null, "Order amount must be greater than zero."));

        if (string.IsNullOrWhiteSpace(card.CardHolderName))
            return Task.FromResult(new PaymentResult(false, null, "Enter the name on the card."));

        string digits = new string(card.CardNumber.Where(c => c != ' ' && c != '-').ToArray());
        if (digits.Length < 13 || digits.Length > 19 || !digits.All(char.IsDigit))
            return Task.FromResult(new PaymentResult(false, null, "Enter a valid card number (13 to 19 digits)."));

        if (!IsExpiryValid(card.Expiry))
            return Task.FromResult(new PaymentResult(false, null, "Enter a valid, unexpired date in MM/YY format."));

        string cvv = card.Cvv.Trim();
        if ((cvv.Length != 3 && cvv.Length != 4) || !cvv.All(char.IsDigit))
            return Task.FromResult(new PaymentResult(false, null, "Enter a valid 3 or 4 digit CVV."));

        if (digits.EndsWith("0000"))
            return Task.FromResult(new PaymentResult(false, null, "Card was declined. Please try another card."));

        string code = Guid.NewGuid().ToString("N").Substring(0, 8).ToUpperInvariant();
        string reference = $"FAKE-{code}";

        return Task.FromResult(new PaymentResult(true, reference, null));
    }

    public Task<PaymentResult> RefundAsync(string? paymentReference, decimal amount)
    {
        return Task.FromResult(new PaymentResult(true, paymentReference, null));
    }

    private static bool IsExpiryValid(string expiry)
    {
        string[] parts = expiry.Replace(" ", "").Split('/');
        if (parts.Length != 2)
            return false;

        if (!int.TryParse(parts[0], out int month) || month < 1 || month > 12)
            return false;

        if (parts[1].Length != 2 && parts[1].Length != 4)
            return false;

        if (!int.TryParse(parts[1], out int year))
            return false;

        if (parts[1].Length == 2)
            year += 2000;

        DateTime now = DateTime.UtcNow;
        return year > now.Year || (year == now.Year && month >= now.Month);
    }
}
```

#### `Application/Services/OrderService.cs`
```csharp
using Application.DTOs;
using Application.Interfaces;
using Domain.Constants;
using Domain.Entities;

namespace Application.Services;

public class OrderService
{
    private readonly IOrderRepository _orderRepository;
    private readonly ICartRepository _cartRepository;
    private readonly IUserRepository _userRepository;
    private readonly ValidationService _validationService;
    private readonly IPaymentService _paymentService;

    public OrderService(
        IOrderRepository orderRepository,
        ICartRepository cartRepository,
        IUserRepository userRepository,
        ValidationService validationService,
        IPaymentService paymentService)
    {
        _orderRepository = orderRepository;
        _cartRepository = cartRepository;
        _userRepository = userRepository;
        _validationService = validationService;
        _paymentService = paymentService;
    }

    public async Task<OrderDto> CheckoutAsync(int userId, CheckoutDto input)
    {
        List<CartItem> cartLines = await _cartRepository.GetByUserAsync(userId);

        if (cartLines.Count == 0)
            throw new ArgumentException("Your cart is empty.");

        string paymentMethod = string.IsNullOrWhiteSpace(input.PaymentMethod)
            ? PaymentMethods.CashOnDelivery
            : input.PaymentMethod.Trim();

        if (!PaymentMethods.IsValid(paymentMethod))
            throw new ArgumentException("Payment method must be CashOnDelivery or Card.");

        User? user = null;
        if (string.IsNullOrWhiteSpace(input.ShippingAddress)
            || string.IsNullOrWhiteSpace(input.ContactPhone)
            || input.SaveAddress)
        {
            user = await _userRepository.GetByIdAsync(userId);
        }

        string shippingAddress = string.IsNullOrWhiteSpace(input.ShippingAddress)
            ? (user?.Address ?? "").Trim()
            : input.ShippingAddress.Trim();

        if (string.IsNullOrWhiteSpace(shippingAddress))
            throw new ArgumentException("Please enter a shipping address or save one in your profile.");

        if (shippingAddress.Length < 5 || shippingAddress.Length > 300)
            throw new ArgumentException("Shipping address must be between 5 and 300 characters.");

        string? contactPhone = string.IsNullOrWhiteSpace(input.ContactPhone)
            ? user?.Phone
            : _validationService.CleanPhone(input.ContactPhone);

        foreach (CartItem line in cartLines)
        {
            Product product = line.Product!;

            if (!product.IsActive)
                throw new ArgumentException($"{product.Name} is no longer available. Remove it from your cart.");

            if (line.Quantity > product.Stock)
                throw new ArgumentException($"Only {product.Stock} in stock for {product.Name}.");
        }

        Order order = new Order
        {
            OrderNumber = CreateOrderNumber(),
            UserId = userId,
            ShippingAddress = shippingAddress,
            ContactPhone = contactPhone,
            Status = OrderStatus.Pending,
            PaymentMethod = paymentMethod,
            PaymentStatus = PaymentStatuses.Unpaid
        };

        foreach (CartItem line in cartLines)
        {
            Product product = line.Product!;
            decimal unitPrice = ProductPricing.GetEffectivePrice(product.Price, product.DiscountPrice);

            order.Items.Add(new OrderItem
            {
                ProductId = product.Id,
                ProductName = product.Name,
                UnitPrice = unitPrice,
                Quantity = line.Quantity,
                Subtotal = unitPrice * line.Quantity
            });

            product.Stock -= line.Quantity;
        }

        order.TotalAmount = order.Items.Sum(i => i.Subtotal);

        if (input.SaveAddress && user != null)
        {
            user.Address = shippingAddress;
        }

        await _orderRepository.PlaceOrderAsync(order, cartLines);
        return OrderDto.From(order);
    }

    public async Task<OrderDto?> PayAsync(int userId, int orderId, PayOrderDto input)
    {
        Order? order = await _orderRepository.GetByIdForUserTrackedAsync(orderId, userId);
        if (order == null)
            return null;

        if (order.Status == OrderStatus.Cancelled)
            throw new InvalidOperationException("Cancelled orders cannot be paid.");

        if (order.PaymentMethod != PaymentMethods.Card)
            throw new InvalidOperationException("Only card orders can be paid by card.");

        if (order.PaymentStatus == PaymentStatuses.Paid)
            throw new InvalidOperationException("This order has already been paid.");

        if (order.PaymentStatus == PaymentStatuses.Refunded)
            throw new InvalidOperationException("Refunded orders cannot be paid.");

        PaymentResult result = await _paymentService.ChargeAsync(order.TotalAmount, input);
        if (!result.Succeeded)
            throw new ArgumentException(result.ErrorMessage ?? "Payment failed. Please try again.");

        order.PaymentStatus = PaymentStatuses.Paid;
        order.PaymentReference = result.Reference;

        await _orderRepository.SaveChangesAsync();
        return OrderDto.From(order);
    }

    public async Task<List<OrderSummaryDto>> GetMyOrdersAsync(int userId)
    {
        List<Order> orders = await _orderRepository.GetByUserAsync(userId);
        return orders.Select(OrderSummaryDto.From).ToList();
    }

    public async Task<OrderDto?> GetByIdAsync(int userId, int orderId)
    {
        Order? order = await _orderRepository.GetByIdForUserAsync(orderId, userId);
        if (order == null)
            return null;

        return OrderDto.From(order);
    }

    public async Task<OrderDto?> CancelAsync(int userId, int orderId)
    {
        Order? order = await _orderRepository.GetByIdForUserWithProductsAsync(orderId, userId);
        if (order == null)
            return null;

        await CancelLoadedOrderAsync(order);
        return OrderDto.From(order);
    }

    public async Task<AdminOrderDto?> CancelForAdminAsync(int orderId)
    {
        Order? order = await _orderRepository.GetByIdForAdminWithProductsAsync(orderId);
        if (order == null)
            return null;

        await CancelLoadedOrderAsync(order);
        return AdminOrderDto.From(order);
    }

    private async Task CancelLoadedOrderAsync(Order order)
    {
        if (order.Status == OrderStatus.Cancelled)
            throw new InvalidOperationException("This order is already cancelled.");

        if (order.Status != OrderStatus.Pending)
            throw new InvalidOperationException("Only pending orders can be cancelled.");

        order.Status = OrderStatus.Cancelled;

        foreach (OrderItem item in order.Items)
        {
            if (item.Product != null)
                item.Product.Stock += item.Quantity;
        }

        if (order.PaymentStatus == PaymentStatuses.Paid)
        {
            PaymentResult refund = await _paymentService.RefundAsync(order.PaymentReference, order.TotalAmount);
            if (!refund.Succeeded)
                throw new InvalidOperationException(refund.ErrorMessage ?? "Refund could not be processed. Please try again.");

            order.PaymentStatus = PaymentStatuses.Refunded;
        }

        await _orderRepository.CancelOrderAsync(order);
    }

    public async Task<PagedResult<AdminOrderSummaryDto>> GetAllForAdminAsync(string? status, int page, int pageSize)
    {
        string? cleanStatus = null;

        if (!string.IsNullOrWhiteSpace(status))
        {
            cleanStatus = status.Trim();
            if (!OrderStatus.IsValid(cleanStatus))
                throw new ArgumentException("Status must be Pending, Shipped, Delivered, or Cancelled.");
        }

        page = Math.Max(page, 1);
        pageSize = Math.Clamp(pageSize, 1, 50);

        PagedResult<Order> result = await _orderRepository.GetAllPageAsync(cleanStatus, page, pageSize);
        List<AdminOrderSummaryDto> items = result.Items.Select(AdminOrderSummaryDto.From).ToList();

        return new PagedResult<AdminOrderSummaryDto>(items, result.Total, result.Page, result.PageSize);
    }

    public async Task<AdminOrderDto?> GetByIdForAdminAsync(int orderId)
    {
        Order? order = await _orderRepository.GetByIdForAdminAsync(orderId);
        if (order == null)
            return null;

        return AdminOrderDto.From(order);
    }

    public async Task<AdminOrderDto?> UpdateStatusAsync(int orderId, string status)
    {
        string nextStatus = status.Trim();

        if (!OrderStatus.IsValid(nextStatus))
            throw new ArgumentException("Status must be Pending, Shipped, Delivered, or Cancelled.");

        Order? order = await _orderRepository.GetByIdForAdminAsync(orderId);
        if (order == null)
            return null;

        if (!OrderStatus.CanAdvance(order.Status, nextStatus))
            throw new InvalidOperationException($"Cannot change order status from {order.Status} to {nextStatus}.");

        if (nextStatus == OrderStatus.Shipped
            && order.PaymentMethod == PaymentMethods.Card
            && order.PaymentStatus != PaymentStatuses.Paid)
        {
            throw new InvalidOperationException("Cannot ship a card order until payment is completed.");
        }

        order.Status = nextStatus;

        if (nextStatus == OrderStatus.Delivered
            && order.PaymentMethod == PaymentMethods.CashOnDelivery
            && order.PaymentStatus == PaymentStatuses.Unpaid)
        {
            order.PaymentStatus = PaymentStatuses.Paid;
        }

        await _orderRepository.SaveChangesAsync();
        return AdminOrderDto.From(order);
    }

    private static string CreateOrderNumber()
    {
        string datePart = DateTime.UtcNow.ToString("yyyyMMdd");
        string randomPart = Guid.NewGuid().ToString("N").Substring(0, 6).ToUpperInvariant();
        return $"ORD-{datePart}-{randomPart}";
    }
}
```

#### `Infrastructure/Repositories/OrderRepository.cs`
```csharp
using Application.DTOs;
using Application.Interfaces;
using Domain.Entities;
using Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace Infrastructure.Repositories;

public class OrderRepository : IOrderRepository
{
    private readonly AppDbContext _context;

    public OrderRepository(AppDbContext context)
    {
        _context = context;
    }

    public async Task<List<Order>> GetByUserAsync(int userId)
    {
        return await _context.Orders
            .AsNoTracking()
            .Include(o => o.Items)
            .Where(o => o.UserId == userId)
            .OrderByDescending(o => o.OrderDate)
            .ToListAsync();
    }

    public async Task<Order?> GetByIdForUserAsync(int id, int userId)
    {
        return await _context.Orders
            .AsNoTracking()
            .Include(o => o.Items)
            .FirstOrDefaultAsync(o => o.Id == id && o.UserId == userId);
    }

    public async Task<Order?> GetByIdForUserTrackedAsync(int id, int userId)
    {
        return await _context.Orders
            .Include(o => o.Items)
            .FirstOrDefaultAsync(o => o.Id == id && o.UserId == userId);
    }

    public async Task<Order?> GetByIdForUserWithProductsAsync(int id, int userId)
    {
        return await _context.Orders
            .Include(o => o.Items)
                .ThenInclude(i => i.Product)
            .FirstOrDefaultAsync(o => o.Id == id && o.UserId == userId);
    }

    public async Task<PagedResult<Order>> GetAllPageAsync(string? status, int page, int pageSize)
    {
        IQueryable<Order> query = _context.Orders
            .AsNoTracking()
            .Include(o => o.User)
            .Include(o => o.Items);

        if (!string.IsNullOrWhiteSpace(status))
        {
            query = query.Where(o => o.Status == status);
        }

        int total = await query.CountAsync();

        List<Order> items = await query
            .OrderByDescending(o => o.OrderDate)
            .ThenByDescending(o => o.Id)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync();

        return new PagedResult<Order>(items, total, page, pageSize);
    }

    public async Task<Order?> GetByIdForAdminAsync(int id)
    {
        return await _context.Orders
            .Include(o => o.User)
            .Include(o => o.Items)
            .FirstOrDefaultAsync(o => o.Id == id);
    }

    public async Task<Order?> GetByIdForAdminWithProductsAsync(int id)
    {
        return await _context.Orders
            .Include(o => o.User)
            .Include(o => o.Items)
                .ThenInclude(i => i.Product)
            .FirstOrDefaultAsync(o => o.Id == id);
    }

    public async Task PlaceOrderAsync(Order order, List<CartItem> cartLines)
    {
        await using var transaction = await _context.Database.BeginTransactionAsync();

        try
        {
            _context.Orders.Add(order);
            _context.CartItems.RemoveRange(cartLines);

            await _context.SaveChangesAsync();
            await transaction.CommitAsync();
        }
        catch (DbUpdateConcurrencyException)
        {
            throw new InvalidOperationException("Stock changed while placing your order. Please try again.");
        }
    }

    public async Task CancelOrderAsync(Order order)
    {
        await using var transaction = await _context.Database.BeginTransactionAsync();

        try
        {
            await _context.SaveChangesAsync();
            await transaction.CommitAsync();
        }
        catch (DbUpdateConcurrencyException)
        {
            throw new InvalidOperationException("This order or its stock changed while cancelling. Please reload and try again.");
        }
    }

    public async Task SaveChangesAsync()
    {
        try
        {
            await _context.SaveChangesAsync();
        }
        catch (DbUpdateConcurrencyException)
        {
            throw new InvalidOperationException("This order was updated by someone else. Please reload and try again.");
        }
    }
}
```

#### `IbnSina/Controllers/OrdersController.cs`
```csharp
using Application.DTOs;
using Application.Services;
using IbnSina.Extensions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace IbnSina.Controllers;

[Authorize]
[ApiController]
[Route("api/[controller]")]
public class OrdersController : ControllerBase
{
    private readonly OrderService _orderService;

    public OrdersController(OrderService orderService)
    {
        _orderService = orderService;
    }

    [HttpPost]
    [ProducesResponseType(typeof(OrderDto), StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<OrderDto>> Checkout(CheckoutDto input)
    {
        try
        {
            var order = await _orderService.CheckoutAsync(User.GetUserId(), input);
            return CreatedAtAction(nameof(GetById), new { id = order.Id }, order);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
        catch (InvalidOperationException ex)
        {
            return Conflict(new { message = ex.Message });
        }
    }

    [HttpPost("{id}/pay")]
    [ProducesResponseType(typeof(OrderDto), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<OrderDto>> Pay(int id, PayOrderDto input)
    {
        try
        {
            var order = await _orderService.PayAsync(User.GetUserId(), id, input);

            if (order == null)
                return NotFound(new { message = "Order not found." });

            return Ok(order);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
        catch (InvalidOperationException ex)
        {
            return Conflict(new { message = ex.Message });
        }
    }

    [HttpGet]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<List<OrderSummaryDto>>> GetMine()
    {
        var orders = await _orderService.GetMyOrdersAsync(User.GetUserId());
        return Ok(orders);
    }

    [HttpGet("{id}")]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<OrderDto>> GetById(int id)
    {
        var order = await _orderService.GetByIdAsync(User.GetUserId(), id);

        if (order == null)
            return NotFound(new { message = "Order not found." });

        return Ok(order);
    }

    [HttpPost("{id}/cancel")]
    [ProducesResponseType(typeof(OrderDto), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<OrderDto>> Cancel(int id)
    {
        try
        {
            var order = await _orderService.CancelAsync(User.GetUserId(), id);

            if (order == null)
                return NotFound(new { message = "Order not found." });

            return Ok(order);
        }
        catch (InvalidOperationException ex)
        {
            return Conflict(new { message = ex.Message });
        }
    }
}
```

#### `IbnSina/Controllers/AdminOrdersController.cs`
```csharp
using Application.DTOs;
using Application.Services;
using Domain.Constants;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace IbnSina.Controllers;

[ApiController]
[Route("api/admin/orders")]
[Authorize(Roles = Roles.Admin)]
public class AdminOrdersController : ControllerBase
{
    private readonly OrderService _orderService;

    public AdminOrdersController(OrderService orderService)
    {
        _orderService = orderService;
    }

    [HttpGet]
    [ProducesResponseType(typeof(PagedResult<AdminOrderSummaryDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<PagedResult<AdminOrderSummaryDto>>> GetAll(
        string? status, int page = 1, int pageSize = 20)
    {
        try
        {
            var result = await _orderService.GetAllForAdminAsync(status, page, pageSize);
            return Ok(result);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpGet("{id}")]
    [ProducesResponseType(typeof(AdminOrderDto), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<AdminOrderDto>> GetById(int id)
    {
        var order = await _orderService.GetByIdForAdminAsync(id);

        if (order == null)
            return NotFound(new { message = "Order not found." });

        return Ok(order);
    }

    [HttpPut("{id}/status")]
    [ProducesResponseType(typeof(AdminOrderDto), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<AdminOrderDto>> UpdateStatus(int id, UpdateOrderStatusDto input)
    {
        try
        {
            var updated = await _orderService.UpdateStatusAsync(id, input.Status);

            if (updated == null)
                return NotFound(new { message = "Order not found." });

            return Ok(updated);
        }
        catch (ArgumentException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
        catch (InvalidOperationException ex)
        {
            return Conflict(new { message = ex.Message });
        }
    }

    [HttpPost("{id}/cancel")]
    [ProducesResponseType(typeof(AdminOrderDto), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<AdminOrderDto>> Cancel(int id)
    {
        try
        {
            var cancelled = await _orderService.CancelForAdminAsync(id);

            if (cancelled == null)
                return NotFound(new { message = "Order not found." });

            return Ok(cancelled);
        }
        catch (InvalidOperationException ex)
        {
            return Conflict(new { message = ex.Message });
        }
    }
}
```

---

## 16. Phase 2: the IbnSina Pharma Android app (Flutter plan) & Design System

- **Owner's source of truth:** `docs/PLAN.md` (Android portrait, English UI, EGP currency, individual customers, `provider` + `dio` + `flutter_secure_storage` + `shared_preferences` + `google_fonts` + `intl` + `image_picker`).
- **Visual reference:** `docs/design_system.html` (v4 — semantic colors, Nunito scale, radii 28/20/999, `ambientStrong` and `ambientSoft` washes) and `docs/auth_keyboard_preview.html` (unified keyboard-aware Auth screen).
- **Applied Flutter rules:**
  - Fade only the image tile + `+` button on out-of-stock cards (keep text/badge at full opacity for WCAG contrast).
  - Keep `AppColors.accent` (`#0083bf`) for icons/progress only; use `AppColors.primary` (`#00518a`) for text links.
  - Handle both `!item.isAvailable` and `item.quantity > item.stock` in Cart UI.
  - Frosted Liquid Glass only on floating chrome (`AppBottomNav`, pinned Home search bar, Product Details floating back button + sticky bottom bar, Checkout/FakeCard/Admin form sticky bottom bars). Unified Auth screen uses a solid white rounded sheet over a collapsible `AppGradients.primary` header.

---

## 17. Backend Batch 1 (B1.1–B1.9) **(DONE)**

All Batch 1 steps (B1.1–B1.9) are complete.
- **SQL scripts applied in order:** `IbnSinaDatabase.sql` → `IbnSinaUsersAndCart.sql` → `IbnSinaOrders.sql` → `IbnSinaBatch1.sql` → `IbnSinaBatch2.sql` → `IbnSinaBanners.sql`.
- **`IbnSinaDemoData.sql`:** Written and reviewed (25 non-prescription products, 6 categories, no Antibiotics), **deliberately not run yet** (planned for Milestone F5).
- **Postman:** 36-request collection imported and run green on 14 Dec.

---

## 18. Supervisor Review Refinements (20 December 2026) **(DONE)**

Completed and verified in Swagger: clean JWT claims (`sub`, `email`, `name`, `role`, `jti`), `ValidationService`, Swagger auto-authorize, `PUT /api/admin/products/{id}/stock`, `POST /api/Orders/{id}/cancel`, `AdminOrdersController`, and Checkout `SaveAddress` + profile-address fallback.

---

## 19. Backend Batch 2 (Payments, Discounts & Concurrency) + Flutter F1–F3a (21 December 2026) **(DONE)**

### 19.1 Backend Batch 2 (`IbnSinaSolution`) — Verified in Swagger & Pushed to `origin/master`

| Area | Changes |
|---|---|
| **SQL (`IbnSinaBatch2.sql`)** | Added `Orders.ContactPhone`, `PaymentMethod`, `PaymentStatus`, `PaymentReference`, `RowVersion` (with CHECK constraints) and `Products.DiscountPrice` (with CHECK `> 0 AND < Price`). |
| **Domain** | Added `PaymentMethods.cs`, `PaymentStatuses.cs`; updated `Order.cs` and `Product.cs`. |
| **Discounts** | Added `ProductPricing.cs`; updated Product & Cart DTOs/Services (`price`, `originalPrice`, `discountPercent`, `originalUnitPrice`, `totalSavings`); `OrderService.CheckoutAsync` snapshots discounted `unitPrice`. |
| **Payments & Concurrency** | Added `PayOrderDto.cs`, `IPaymentService.cs`, `Infrastructure/Payments/FakePaymentService.cs`; added `POST /api/Orders/{id}/pay`; cancel auto-refunds paid orders (`Refunded`); admin blocked from shipping unpaid card orders (`409`); COD auto-marks `Paid` on `Delivered`; `OrderRepository.SaveChangesAsync` catches `DbUpdateConcurrencyException` (`409`). |

### 19.2 Flutter App (`ibnsina_app`) — Completed F1–F3a + Part A

- **Architecture:** Pragmatic MVVM with `Provider` (`screens/`, `widgets/`, `providers/`, `services/`, `models/`, `core/`). Separate Git repo from `IbnSinaSolution`. Connects to local backend via `adb reverse tcp:5055 tcp:5055`.
- **F1 (Done):** Theme tokens, `ApiClient` (single-flight rotating refresh), `TokenStorage`, `AppBackground`, bounce scroll.
- **F2 (Done):** Onboarding, Login (dual-mode), Register, Splash, session restore/offline recovery, `CustomerShell`, `AdminShell`.
- **F3a + Part A (Done):** Home (logo row, transparent-header pinned Frosted Liquid Glass search bar, banner, categories, 2-column infinite-scroll grid, skeletons), Product Details (`Hero`, frosted back button & sticky bar), Cart tab + `CartProvider`, floating Frosted Liquid Glass capsule `AppBottomNav` with sliding active pill & haptics, `PopScope` swipe-back to Home, redesigned `AppEmptyState` with quick-jump category chips, custom adaptive app icon, and Android 12+ native splash (`#F3F3F3`).

---

## 20. Backend Batch 3 (Admin Products, Cancel & Dashboard Summary) + Flutter F3b (22 December 2026) **(DONE)**

### 20.1 Backend Batch 3 (`IbnSinaSolution`) — Verified in Swagger & Pushed to `origin/master`

Zero SQL schema changes required.

| Area | Changes |
|---|---|
| **Admin Products** | Added `AdminProductDto.cs` (includes `Description` and `IsActive`), `UpdateVisibilityDto.cs`; added `GetAdminPageAsync` (searchable, filterable by `isActive`, paged) & `GetLowStockAsync` (active items `<= LowStockThreshold`, sorted lowest stock first) to `IProductRepository` / `ProductRepository`; added `GetAllForAdminAsync`, `GetLowStockAsync`, `UpdateVisibilityAsync` to `ProductService`; fixed `ProductService.UpdateAsync` to use `GetByIdAsync` so hidden products can be edited; exposed `GET /api/admin/products`, `GET /api/admin/products/low-stock`, and `PUT /api/admin/products/{id}/visibility` on `AdminProductsController`. |
| **Admin Cancel Order** | Added `GetByIdForAdminWithProductsAsync` to `IOrderRepository` / `OrderRepository`; extracted shared `CancelLoadedOrderAsync` in `OrderService` and added `CancelForAdminAsync`; exposed `POST /api/admin/orders/{id}/cancel` on `AdminOrdersController` (restores stock atomically, sets `Refunded` if `Paid`, returns `409` on repeat/non-pending/concurrency). |
| **Admin Dashboard Summary** | Added `AdminSummaryDto.cs` (`OrderStatusCountsDto` + `AdminSummaryDto`), `IAdminSummaryRepository.cs`, `AdminSummaryRepository.cs`, `AdminSummaryService.cs`, and `AdminSummaryController.cs` (`GET /api/admin/summary`); registered both in `Program.cs`. Returns `pendingOrders`, `lowStockCount` (1..threshold), `outOfStockCount` (0), `totalSales` (`Delivered` orders only), `customerCount` (`Roles.User`), `ordersByStatus`, and `recentOrders` (last 5). |

### 20.2 Flutter App (`ibnsina_app`) — Completed Milestone F3b + UX Polish

- **Discount UI:** Extended `Product` and `Cart` models (`originalPrice`, `discountPercent`, `originalUnitPrice`, `totalSavings`); added `DiscountBadge` (`-XX%` in `AppColors.danger`); updated `ProductCard` (stacked crossed-out original price above red sale price), `ProductDetailScreen`, and `CartTab` (crossed-out line total + `"You save EGP XX.XX"` pill).
- **Checkout & Fake Card Payment:** Added `CheckoutScreen` (prefilled address/phone, `saveAddress` + `AuthProvider.reloadProfile()`, Cash/Card radio, double-tap guard, switches `CustomerShell` to the **Orders** tab on order creation), `FakeCardScreen` (top-aligned card form with chained `FocusNode`s, demo note below form, sticky frosted bottom bar with Amount due + Pay button, live Visa/Mastercard `CardBrandBadge`, never stores/logs card data), and `input_formatters.dart` (16-digit card cap, `MM/YY` expiry cap, 11-digit phone cap across Checkout, Edit Profile, and Register).
- **Orders & Profile:** Added `order.dart`, `OrderService`, `OrdersProvider`, `StatusChip`, `OrdersTab`, `OrderDetailScreen` (**Pay now**, **Cancel order** with refund/409 handling, resilient per-item **Order again**), `ProfileTab`, and `EditProfileScreen`. Verified on Samsung Galaxy S24 Ultra.

---

## 21. Flutter F4, Keyboard-Aware Auth, Step 1 (Admin Image Uploads) & Step 2 (Admin-Managed Home Banners) (22–27 December 2026) **(DONE — LATEST)**

### 21.1 Flutter Milestone F4 + Admin Categories + Keyboard-Aware Auth
- **Admin Suite (`AdminShell`):** Complete 4-tab floating Frosted Liquid Glass bottom nav (**Dashboard**, **Orders**, **Products**, **Users**) with **Switch to shopping** / **Back to admin**, Dashboard KPIs & quick actions (**Low stock**, **Home banners**), Orders filter/detail/status/cancel, Products search/filter/add/edit (including optional discount price & hidden products)/stock/visibility, **Categories** CRUD (`AdminCategoriesScreen`, surfacing `409 Conflict`), and Users role management (blocking self-demotion).
- **Pagination Race Guard:** Added `_requestGen` tracking so rapid filter/search changes discard stale out-of-order responses.
- **Unified Keyboard-Aware Auth (`login_screen.dart`):**
  - `_CollapsibleAuthHeader` detects `MediaQuery.viewInsetsOf(context).bottom > 0` and animates smoothly (`250ms`, `Curves.easeOutCubic`): expanded stacked `76x76` `AppLogoTile` + **"IbnSina Pharma"** + subtitle morphs into a compact `64px` single centered horizontal row (`[34px logo] IbnSina Pharma`) vertically aligned on the back-button centerline with symmetric clearance.
  - `_PinnedCtaBar` keeps **Sign In** / **Create account** pinned cleanly flush above the keyboard while the scrollable form (including all 4 Sign Up fields and **"Skip and browse products"**) scrolls behind it.
  - Verified smooth 120Hz animation on S24 Ultra via `flutter run --profile`.

### 21.2 Step 1A/1B — Shared Admin Image Upload (`POST /api/admin/uploads`)
- **Backend (Step 1A):** Added `UploadResponseDto.cs`, `IFileStorageService.cs`, `Infrastructure/Storage/LocalFileStorageService.cs` (allowlisted `products`/`banners` folders, 5 MB limit, `.jpg`/`.jpeg`/`.png`/`.webp` extension + magic-byte header check, random `Guid` filenames), and `AdminUploadsController.cs` (`[Authorize(Roles = Roles.Admin)]`, `[Consumes("multipart/form-data")]`, `[RequestSizeLimit(6 MB)]`, `201 Created` returning `{ "url": "/images/<folder>/<guid>.<ext>" }`).
- **Flutter (Step 1B):**
  - Added `image_picker` (`^1.2.4`) — uses Android 13+ system Photo Picker with zero extra `AndroidManifest.xml` storage permissions.
  - Updated `ApiClient` so `FormData` clears inherited `application/json` `Content-Type` and rebuilds fresh unfinalized `FormData` via `ApiClient.formDataBuilderKey` (with `.clone()` fallback) on `401` token-refresh retries.
  - Added explicit `413 Payload Too Large` handling in `ApiException`.
  - Created reusable `AdminImagePicker` widget (`lib/widgets/admin_image_picker.dart`) with live resolved preview, optional `previewAspectRatio`, Gallery & Camera buttons (`maxWidth: 1200, imageQuality: 85`), upload loading overlay, inline error preserving any previous valid image, Remove action, and collapsible **"Or enter image URL"** manual fallback.
  - Integrated `AdminImagePicker(folder: 'products')` into `AdminProductFormScreen`, disabling sticky **Save** during active uploads.

### 21.3 Step 2A/2B — Admin-Managed Home Banners (`Banners` Table + Live Carousel)
- **Backend (Step 2A):** Ran `IbnSinaBanners.sql` (`Banners` table with `ActionType` CHECK `None`/`Category`/`Product` and `SortOrder >= 0`). Added `BannerActionTypes`, `Banner`, `BannerDto`, `BannerInputDto`, `IBannerRepository`, `BannerRepository`, `BannerService` (validating `ImageUrl`, `ActionType`, and `Category`/`Product` target existence), `BannersController` (`GET /api/Banners`), and `AdminBannersController` (`GET`, `GET /{id}`, `POST`, `PUT /{id}`, `PUT /{id}/visibility`, `DELETE /{id}`).
- **Flutter (Step 2B):**
  - Created `PromoBanner` (`lib/models/promo_banner.dart`), added `ProductService.getActiveBanners()`, and added Admin banner CRUD methods to `AdminService`.
  - Upgraded `HomeTab` to load live banners from `GET /api/Banners` (reloading on pull-to-refresh), collapsing cleanly when empty, on error, or while typing in search. Auto-advances when `banners.length > 1`, renders high-contrast white text over a dark bottom scrim, filters Home on `Category` tap, opens `ProductDetailScreen` on `Product` tap (catching `404` with a clean SnackBar if hidden), and keeps `None` display-only.
  - Created `AdminBannersScreen` and `AdminBannerFormScreen` (reusing `AdminImagePicker(folder: 'banners', previewAspectRatio: 2.0)`, Title, Subtitle, Sort order `0–1000`, `None`/`Category`/`Product` tap action selector with live category & active-product dropdowns, and Visible switch), wired to a **Home banners** quick-action card on `AdminDashboardTab`.
  - **Verification:** `flutter analyze`: 0 issues; `flutter test`: **30/30 passed**; zero hardcoded `Colors.*`; verified end-to-end on Samsung Galaxy S24 Ultra.

### 21.4 Complete current endpoint reference

| Method & Route | Auth | Purpose |
|---|---|---|
| `POST /api/Auth/register` | Public | Register (`fullName`, `email`, `password` [RegEx], optional `phone`) |
| `POST /api/Auth/login` | Public | Login → `{ token, expiresAt, refreshToken, user }` |
| `POST /api/Auth/refresh` | Public | Rotate refresh token → new pair |
| `GET /api/Auth/me` | Bearer | Current user profile (`phone`, `address`, UTC `createdAt`) |
| `PUT /api/Auth/me` | Bearer | Update `fullName`, `phone`, `address` |
| `POST /api/Auth/logout` | Bearer | Revoke refresh token |
| `GET /api/Users` | Admin | List all users |
| `PUT /api/Users/{id}/role` | Admin | Change another user's role (`User`/`Admin`) |
| `GET /api/Categories` / `/{id}` | Public | List / get category |
| `POST`/`PUT`/`DELETE /api/Categories` | Admin | Create / update / delete category (409 if has products) |
| `GET /api/Products` / `/{id}` | Public | Paged active products (`price`, `originalPrice`, `discountPercent`, `stockStatus`) / detail |
| `POST`/`PUT`/`DELETE /api/Products` | Admin | Create / update (incl. optional `discountPrice`, works on hidden products too, no stock) / soft-delete product |
| `GET /api/Banners` | Public | Active home promo banners sorted by `sortOrder`, `id` |
| `GET /api/admin/banners` / `/{id}` | Admin | List all banners (active + hidden) / get banner detail |
| `POST`/`PUT`/`DELETE /api/admin/banners` | Admin | Create / update / delete promo banner |
| `PUT /api/admin/banners/{id}/visibility` | Admin | Show or hide promo banner (`{ "isActive": true/false }`) |
| `POST /api/admin/uploads?folder=products\|banners` | Admin | Upload JPG/PNG/WebP image (max 5 MB, magic-byte checked) → `{ "url": "/images/..." }` |
| `GET /api/admin/products` | Admin | Paged all products (active + hidden; `?search=&categoryId=&isActive=&page=&pageSize=`) |
| `GET /api/admin/products/low-stock` | Admin | Active products with `stock <= LowStockThreshold` (incl. 0), sorted lowest stock first |
| `PUT /api/admin/products/{id}/stock` | Admin | Update product stock safely (409 on concurrency) |
| `PUT /api/admin/products/{id}/visibility` | Admin | Show or hide product (`{ "isActive": true/false }`, 409 on concurrency) |
| `GET`/`POST`/`PUT`/`DELETE /api/Cart` | Bearer | Scoped cart CRUD (`unitPrice`, `originalUnitPrice`, `discountPercent`, `totalSavings`, `imageUrl`, `stock`, `isAvailable`, `itemCount`, `canCheckout`) |
| `POST /api/Orders` | Bearer | Transactional checkout (`shippingAddress?`, `saveAddress`, `contactPhone?`, `paymentMethod`) |
| `POST /api/Orders/{id}/pay` | Bearer | Pay pending `Card` order via `IPaymentService` (`400` on decline, `409` on invalid state/concurrency) |
| `GET /api/Orders` / `/{id}` | Bearer | My orders / order detail (incl. payment fields; 404 for other users) |
| `POST /api/Orders/{id}/cancel` | Bearer | Cancel own `Pending` order, restore stock & refund if `Paid` (409 on invalid state/concurrency) |
| `GET /api/admin/orders` / `/{id}` | Admin | Paged all orders (`?status=`) & detail with buyer + payment info |
| `PUT /api/admin/orders/{id}/status` | Admin | Forward-only status update (`Pending` → `Shipped` → `Delivered`; blocks unpaid Card ship; auto-pays COD on `Delivered`) |
| `POST /api/admin/orders/{id}/cancel` | Admin | Cancel any `Pending` order, restore stock & refund if `Paid` (409 on invalid state/concurrency) |
| `GET /api/admin/summary` | Admin | Dashboard KPIs (`pendingOrders`, `lowStockCount`, `outOfStockCount`, `totalSales`, `customerCount`, `ordersByStatus`, `recentOrders`) |

### 21.5 Complete solution file map

- **Domain:** `Constants/` (`BannerActionTypes.cs` 7.2, `OrderStatus.cs` 15.1, `PaymentMethods.cs` 15.1, `PaymentStatuses.cs` 15.1, `Roles.cs` 14.1, `StockStatus.cs` 7.2); `Entities/` (`Banner.cs` 7.2, `CartItem.cs` 14.1, `Category.cs` 7.2, `Order.cs` 15.1, `OrderItem.cs` 15.1, `Product.cs` 7.2, `User.cs` 14.1).
- **Application:** `DTOs/` (all 33 DTO files across 7.2, 14.1, 15.1); `Interfaces/` (all 11 interfaces across 7.2, 14.1, 15.1); `Services/` (`AdminSummaryService.cs` 7.2, `AuthService.cs` 14.1, `BannerService.cs` 7.2, `CartService.cs` 14.1, `CategoryService.cs` 7.2, `OrderService.cs` 15.1, `ProductPricing.cs` 7.2, `ProductService.cs` 7.2, `UserService.cs` 14.1, `ValidationService.cs` 7.2); `Settings/` (`InventorySettings.cs` 7.2).
- **Infrastructure:** `Auth/` (`BCryptPasswordHasher.cs`, `JwtSettings.cs`, `JwtTokenService.cs` — all 14.1); `Data/` (`AppDbContext.cs`, `UtcDateTimeConverters.cs` — 14.1); `Payments/` (`FakePaymentService.cs` 15.1); `Repositories/` (`AdminSummaryRepository.cs` 7.2, `BannerRepository.cs` 7.2, `CartRepository.cs` 14.1, `CategoryRepository.cs` 7.2, `OrderRepository.cs` 15.1, `ProductRepository.cs` 7.2, `UserRepository.cs` 14.1); `Storage/` (`LocalFileStorageService.cs` 7.2).
- **IbnSina (API):** `Controllers/` (`AdminBannersController.cs` 7.2, `AdminOrdersController.cs` 15.1, `AdminProductsController.cs` 7.2, `AdminSummaryController.cs` 7.2, `AdminUploadsController.cs` 7.2, `AuthController.cs` 14.1, `BannersController.cs` 7.2, `CartController.cs` 14.1, `CategoriesController.cs` 7.2, `OrdersController.cs` 15.1, `ProductsController.cs` 7.2, `UsersController.cs` 14.1); `Extensions/` (`ClaimsPrincipalExtensions.cs` 14.1); `wwwroot/` (`swagger-auto-auth.js` 14.1, `images/products/`, `images/banners/`); `appsettings.json` & `Program.cs` (14.1).

*End of PROJECT_CONTEXT.md*