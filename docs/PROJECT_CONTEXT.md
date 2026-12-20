# PROJECT_CONTEXT.md

**Purpose of this file:** a complete record of everything built, decided and explained so far in a long tutoring conversation, written so that **any AI agent (or human) can read it and continue helping this learner correctly**, without having seen the original chat.

**Last updated:** 20 December 2026 (new: Section 18 — Supervisor Review Refinements: clean JWT claims, `ValidationService` with password regex, Swagger auto-authorize, Admin stock update endpoint, Cancel order with stock restore, Admin order management with buyer details and forward-only status updates, and Checkout `SaveAddress` + profile-address fallback. All stale status notes and in-place code blocks synced.)

**How to use it (for an AI agent):**
1. Read **Section 1** first. It describes the learner and *how* they must be taught. Ignoring it will frustrate them.
2. Read **Section 2** for the big picture and the current status.
3. The active work is the **Ibn Sina API (Sections 7, 14, 15, 17, 18)** and the planned **Flutter Android app (Section 16)**. Section 16 also **corrects earlier assumptions** (customers are individuals, not pharmacies). **Code blocks in 7.4, 14.7, 15.7, 17.4 and 18.4 are kept current.** Section 18.3 tells you where the current code of every file in the solution lives. If two blocks ever disagree, the one in the **newest section wins**.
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
18. Supervisor Review Refinements (clean JWT claims, ValidationService, Swagger auto-auth, Stock cycle, Admin orders, Saved-address checkout) **(DONE — LATEST)**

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

**Working with several assistants:** the learner alternates between assistants (usage limits) and plans to use the **Antigravity agent** to write the Flutter code from the plan. Verify pasted replies against this file and the real code, keep step numbering consistent, and never redo a step that is recorded as done.

**Things to avoid:** big-bang answers with many unrelated steps, unexplained jargon, premature advanced patterns (MediatR, CQRS, AutoMapper, generic repositories, unit of work), and assuming knowledge of C# syntax.

---

## 2. Big picture, timeline and current status

### Timeline (in order)

1. **OOP exercise** (C#/.NET School Management System). Built file by file, confirmed working.
2. **Data Structures PDF** (Session 3) and `DataStructuresLab` console project.
3. **Backend Session 9–12** (ASP.NET Core Web API, Clean Architecture): Products, Categories, SQL Server LocalDB (`IbnSinaPharma`), JWT Auth with SHA-256 rotating refresh tokens, Admin/User roles, Cart CRUD, Orders with transactional checkout & `RowVersion` optimistic concurrency, and Postman E2E suite.
4. **Phase 2 Planning (8–10 Dec 2026):** `PLAN(1).md` (Flutter Android app) and `IbnSina Pharma design system(4).html` (v4 visual reference) created and reviewed.
5. **Backend Batch 1 (10–14 Dec 2026):** B1.1–B1.8 built and verified (`ImageUrl`, `wwwroot` static files, `StockStatus`, `ProductUpdateDto`, 409 concurrency, pagination, `Phone`/`Address` + `PUT /api/Auth/me`, UTC `Z` dates, Cart details `imageUrl`/`stock`/`isAvailable`/`itemCount`/`canCheckout`). B1.9 delivered 36-request Postman collection (run green by learner on 14 Dec) and `IbnSinaDemoData.sql` (deliberately not run yet). Review fixes #5 (`UseHttpsRedirection` outside Development), #3 (search trim), #1 (hidden product blocked in cart update) applied.
6. **Supervisor Code Review & Refinements (20 Dec 2026 — Section 18):**
   - **Step 1 (JWT Claims):** Switched `JwtTokenService` to standard short claims (`sub`, `email`, `name`, `role`, `jti`), disabled `MapInboundClaims` in `Program.cs`, and updated `ClaimsPrincipalExtensions.GetUserId()` to read `"sub"` with fallback. Verified in `jwt.io`.
   - **Step 2 (`ValidationService`):** Created singleton `ValidationService` in `Application/Services/` with compiled password complexity Regex (8–100 chars, upper, lower, digit, special), `CleanPhone`, and `CleanImageUrl`. Integrated into `AuthService` and `ProductService` (plus `Name`/`Description` trimming). Verified in Swagger.
   - **Step 3 (Swagger Auto-Auth):** Added `IbnSina/wwwroot/swagger-auto-auth.js` and enabled `EnablePersistAuthorization()` + `InjectJavascript("/swagger-auto-auth.js")` in `Program.cs`. Verified in Swagger.
   - **Step 4A (Admin Stock Update):** Added `UpdateStockDto`, `IProductRepository.GetByIdAsync`, `ProductService.UpdateStockAsync`, and `AdminProductsController` (`PUT /api/admin/products/{id}/stock`). Verified in Swagger.
   - **Step 4B (Cancel Order & Stock Restore):** Updated `OrderStatus` (removed `Paid`, added `IsValid`/`CanAdvance`), added `OrderItem.Product`, `OrderRepository.GetByIdForUserWithProductsAsync`/`CancelOrderAsync`, `OrderService.CancelAsync`, and `POST /api/Orders/{id}/cancel`. Verified in Swagger.
   - **Step 4C (Admin Orders & Forward-Only Status):** Added `Order.User`, `UpdateOrderStatusDto`, `AdminOrderSummaryDto`, `AdminOrderDto`, `AsNoTracking()` on read queries, `OrderRepository.GetAllPageAsync`/`GetByIdForAdminAsync`/`SaveChangesAsync`, `OrderService` admin methods, and `AdminOrdersController` (`GET /api/admin/orders`, `GET /api/admin/orders/{id}`, `PUT /api/admin/orders/{id}/status`). Verified in Swagger.
   - **Step 4D (Saved-Address Checkout):** Updated `CheckoutDto` (`ShippingAddress` optional, added `SaveAddress` bool) and `OrderService.CheckoutAsync` (profile-address fallback + atomic profile address update inside the checkout transaction). Verified in Swagger.

### Current status (important)

| Item | Status |
|---|---|
| Solution with 4 projects (`Domain`, `Application`, `Infrastructure`, `IbnSina` API) | Built, 0 errors. Clean Architecture intact. |
| Database (`(localdb)\MSSQLLocalDB`, `IbnSinaPharma`) | Schema up to date through `IbnSinaBatch1.sql`. Holds the original seed data (7 categories incl. Antibiotics, 18 active + 1 hidden product) — `IbnSinaDemoData.sql` deliberately postponed by learner. |
| Auth & Users (JWT clean claims, rotating refresh tokens, `ValidationService`, profile `GET`/`PUT /api/Auth/me`, Admin role management) | **Done & verified.** |
| Products & Categories (paged `GET`, `ImageUrl`, `StockStatus`, Admin-only writes, `PUT /api/admin/products/{id}/stock`) | **Done & verified.** |
| Cart (scoped CRUD, `imageUrl`, `stock`, `isAvailable`, `itemCount`, `canCheckout`) | **Done & verified.** |
| Orders (transactional checkout with `SaveAddress` & profile fallback, `RowVersion` stock safety, `POST /{id}/cancel` restoring stock, Admin list/detail with buyer info & forward-only status update) | **Done & verified.** |
| Swagger Auto-Authorize (`swagger-auto-auth.js` + `EnablePersistAuthorization`) | **Done & verified.** |
| Shared Postman collection (36 requests) & environment | **Imported and run green (14 Dec).** Next immediate task: add **multiple Postman environments** (Local HTTPS, Local HTTP/LAN, Production). |
| Flutter Android App (F1–F5) | Planned (`PLAN(1).md`, design system v4 HTML). Ready to start **F1** after Postman environments. |

**Next immediate tasks:**
1. Set up **multiple Postman environments** (Local HTTPS, Local HTTP/LAN for Flutter phone testing, Production placeholder).
2. Decide when to run `IbnSinaDemoData.sql` (with backup + conditional reseed fix from 17.11) and create demo accounts (`demo@ibnsina.com`, `admin@ibnsina.com`).
3. Start **Flutter F1** (project creation, theme tokens, API client, token storage, ambient background, bounce scroll behavior).

---

## 3. Technology and environment facts

- **IDE:** Visual Studio 2022 targeting **.NET 7** (kept for now per decision record in 14.13).
- **NuGet packages:**
  - `Infrastructure`: `Microsoft.EntityFrameworkCore.SqlServer` 7.x, `BCrypt.Net-Next` (latest stable), `System.IdentityModel.Tokens.Jwt` **6.35.0**.
  - `IbnSina` (API): `Microsoft.AspNetCore.Authentication.JwtBearer` 7.x, `Swashbuckle.AspNetCore` 6.x.
  - `Application` and `Domain`: zero NuGet packages.
- **Database:** SQL Server LocalDB `(localdb)\MSSQLLocalDB`, database `IbnSinaPharma`.
- **Static files (`wwwroot`):** `IbnSina/wwwroot/images/products/` for product photos and `IbnSina/wwwroot/swagger-auto-auth.js` for Swagger dev auto-auth. Served via `app.UseStaticFiles()`.
- **Secrets:** `Jwt:Key` (32+ chars) stored in **.NET User Secrets** (`secrets.json`), never committed to GitHub. `appsettings.json` holds `"Key": "SET-THIS-IN-USER-SECRETS"`.
- **Phase 2 stack (planned):** Flutter (Android, portrait, English UI), `dio`, `flutter_secure_storage`, `shared_preferences`, `provider`, `google_fonts` (bundle Nunito files), `intl`.
- **Exact solution namespaces:** `Domain.Entities`, `Domain.Constants`, `Application.DTOs`, `Application.Interfaces`, `Application.Services`, `Application.Settings`, `Infrastructure.Auth`, `Infrastructure.Data`, `Infrastructure.Repositories`, `IbnSina.Controllers`, `IbnSina.Extensions`.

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

### 7.2 Current full code — Domain, Products & Categories

*(All files below are synced to 20 December 2026.)*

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
    public int Stock { get; set; }
    public string? ImageUrl { get; set; }
    public bool IsActive { get; set; } = true;
    public byte[] RowVersion { get; set; } = Array.Empty<byte>();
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

#### `Application/DTOs/ProductListItemDto.cs`
```csharp
namespace Application.DTOs;

public record ProductListItemDto(
    int Id,
    string Name,
    decimal Price,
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
    int Stock,
    string Category,
    int CategoryId,
    string? ImageUrl,
    string StockStatus);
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

#### `Application/Interfaces/IProductRepository.cs`
```csharp
using Application.DTOs;
using Domain.Entities;

namespace Application.Interfaces;

public interface IProductRepository
{
    Task<PagedResult<Product>> GetActivePageAsync(string? search, int? categoryId, int page, int pageSize);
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

#### `Application/Services/ValidationService.cs`
```csharp
using System.Text.RegularExpressions;

namespace Application.Services;

public class ValidationService
{
    // Compiled once and reused for every request (better performance)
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

    // Empty becomes null. Spaces and dashes are removed. Must be 8 to 15 digits, with an optional leading +.
    public string? CleanPhone(string? phone)
    {
        if (string.IsNullOrWhiteSpace(phone))
            return null;

        string cleaned = new string(phone.Where(c => char.IsDigit(c) || c == '+').ToArray());

        if (!PhoneRegex.IsMatch(cleaned))
            throw new ArgumentException("Enter a valid phone number.");

        return cleaned;
    }

    // Empty becomes null. Otherwise it must be a path (/images/...) or a web address.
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
        pageSize = Math.Clamp(pageSize, 1, 50);   // nobody can ask for 100000 rows

        PagedResult<Product> result = await _productRepository.GetActivePageAsync(search, categoryId, page, pageSize);

        List<ProductListItemDto> items = result.Items.Select(ToListItem).ToList();
        return new PagedResult<ProductListItemDto>(items, result.Total, result.Page, result.PageSize);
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
        Category category = await GetCategoryOrThrowAsync(input.CategoryId);

        Product product = new Product
        {
            Name = input.Name.Trim(),
            Description = string.IsNullOrWhiteSpace(input.Description) ? null : input.Description.Trim(),
            Price = input.Price,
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
        Product? product = await _productRepository.GetActiveByIdAsync(id);
        if (product == null)
            return null;

        Category category = await GetCategoryOrThrowAsync(input.CategoryId);

        product.Name = input.Name.Trim();
        product.Description = string.IsNullOrWhiteSpace(input.Description) ? null : input.Description.Trim();
        product.Price = input.Price;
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

    public async Task<bool> DeleteAsync(int id)
    {
        Product? product = await _productRepository.GetActiveByIdAsync(id);
        if (product == null)
            return false;

        product.IsActive = false;   // soft delete: hide it, keep the row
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
            product.Price,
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
            product.Price,
            product.Stock,
            product.Category?.Name ?? "",
            product.CategoryId,
            product.ImageUrl,
            StockStatus.From(product.Stock, _inventory.LowStockThreshold));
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
            .Include(p => p.Category)
            .Where(p => p.IsActive);

        if (!string.IsNullOrWhiteSpace(search))
        {
            string term = search.Trim();   // a phone keyboard often adds a trailing space
            query = query.Where(p => p.Name.Contains(term)
                || (p.Description != null && p.Description.Contains(term)));
        }

        if (categoryId.HasValue)
        {
            query = query.Where(p => p.CategoryId == categoryId.Value);
        }

        int total = await query.CountAsync();   // how many match, before slicing

        List<Product> items = await query
            .OrderBy(p => p.Name)
            .ThenBy(p => p.Id)                   // tie-breaker so pages never repeat or skip items
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync();

        return new PagedResult<Product>(items, total, page, pageSize);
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

Active roadmap follows `PLAN(1).md`:
- **B1 + Supervisor Refinements:** **DONE** (Batch 1 + clean JWT claims, `ValidationService`, Swagger auto-auth, `PUT /api/admin/products/{id}/stock`, `POST /api/Orders/{id}/cancel`, `GET/PUT /api/admin/orders`, Checkout `SaveAddress` + profile fallback).
- **Postman Environments:** Next (Local HTTPS, Local HTTP/LAN for phone testing, Production placeholder).
- **F1 → F2 → F3a:** Flutter foundation, Onboarding/Auth, Home/Product/Cart.
- **B2:** Payment fields (`PaymentMethod`, `PaymentStatus`, `ContactPhone`, `Orders.RowVersion`), fake payment endpoint (`POST /api/Orders/{id}/pay`), refund on cancel of paid card order.
- **F3b:** Checkout, fake card screen, Orders, Cancel, Order again, Profile edit.
- **B3 (remaining):** `GET /api/admin/products` (with hidden), show/hide toggle, `GET /api/admin/products/low-stock`, `GET /api/admin/summary`.
- **F4 → F5:** Admin screens + polish/hosting.

---

## 9. Troubleshooting: errors met or likely

- **Visual Studio freezes on a line while Swagger spins:** A breakpoint (red dot) was set by mistake. Click the red dot (or press **F9**) and press **F5** to continue, or launch with **Ctrl + F5** (*Start Without Debugging*).
- **API refuses to start (`Jwt:Key is missing...`):** Set `{ "Jwt:Key": "<32+ chars>" }` in User Secrets.
- **`401` after changing a user's role in SQL:** The role is inside the JWT. Log in again to get a fresh token.
- **`400` on register password:** `ValidationService` requires 8–100 chars with at least 1 uppercase, 1 lowercase, 1 digit, and 1 special character (e.g. `Passw0rd!`).
- **Phone cannot reach local API:** Use the plain `http` launch profile (`UseHttpsRedirection()` is disabled in Development) and allow the port in Windows Firewall.
- **Swagger auto-auth not firing:** Hard-refresh Swagger (**Ctrl + Shift + R**) so the browser loads `/swagger-auto-auth.js`.
- **`DBCC CHECKIDENT (..., RESEED, 0)` on an empty table:** Gives Id `0` on the first insert. Use the conditional reseed in Section 17.11 before running `IbnSinaDemoData.sql`.

---

## 10. Rules for any AI continuing this work

- Follow Section 1 (simple, step-by-step, complete file contents, explain *why*, state when unverified).
- Preserve exact project/namespace/class names. Keep Clean Architecture boundaries (`Domain` → nothing; `Application` → `Domain`; `Infrastructure` → `Application`; `IbnSina` → `Application`, `Infrastructure`, `Domain`).
- Keep `.NET 7` / EF Core `7.x` / `System.IdentityModel.Tokens.Jwt` `6.35.0` unless the learner asks to upgrade.
- Never commit secrets (`secrets.json`), never return `PasswordHash` or `RefreshTokenHash`, never trust `userId` from request bodies (always `User.GetUserId()`).
- Orders and cancellations must be atomic transactions; other users' orders/cart lines always return `404` (never `403`).
- `PLAN(1).md` is the owner's source of truth for Flutter; propose changes explicitly rather than altering contracts silently.

---

## 11. Glossary

Standard terms established across Sessions 9–12 and Phase 2: REST, DTO, Entity, Repository, Service, Controller, DI (`AddScoped`/`AddSingleton`), EF Core (`DbContext`, `AsNoTracking`, Value Converters), Soft Delete, JWT (`sub`, `email`, `name`, `role`, `jti`), Refresh Token Rotation, BCrypt, User Secrets, Transaction, Optimistic Concurrency (`RowVersion` → `409`), IDOR (`404`), `PagedResult`, `StockStatus`, `wwwroot` static files, CHECK constraints.

---

## 12. Reference material created during the chat

- `IbnSinaDatabase.sql`, `IbnSinaUsersAndCart.sql`, `IbnSinaOrders.sql`, `IbnSinaBatch1.sql`, `IbnSinaDemoData.sql` (not yet run).
- `IbnSina.postman_collection.json` (36 requests) & `IbnSina.postman_environment.json`.
- `PLAN(1).md` & `IbnSina Pharma design system(4).html` (v4).

---

## 13. Session 2 PDF (course "Session 10"): database schema notes

Database `IbnSinaPharma` on `(localdb)\MSSQLLocalDB`. Tables: `Categories`, `Products`, `Users`, `CartItems`, `Orders`, `OrderItems`. PascalCase columns matching EF Core entities directly.

---

## 14. Session 3 (course "Session 11"): Auth, Roles, Refresh Tokens and Cart

### 14.1 Current full code — Auth, Users, Cart, Infrastructure & API Wiring

*(All files below are synced to 20 December 2026.)*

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
    int Quantity,
    decimal LineTotal,
    string? ImageUrl,
    int Stock,
    bool IsAvailable);
```

#### `Application/DTOs/CartDto.cs`
```csharp
namespace Application.DTOs;

public record CartDto(List<CartItemDto> Items, decimal TotalAmount, int ItemCount, bool CanCheckout);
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
        int itemCount = lines.Sum(l => l.Quantity);
        bool canCheckout = lines.Count > 0 && lines.All(l => l.IsAvailable && l.Quantity <= l.Stock);

        return new CartDto(lines, total, itemCount, canCheckout);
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

        return new CartItemDto(
            item.Id,
            item.ProductId,
            product.Name,
            product.Price,
            item.Quantity,
            product.Price * item.Quantity,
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

// Dates are saved as they are. When read back, they are marked as UTC.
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

    protected override void ConfigureConventions(ModelConfigurationBuilder configurationBuilder)
    {
        configurationBuilder.Properties<DateTime>().HaveConversion<UtcDateTimeConverter>();
        configurationBuilder.Properties<DateTime?>().HaveConversion<NullableUtcDateTimeConverter>();
    }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Product>().Property(p => p.Price).HasPrecision(10, 2);
        modelBuilder.Entity<Product>().Property(p => p.RowVersion).IsRowVersion();

        modelBuilder.Entity<Order>().Property(o => o.TotalAmount).HasPrecision(10, 2);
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
        // Read the standard "sub" claim (fallback to NameIdentifier just in case)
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

            // Automatically apply the JWT after Login, Register, or Refresh succeeds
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

            // Automatically clear the token after Logout succeeds
            if (response.ok && url.includes("/api/auth/logout") && window.ui) {
                window.ui.authActions.logout(["Bearer"]);
                console.log("[Swagger Auto-Auth] Bearer token cleared.");
            }
        } catch (err) {
            // Never break normal Swagger requests if something unexpected happens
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
using Infrastructure.Repositories;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Diagnostics;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();

// Swagger with an "Authorize" button for the JWT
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

// Database connection
builder.Services.AddDbContext<AppDbContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection")));

// JWT settings (stop early with a clear message if the key is missing)
JwtSettings jwtSettings = builder.Configuration.GetSection("Jwt").Get<JwtSettings>() ?? new JwtSettings();
if (string.IsNullOrWhiteSpace(jwtSettings.Key) || jwtSettings.Key.Length < 32)
    throw new InvalidOperationException("Jwt:Key is missing or shorter than 32 characters. Set it with User Secrets.");

builder.Services.Configure<JwtSettings>(builder.Configuration.GetSection("Jwt"));

// Tell ASP.NET Core which class to give when someone asks for an interface
builder.Services.AddScoped<IProductRepository, ProductRepository>();
builder.Services.AddScoped<ICategoryRepository, CategoryRepository>();
builder.Services.AddScoped<IUserRepository, UserRepository>();
builder.Services.AddScoped<ICartRepository, CartRepository>();
builder.Services.AddScoped<IOrderRepository, OrderRepository>();
builder.Services.AddScoped<IPasswordHasher, BCryptPasswordHasher>();
builder.Services.AddScoped<ITokenService, JwtTokenService>();

// Low-stock threshold used for the stockStatus label (see appsettings.json)
builder.Services.AddSingleton(new InventorySettings
{
    LowStockThreshold = builder.Configuration.GetValue<int>("Inventory:LowStockThreshold", 20)
});

builder.Services.AddSingleton<ValidationService>();
builder.Services.AddScoped<ProductService>();
builder.Services.AddScoped<CategoryService>();
builder.Services.AddScoped<AuthService>();
builder.Services.AddScoped<UserService>();
builder.Services.AddScoped<CartService>();
builder.Services.AddScoped<OrderService>();

// Login check: how the API validates the token it receives
builder.Services
    .AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.MapInboundClaims = false;   // keep clean claim names like "sub" and "role"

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

// Catches any error we did not handle ourselves and returns a clean 500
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
    app.UseHttpsRedirection();   // only outside Development, so a phone can use the plain http address
}

app.UseStaticFiles();      // serves wwwroot (product images + swagger-auto-auth.js)
app.UseAuthentication();   // who are you?   (reads the token)
app.UseAuthorization();    // what may you do? ([Authorize] checks)
app.MapControllers();

app.Run();
```

---

## 15. Session 4 (course "Session 12"): Orders, Transactions, Cancel & Admin Orders

### 15.1 Current full code — Orders (Customer + Admin)

*(All files below are synced to 20 December 2026.)*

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

    // Forward-only workflow for admins: Pending -> Shipped -> Delivered
    public static bool CanAdvance(string currentStatus, string nextStatus)
    {
        return (currentStatus == Pending && nextStatus == Shipped)
            || (currentStatus == Shipped && nextStatus == Delivered);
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

namespace Application.DTOs;

public class CheckoutDto
{
    [StringLength(300)]
    public string? ShippingAddress { get; set; }

    public bool SaveAddress { get; set; }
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
            items);
    }
}
```

#### `Application/DTOs/OrderSummaryDto.cs`
```csharp
using Domain.Entities;

namespace Application.DTOs;

public record OrderSummaryDto(int Id, string OrderNumber, DateTime OrderDate, string Status, decimal TotalAmount, int ItemCount)
{
    public static OrderSummaryDto From(Order order)
    {
        return new OrderSummaryDto(
            order.Id,
            order.OrderNumber,
            order.OrderDate,
            order.Status,
            order.TotalAmount,
            order.Items.Count);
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
            order.User?.FullName ?? "",
            order.User?.Email ?? "",
            order.User?.Phone,
            items);
    }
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
    Task<Order?> GetByIdForUserWithProductsAsync(int id, int userId);
    Task<PagedResult<Order>> GetAllPageAsync(string? status, int page, int pageSize);
    Task<Order?> GetByIdForAdminAsync(int id);
    Task PlaceOrderAsync(Order order, List<CartItem> cartLines);
    Task CancelOrderAsync(Order order);
    Task SaveChangesAsync();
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

    public OrderService(
        IOrderRepository orderRepository,
        ICartRepository cartRepository,
        IUserRepository userRepository)
    {
        _orderRepository = orderRepository;
        _cartRepository = cartRepository;
        _userRepository = userRepository;
    }

    public async Task<OrderDto> CheckoutAsync(int userId, CheckoutDto input)
    {
        // 1) Load the cart with product details
        List<CartItem> cartLines = await _cartRepository.GetByUserAsync(userId);

        // 2) Empty cart -> 400
        if (cartLines.Count == 0)
            throw new ArgumentException("Your cart is empty.");

        // 3) Resolve shipping address (fall back to the saved profile address if left blank)
        User? user = null;
        if (string.IsNullOrWhiteSpace(input.ShippingAddress) || input.SaveAddress)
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

        // 4) Check every line BEFORE changing anything
        foreach (CartItem line in cartLines)
        {
            Product product = line.Product!;

            if (!product.IsActive)
                throw new ArgumentException($"{product.Name} is no longer available. Remove it from your cart.");

            if (line.Quantity > product.Stock)
                throw new ArgumentException($"Only {product.Stock} in stock for {product.Name}.");
        }

        // 5) Build the order and its items (name and price are copied = snapshot)
        Order order = new Order
        {
            OrderNumber = CreateOrderNumber(),
            UserId = userId,
            ShippingAddress = shippingAddress,
            Status = OrderStatus.Pending
        };

        foreach (CartItem line in cartLines)
        {
            Product product = line.Product!;

            order.Items.Add(new OrderItem
            {
                ProductId = product.Id,
                ProductName = product.Name,
                UnitPrice = product.Price,
                Quantity = line.Quantity,
                Subtotal = product.Price * line.Quantity
            });

            // 6) Decrease stock (saved together with the order, in one transaction)
            product.Stock -= line.Quantity;
        }

        order.TotalAmount = order.Items.Sum(i => i.Subtotal);

        // Optionally save this address to the user's profile in the same transaction
        if (input.SaveAddress && user != null)
        {
            user.Address = shippingAddress;
        }

        // 7) Transaction: save order + items + new stock + optional saved address, clear cart, commit
        await _orderRepository.PlaceOrderAsync(order, cartLines);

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

        await _orderRepository.CancelOrderAsync(order);
        return OrderDto.From(order);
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

        order.Status = nextStatus;
        // Later (Batch 2): when a CashOnDelivery order becomes Delivered, also mark PaymentStatus = Paid.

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

    public async Task PlaceOrderAsync(Order order, List<CartItem> cartLines)
    {
        // If anything fails before CommitAsync, leaving this block rolls everything back.
        await using var transaction = await _context.Database.BeginTransactionAsync();

        try
        {
            _context.Orders.Add(order);
            _context.CartItems.RemoveRange(cartLines);

            // Saves in one go: the new order, its items, the lower stock of each product,
            // optional saved address, and the removal of the cart lines.
            await _context.SaveChangesAsync();

            await transaction.CommitAsync();
        }
        catch (DbUpdateConcurrencyException)
        {
            // Another buyer changed the same product's stock a moment ago.
            throw new InvalidOperationException("Stock changed while placing your order. Please try again.");
        }
    }

    public async Task CancelOrderAsync(Order order)
    {
        await using var transaction = await _context.Database.BeginTransactionAsync();

        try
        {
            // Saves both the Cancelled status and the restored product stock together
            await _context.SaveChangesAsync();
            await transaction.CommitAsync();
        }
        catch (DbUpdateConcurrencyException)
        {
            throw new InvalidOperationException("Stock changed while cancelling your order. Please try again.");
        }
    }

    public async Task SaveChangesAsync()
    {
        await _context.SaveChangesAsync();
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
}
```

---

## 16. Phase 2: the IbnSina Pharma Android app (Flutter plan) & Design System

- **Owner's source of truth:** `PLAN(1).md` (Android portrait, English UI, EGP currency, individual customers, `provider` + `dio` + `flutter_secure_storage` + `shared_preferences` + `google_fonts` + `intl`).
- **Visual reference:** `IbnSina Pharma design system(4).html` (v4 — includes Cart remove/clear/unavailable mockups, semantic colors, Nunito scale, radii 28/20/999, `ambientStrong` and `ambientSoft` washes).
- **Review findings to apply in Flutter:**
  - Fade only the image tile + `+` button on out-of-stock cards (keep text/badge at full opacity for WCAG contrast).
  - Keep `AppColors.accent` (`#0083bf`) for icons/progress only; use `AppColors.primary` (`#00518a`) for text links.
  - Handle both `!item.isAvailable` and `item.quantity > item.stock` in the Cart UI so a disabled Checkout button always explains why.
  - On Checkout, `POST /api/Orders` now supports `saveAddress: true` and automatic profile-address fallback (no need for a separate `PUT /api/Auth/me` call just to save the address).

---

## 17. Backend Batch 1 (B1.1–B1.9) **(DONE)**

All Batch 1 steps (B1.1–B1.9) are complete.
- **SQL scripts applied in order:** `IbnSinaDatabase.sql` → `IbnSinaUsersAndCart.sql` → `IbnSinaOrders.sql` → `IbnSinaBatch1.sql`.
- **`IbnSinaDemoData.sql`:** Written and reviewed (25 non-prescription products, 6 categories, no Antibiotics), **deliberately not run yet**. Before running it, back up the DB and use the conditional `DBCC CHECKIDENT` reseed (only reseed when `sys.identity_columns.last_value IS NOT NULL`) so empty tables don't start at Id `0`.
- **Postman:** 36-request collection (`1 Happy path` 01–16 + `2 Failure paths` F01–F16) imported and run green on 14 Dec.

---

## 18. Supervisor Review Refinements (20 December 2026) **(DONE — LATEST)**

### 18.1 Summary of changes

| Step | Feature | Files Added / Updated | Status |
|---|---|---|---|
| **1** | Clean JWT claims (`sub`, `email`, `name`, `role`, `jti`), `MapInboundClaims = false`, `NameClaimType`/`RoleClaimType` | `JwtTokenService.cs`, `Program.cs`, `ClaimsPrincipalExtensions.cs` | **Done & verified in `jwt.io`** |
| **2** | Singleton `ValidationService` with compiled Password RegEx (8–100, upper/lower/digit/special), `CleanPhone`, `CleanImageUrl`; trimmed product `Name`/`Description` | `ValidationService.cs`, `AuthService.cs`, `ProductService.cs`, `Program.cs` | **Done & verified** |
| **3** | Swagger auto-authorize on Login/Register/Refresh + clear on Logout + `EnablePersistAuthorization()` | `wwwroot/swagger-auto-auth.js`, `Program.cs` | **Done & verified** |
| **4A** | Admin stock update endpoint (`PUT /api/admin/products/{id}/stock`) with `RowVersion` 409 protection | `UpdateStockDto.cs`, `IProductRepository.cs`, `ProductRepository.cs`, `ProductService.cs`, `AdminProductsController.cs` | **Done & verified** |
| **4B** | Cancel `Pending` order (`POST /api/Orders/{id}/cancel`) restoring stock in one transaction; `OrderStatus` cleaned up (`Pending`, `Shipped`, `Delivered`, `Cancelled`) | `OrderStatus.cs`, `OrderItem.cs`, `IOrderRepository.cs`, `OrderRepository.cs`, `OrderService.cs`, `OrdersController.cs` | **Done & verified** |
| **4C** | Admin order listing (`GET /api/admin/orders?status=&page=&pageSize=`), details (`GET /api/admin/orders/{id}`) with buyer info, forward-only status update (`PUT /api/admin/orders/{id}/status`), `.AsNoTracking()` on read queries | `Order.cs`, `UpdateOrderStatusDto.cs`, `AdminOrderSummaryDto.cs`, `AdminOrderDto.cs`, `IOrderRepository.cs`, `OrderRepository.cs`, `OrderService.cs`, `AdminOrdersController.cs` | **Done & verified** |
| **4D** | Checkout `SaveAddress` flag + automatic fallback to saved `User.Address` inside the checkout transaction | `CheckoutDto.cs`, `OrderService.cs` | **Done & verified** |

### 18.2 Complete current endpoint reference

| Method & Route | Auth | Purpose |
|---|---|---|
| `POST /api/Auth/register` | Public | Register (`fullName`, `email`, `password` [RegEx], optional `phone`) |
| `POST /api/Auth/login` | Public | Login → `{ token, expiresAt, refreshToken, user }` |
| `POST /api/Auth/refresh` | Public | Rotate refresh token → new pair |
| `GET /api/Auth/me` | Bearer | Current user profile (incl. `phone`, `address`, UTC `createdAt`) |
| `PUT /api/Auth/me` | Bearer | Update `fullName`, `phone`, `address` |
| `POST /api/Auth/logout` | Bearer | Revoke refresh token |
| `GET /api/Users` | Admin | List all users |
| `PUT /api/Users/{id}/role` | Admin | Change another user's role (`User`/`Admin`) |
| `GET /api/Categories` / `/{id}` | Public | List / get category |
| `POST`/`PUT`/`DELETE /api/Categories` | Admin | Create / update / delete category (409 if has products) |
| `GET /api/Products` / `/{id}` | Public | Paged active products (`search`, `categoryId`, `page`, `pageSize`) / detail |
| `POST`/`PUT`/`DELETE /api/Products` | Admin | Create / update (no stock) / soft-delete product |
| `PUT /api/admin/products/{id}/stock` | Admin | Update product stock safely (works on hidden products too, 409 on concurrency) |
| `GET`/`POST`/`PUT`/`DELETE /api/Cart` | Bearer | Scoped cart CRUD (`imageUrl`, `stock`, `isAvailable`, `itemCount`, `canCheckout`) |
| `POST /api/Orders` | Bearer | Transactional checkout (optional `shippingAddress` with profile fallback + `saveAddress`) |
| `GET /api/Orders` / `/{id}` | Bearer | My orders / order detail (404 for other users) |
| `POST /api/Orders/{id}/cancel` | Bearer | Cancel own `Pending` order & restore stock in transaction (409 if not Pending) |
| `GET /api/admin/orders` / `/{id}` | Admin | Paged all orders (`?status=`) & detail with buyer name/email/phone/address |
| `PUT /api/admin/orders/{id}/status` | Admin | Forward-only status update (`Pending` → `Shipped` → `Delivered`) |

### 18.3 Complete solution file map

- **Domain:** `Constants/` (`OrderStatus.cs` 15.1, `Roles.cs` 14.1, `StockStatus.cs` 7.2); `Entities/` (`CartItem.cs` 14.1, `Category.cs` 7.2, `Order.cs` 15.1, `OrderItem.cs` 15.1, `Product.cs` 7.2, `User.cs` 14.1).
- **Application:** `DTOs/` (all 26 DTOs across 7.2, 14.1, 15.1); `Interfaces/` (all 7 interfaces across 7.2, 14.1, 15.1); `Services/` (`AuthService.cs` 14.1, `CartService.cs` 14.1, `CategoryService.cs` 7.2, `OrderService.cs` 15.1, `ProductService.cs` 7.2, `UserService.cs` 14.1, `ValidationService.cs` 7.2); `Settings/` (`InventorySettings.cs` 7.2).
- **Infrastructure:** `Auth/` (`BCryptPasswordHasher.cs`, `JwtSettings.cs`, `JwtTokenService.cs` — all 14.1); `Data/` (`AppDbContext.cs`, `UtcDateTimeConverters.cs` — 14.1); `Repositories/` (`CartRepository.cs` 14.1, `CategoryRepository.cs` 7.2, `OrderRepository.cs` 15.1, `ProductRepository.cs` 7.2, `UserRepository.cs` 14.1).
- **IbnSina (API):** `Controllers/` (`AdminOrdersController.cs` 15.1, `AdminProductsController.cs` 7.2, `AuthController.cs` 14.1, `CartController.cs` 14.1, `CategoriesController.cs` 7.2, `OrdersController.cs` 15.1, `ProductsController.cs` 7.2, `UsersController.cs` 14.1); `Extensions/` (`ClaimsPrincipalExtensions.cs` 14.1); `wwwroot/` (`swagger-auto-auth.js` 14.1, `images/products/`); `appsettings.json` & `Program.cs` (14.1).

*End of PROJECT_CONTEXT.md*