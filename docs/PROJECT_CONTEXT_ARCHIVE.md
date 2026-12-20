# PROJECT_CONTEXT.md

**Purpose of this file:** a complete record of everything built, decided and explained so far in a long tutoring conversation, written so that **any AI agent (or human) can read it and continue helping this learner correctly**, without having seen the original chat.

**Last updated:** 14 December 2026 (new: Section 17.11, B1.9 delivered by the other assistant, three small review fixes applied, Postman collection green, demo data script deliberately not run yet; earlier: B1.5 to B1.8 in 17.10, Sections 14 to 16).

**How to use it (for an AI agent):**
1. Read **Section 1** first. It describes the learner and *how* they must be taught. Ignoring it will frustrate them.
2. Read **Section 2** for the big picture and the current status.
3. The active work is the **Ibn Sina API (Sections 7, 14, 15, 17)** and the planned **Flutter Android app (Section 16)**. Section 16 also **corrects earlier assumptions** (customers are individuals, not pharmacies). Sections 4 to 6 are earlier, finished work that still teaches useful patterns. **Code blocks in 7.4, 14.7 and 15.7 are kept current in place.** Section 17.4 repeats the **full current version of every file changed in Batch 1** (and 17.3 tells you in which section the current code of every file in the solution lives). If two blocks ever disagree, the one in the **newest section wins**.
4. **Section 8** is the roadmap. **Section 10** lists the do's and don'ts for future help.

---

## Table of contents

1. The learner and how to teach them
2. Big picture, timeline and current status
3. Technology and environment facts
4. Phase A: OOP School Management System (C#)
5. Phase B: Data Structures session and the DataStructuresLab project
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
17. Backend Batch 1 (images, stock status, pagination, profile, UTC dates, cart details): progress, full current code, remaining steps (B1.1 to B1.8 done, B1.9 next)

---

## 1. The learner and how to teach them

**Who:** a recent graduate doing an internship, new to backend development. They studied mostly **C++** at university (and some Java), but have forgotten much of it. They are **new to C#, .NET, ASP.NET Core, REST, SQL Server and Entity Framework**. They use the **Claude mobile app**, so long answers are hard to read, and they copy and type code by hand into **Visual Studio 2022**.

**What they asked for, repeatedly:**
- **Simple and straight.** "No unnecessary complex stuff, no weird stuff." They do **not** want the perfect, most advanced solution. They want an easy-to-understand one.
- **Line-by-line explanations** of every piece of code, including what keywords such as `public`, `?`, `=>`, `async`, `record` and `_age` mean, and **why** each design choice was made, plus **easier alternatives**.
- **Step by step.** Give one small step, let them build and confirm "0 errors", then continue. They report results ("Build succeeded", "4 succeeded, 0 failed") and say "next" or "continue".
- To **type the code themselves** to learn, rather than receiving a zip. Zips were given as a convenience, but they prefer file-by-file instructions with the full file contents.
- **Clean code and SOLID**, but kept light. Only apply what fits. Dependency inversion is used only where Clean Architecture needs it.
- They get overwhelmed easily ("I am kinda lost bro"). Reassure them briefly, then give the next concrete action.
- They sometimes swear when frustrated. Do not mirror it. Stay calm, warm and concrete.

**Teaching style that worked:**
1. Answer the direct question first (for example, "Is `IbnSina` a fine project name?" then "Yes").
2. Give a **real-life analogy** (restaurant: frontend is the dining room, backend is the kitchen, the repository is the storage room).
3. Show **complete file contents** (not fragments) unless the change is tiny, and say exactly *where* to put snippets.
4. After the code, explain each non-obvious line in bullets.
5. End with a **verification step** ("Press Ctrl+Shift+B, you should see 0 errors") and a clear next step.
6. When they paste an error, ask for the **exact message** and fix only that.
7. Say what is **unverified**. The assistant had **no .NET SDK** available, so none of the code was compiled by the assistant. The learner's own builds were the verification.

**Working with several assistants:** the learner now alternates between this assistant and another one (usage limits) and may paste the other assistant's replies. Verify them against this file and the real code, keep the step numbering used in Section 17 (B1.1, B1.2, ...), and never redo a step that is recorded as done. The learner is a **Flutter beginner** and plans to use the **Antigravity agent** to write the Flutter code from the plan.

**Things to avoid:** big-bang answers with many unrelated steps, unexplained jargon, premature advanced patterns (MediatR, CQRS, AutoMapper, generic repositories, unit of work), and assuming knowledge of C# syntax.

---

## 2. Big picture, timeline and current status

### Timeline (in order)

1. **OOP exercise** (C#/.NET School Management System). Built file by file. The learner ran everything and confirmed "it works".
2. **Understanding guide #1** (a Claude Doc) explaining the OOP project line by line and how files connect.
3. **Data Structures PDF** (Session 3: arrays, linked lists, stacks, queues, trees, hash maps, sets). The assistant produced `DataStructuresLab`, a C# console project with one runnable example per structure.
4. **Backend Session 9** slides (pptx, then PDF with images). The first backend session of the internship: HTTP, REST, client-server, seed data, and the lab "design the Products API spec". The assistant wrote a **study guide + draft spec** (Claude Doc #2).
5. The learner revealed the **real project: an "Ibn Sina" pharma app**. Pharmacies buy products from providers. Products are **medicines and also cosmetics** (shampoos, creams), not only medicine.
6. The learner created a **Visual Studio 2022 ASP.NET Core Web API** project, chose **.NET 7** (Visual Studio only offered 6.0 and 7.0), and decided to **build the endpoints**, not only the spec. They asked for an easy **Clean Architecture** solution.
7. Step-by-step build: **Domain**, then **Application**, then **Infrastructure**, then **API** (controllers, `Program.cs`, `appsettings.json`).
8. Database: first a generic seed script, then replaced by a **pharma and cosmetics** script (`IbnSinaDatabase.sql`).
9. The learner asked for **POST, PUT and DELETE** as well, "because other people did them". These were added (soft delete for products).
10. This file (`PROJECT_CONTEXT.md`) was requested and written.
11. The learner uploaded the **Session 2 PDF** (course "Session 10": connect SQL + Products API) and an AI-written explanation of the ER diagram. The learner reported that the connection string, SQL database, Swagger run and the GET/POST/DELETE endpoints were probably already done. The assistant reviewed the deck against the code (coverage check in Section 13.3) and this file was updated.
12. The learner confirmed Swagger GET/POST/PUT/DELETE worked, asked how to run SQL again (answered, 13.9), reported "Undocumented" status codes in Swagger and asked about the soft delete, dependency injection and error handling (answered and fixed, 13.10).
13. The learner uploaded the **Session 3 PDF** (course "Session 11": Auth + Cart CRUD). Requests: understand and implement it, learn cURL, cart means "my cart only", **admin assigns roles**, **refresh token if easy**, **token expiry**, Swagger setup for auth, the project is on **GitHub**. The assistant planned and delivered it in steps (Section 14).
14. The learner asked whether to stay on **.NET 7** (answered in 14.13: stay for now).
15. The learner built the SQL tables, Domain, Application, Infrastructure and API for **Auth** and reported **"everything works"**. The assistant then delivered the **Cart**. The learner will test the Cart later. This file was updated with Section 14.
16. The learner reported that **most Cart tests ran and all worked**, uploaded the **Session 4 PDF** (course "Session 12": Orders + Postman E2E) and asked for it to be built, simply, with this file updated.
17. The assistant created `IbnSinaOrders.sql`, the Orders code, and a shared **Postman collection and environment** (Section 15). One assistant reply was cut off before the code appeared; the learner asked to continue and receive the Orders code. The learner has not reported Orders or Postman results yet.
18. The learner protected the **Product and Category write endpoints with the Admin role** on their own, and uploaded `PLAN_1_.md` (a Flutter Android app plan) and an HTML **design system**. The assistant reviewed both thoroughly (16.5) and started the backend work the plan requires.
19. **Backend Batch 1:** B1.1 SQL script (ImageUrl, Phone, Address, CHECK constraints) run by the learner and verified; B1.2 and B1.3 (ImageUrl through the layers, `wwwroot` static files) were guided by another assistant while this one was unavailable; B1.4 (stock status, `PUT` no longer overwrites stock, 409 on concurrent edits) by this assistant. The learner built each step with 0 errors and `GET /api/Products` works. See Section 17.
20. The learner asked for this file to be updated with **all** new code and files (full files, not only the small changes). Done in this update.
21. **13 Dec 2026:** the learner uploaded `BATCH1_UPDATE_B1_5-B1_8.md` (written by the other assistant) reporting **B1.5 pagination, B1.6 phone/address and `PUT /api/Auth/me`, B1.7 UTC dates, B1.8 cart details as DONE and built with 0 errors**. This assistant recorded them (Section 17.10), replaced the affected code everywhere in this file and updated the plan notes. B1.8 differs from the earlier spec (our version is the truth).
22. **14 Dec 2026:** the other assistant delivered **B1.9** (`IbnSinaDemoData.sql` and a 36-request Postman collection). This assistant reviewed both and **did not write a competing version**. The learner applied three small review fixes (#5 `UseHttpsRedirection` only outside Development, #3 search trim only, #1 hidden products cannot be updated in the cart), **imported and ran the Postman collection ("everything is good")**, and **did not run the demo data script** ("the current database just works"). Recorded in 17.11.

### Current status (important)

| Item | Status |
|---|---|
| School Management OOP project | Done and confirmed working by the learner. |
| DataStructuresLab | Delivered as a zip. The learner studied the PDF and was to type the examples. Not confirmed run. |
| Solution with 4 projects (Domain, Application, Infrastructure, IbnSina API) | Created by the learner, builds succeeded. |
| Domain entities (Step 1) | Built, 0 errors (learner confirmed). |
| Application: DTOs, interfaces, services, read-only version (Step 2) | Built, no errors (learner confirmed). |
| Infrastructure: `AppDbContext`, repositories, read-only version (Step 3) | Built: "2 succeeded, 0 failed, 2 up-to-date" (learner confirmed). |
| API project: controllers, `Program.cs`, `appsettings.json` (Step 4) | Code **given**. **Learner confirmed on 23 Nov: Swagger runs against the database and `GET /api/Products`, `GET /api/Products/{id}` and `?search=` work.** |
| Database | The learner has **LocalDB** (two instances visible: `(localdb)\MSSQLLocalDB` and `(localdb)\ProjectModels`, version 15.0.4153 = SQL Server 2019). The pharma script was **given**. The learner ran `IbnSinaDatabase.sql` (once, with `master` selected in the editor, which is harmless because the script runs `USE IbnSinaPharma`). **The instructor's own `CreateDatabase.sql` has NOT been received** (confirmed 23 Nov), so the learner's database is the stand-in script. |
| POST/PUT/DELETE (write endpoints) | Code **given** (Application, Infrastructure, API). GET endpoints confirmed working. **Products:** POST (201), PUT (200, change visible in GET and SQL) and DELETE (204, soft delete) confirmed working by the learner. **Categories:** POST (201) and PUT confirmed, DELETE not yet tested. |
| Session 2 PDF requirements (list, search, filter, detail, categories, connection string, DTOs) | **All covered by the code given** (see the checklist in 13.3). One open decision: whether to add `isActive` to the DTOs. |
| Session 3 PDF (course Session 11): Auth (register, login, me, refresh, logout), Users (admin roles) | Code delivered and **learner reported everything works** (details in 14.3). |
| Cart (CRUD, scoped to the token user) | Learner ran **most tests on 30 Nov and all worked**. |
| Orders (checkout with a transaction, my orders, order details), `IbnSinaOrders.sql`, `RowVersion` stock safety | Code and SQL delivered (Section 15). The solution has since built with 0 errors repeatedly (learner, 10 Dec) but **Orders endpoint and Postman results were not reported**. The SQL script must be run before starting the updated API. |
| Shared Postman collection + environment | **36 requests after B1.9** (Section 15.9, 17.11). **Imported and run by the learner on 14 Dec, "everything is good".** |
| Products and Categories write endpoints | **Now Admin-only** (learner-reported, 10 Dec 2026; final files not seen by the assistant). |
| Flutter app plan + design system (Section 16) | Reviewed. App not started. |
| Backend Batch 1: B1.1 to B1.8 (Section 17) | **Done and built (0 errors).** Confirmed by the learner: `GET /api/Products` works, `GET /api/Auth/me` returns `createdAt` with a trailing `Z`, the cart shows the new fields. Detailed Swagger tests for B1.5, B1.6, B1.8 (hidden product, low stock) not reported yet. |
| Backend Batch 1: B1.9 (demo data, demo accounts, Postman update) | **Delivered by the other assistant (14 Dec). Postman part DONE: collection imported, run, "everything is good" (learner).** The **demo data script was deliberately NOT run** (the learner keeps the current database for now: 7 categories incl. Antibiotics, 18 active products plus 1 hidden). Demo accounts not reported. |
| Review fixes #5, #3, #1 (Program.cs `UseHttpsRedirection`, search trim, hidden product in `PUT /api/Cart/{id}`) | **Applied by the learner** (14 Dec), working. Details in 17.11. |

**The next expected message from the learner:** the decision on **when to run `IbnSinaDemoData.sql`** (needed before the Flutter Home screen is shown with 25 products, a second page, and Low/OutOfStock badges), whether the demo accounts exist, then the start of **Flutter F1** (project, theme, shared widgets). Still open: the `wwwroot` image check and the Orders and Postman results from Section 15 (the Postman run is now reported green), the instructor's `CreateDatabase.sql` (never received), the owner decisions in 16.5 C.

---

## 3. Technology and environment facts

- **IDE:** Visual Studio 2022 (an older update: it only offered .NET 6.0 and 7.0). The learner chose **.NET 7** and was advised on 29 Nov 2026 to **keep it for now** (decision record in 14.13: .NET 6 and 7 are out of support, .NET 8 and 9 ended support on 10 Nov 2026, .NET 10 is the current LTS and reportedly needs Visual Studio 2026). The team should confirm the version with the instructor. Acceptable for learning, not for production.
- **NuGet packages in use (all on the 7.x line where applicable):** Infrastructure: `Microsoft.EntityFrameworkCore.SqlServer` 7.x, `BCrypt.Net-Next` (latest stable), `System.IdentityModel.Tokens.Jwt` **6.35.0**. API: `Microsoft.AspNetCore.Authentication.JwtBearer` 7.x, `Swashbuckle.AspNetCore` 6.x. Application and Domain have no packages.
- **Phase 2 stack (planned, not started):** Flutter (Android, portrait), `provider` for state, `dio` or `http` for the API, Nunito font (bundle the files), Material icons only, plain-`http` development address on the local network, images served by the API from `wwwroot/images/products/` (the app builds the full address from the API address plus the stored path). Details in Section 16.
- **`wwwroot`:** the standard ASP.NET Core folder of public static files. Enabled with `app.UseStaticFiles();` (after `UseHttpsRedirection`). Everything in it is public. Keep product photos around 600 by 600 px and under 100 KB each.
- **Language:** C# with **implicit usings** and **nullable reference types** enabled (default in the templates). That is why code uses `string?` and `= ""` defaults.
- **Framework:** ASP.NET Core Web API (controllers, not minimal APIs).
- **ORM:** Entity Framework Core. **The version must match the .NET version**, so on .NET 7 install `Microsoft.EntityFrameworkCore.SqlServer` **7.x**, not the newest.
- **Swagger:** `Swashbuckle.AspNetCore` (6.x on .NET 7) if the template did not include it.
- **Database:** SQL Server LocalDB, `(localdb)\MSSQLLocalDB`, database `IbnSinaPharma`.
- **Testing:** Swagger UI first. **Postman** is used by the course in Session 12 (end-to-end).
- **Course context:** "Intern Online Orders" is the training project name used in the slides (sessions 9 to 12). The learner's real/side project is **Ibn Sina pharma**. They mapped the same design onto it.
- **Solution layout and names (exact):** projects `Domain`, `Application`, `Infrastructure` (class libraries) and `IbnSina` (ASP.NET Core Web API). Namespaces: `Domain.Entities`, `Application.DTOs`, `Application.Interfaces`, `Application.Services`, `Infrastructure.Data`, `Infrastructure.Repositories`, `IbnSina.Controllers`.
- **No .NET SDK was available to the assistant**, so nothing was compiled by it.

---
## 4. Phase A: OOP School Management System (C#)

### 4.1 The exercise (as given to the learner)

Build a School Management System in C#/.NET demonstrating OOP.

- Classes: `Person`, `Student`, `Teacher`, `Course`, `Department`, `School`.
- **Encapsulation** with validation (Age > 0, Salary > 0, Grade 0 to 100).
- **Inheritance:** `Student` and `Teacher` inherit from `Person`.
- **Abstraction:** `Person` is abstract with an abstract `GetRole()`.
- **Interface:** `ILoggable` with `Log()`, implemented by `Student`, `Teacher`, `Course`.
- **Polymorphism:** override `DisplayInfo()` in `Student` and `Teacher`.
- **Overloading:** several `AddStudent()` methods in `Course`.
- **Composition:** `School` contains collections of students, teachers and courses.
- **Collections:** `List`, `Dictionary`, `HashSet`.
- Default and parameterized constructors. **Static** members (`TotalStudents`, `TotalTeachers`). An **enum** `DepartmentType`. **Exception handling** for invalid grades. **LINQ** (filter, sort, average, top students, search by ID). Override `ToString()` in `Student`, `Teacher`, `Course`.
- **Bonus:** `IComparable` (sort students by grade), `IEnumerable` in `School`, JSON save/load, a console menu (Add Student, Add Teacher, Add Course, Register Student, Show Students, Show Teachers, Search Student, Delete Student, Exit).
- **Checklist:** class, object, constructor, property, encapsulation, inheritance, polymorphism, abstraction, interface, virtual/override, overloading, static, enum, collections, dictionary, exception handling, LINQ, composition, `ToString()`.

### 4.2 File layout (one class per file)

```
SchoolManagement/
  Program.cs
  SchoolManagement.csproj
  Enums/DepartmentType.cs
  Interfaces/ILoggable.cs
  Models/Person.cs
  Models/Student.cs
  Models/Teacher.cs
  Models/Course.cs
  Models/Department.cs
  Models/School.cs
  Services/JsonStorage.cs
```

Every file uses the **file-scoped namespace** `namespace SchoolManagement;`, even inside folders, so no file needs a `using` line to see another file. The csproj targets `net8.0` with `ImplicitUsings` and `Nullable` enabled.

### 4.3 Design choices and the easier alternatives

| Choice | Why | Easier alternative (and what is lost) |
|---|---|---|
| Validation in **property setters** | The rule can never be bypassed, wherever the value is set. Satisfies the encapsulation requirement. | Check only in the menu: shorter, but `student.Grade = 500` elsewhere would be accepted. |
| Old-style `get { return _age; }` instead of `get => _age;` | The learner found the arrow form "sophisticated". Both are identical. | The C++ style `GetAge()/SetAge()`: works, but it is not idiomatic C#. |
| Constructors assign to the **property** (`Age = age`), not the field | So validation also runs during construction. | Assigning `_age` directly skips the check. |
| Counter increment is the **last line** of constructors | If validation throws, the object is never created, and the counter is not incremented. | Incrementing first would count invalid objects. |
| `Person` is **abstract** | Shared data and code live in one place, nobody can create a plain `Person`. | An `IPerson` interface cannot hold shared code. One class with a role string loses inheritance and polymorphism. |
| `School` owns the lists (**composition**); `AddStudent` lives in `School` | A single `Student` does not know about other students. Rule: *put a method in the class that owns the data it works on.* | A static list inside `Student`: global state, no two schools, harder JSON and testing. |
| Lists are **private** with `IReadOnlyList` views | Outside code can read but must go through `AddStudent`, `DeleteStudent` etc., so the rules are applied. | Public `List<T>`: much shorter, but anyone can break the rules. |
| `Course` uses both a `List<Student>` and a `HashSet<int>` of ids | The HashSet refuses duplicates in one step (`Add` returns false). Required by the exercise. | List only plus `Any(s => s.Id == id)`: simpler, one collection. |
| `Dictionary<DepartmentType, Department>` in `School` | Looks up a department by enum key. Required by the exercise. | Skip `Department` and filter teachers by the enum with LINQ. |
| **Exceptions** for invalid data; **bool results** for "normal" outcomes | `DeleteStudent` returns bool because "not found" is normal. `RegisterStudent` throws because the request was wrong. | Everything as bool plus messages: simpler, but loses the reason. |
| `JsonStorage` is a **separate static class** with `CourseData`/`SchoolData` DTOs | Single responsibility. Courses are saved as **student ids** and re-linked on load, so loaded courses point to the *same* student objects. | Serializing `School` directly: duplicates students inside courses after loading. |
| Menu in `Program.cs` using **top-level statements and local functions** | Fewest files and concepts. | A `ConsoleMenu` class plus a `ConsoleInput` helper class is the cleaner design (recommended later, not applied). |
| `TryParse` input helpers (`ReadInt`, `ReadDouble`, `ReadDepartment`) | No crash on typing "abc". | `int.Parse(Console.ReadLine())`: shorter, crashes on bad input. |

**SOLID in this project:** S (each class has one job), O (new person types are new classes), L (a `Student` works wherever a `Person` is expected), I (`ILoggable` is tiny). D (dependency inversion) was deliberately **not** applied here.

### 4.4 The full code

#### `Enums/DepartmentType.cs`

```csharp
namespace SchoolManagement;

public enum DepartmentType
{
    Science,
    Math,
    Languages,
    Arts
}
```

#### `Interfaces/ILoggable.cs`

```csharp
namespace SchoolManagement;

public interface ILoggable
{
    void Log();
}
```

#### `Models/Person.cs`

```csharp
namespace SchoolManagement;

// Abstract: you cannot do "new Person()". Only Student and Teacher can be created.
public abstract class Person
{
    private int _age;

    public int Id { get; set; }
    public string Name { get; set; } = "";

    public int Age
    {
        get { return _age; }
        set
        {
            if (value <= 0)
                throw new ArgumentException("Age must be greater than 0.");
            _age = value;
        }
    }

    // Default constructor
    protected Person() { }

    // Parameterized constructor
    protected Person(int id, string name, int age)
    {
        Id = id;
        Name = name;
        Age = age; // goes through the property, so validation runs
    }

    // Every child class MUST implement this
    public abstract string GetRole();

    // Children CAN override this
    public virtual void DisplayInfo()
    {
        Console.WriteLine($"[{GetRole()}] ID: {Id}, Name: {Name}, Age: {Age}");
    }
}
```

#### `Models/Student.cs`

```csharp
namespace SchoolManagement;

public class Student : Person, ILoggable, IComparable<Student>
{
    private double _grade;

    // Static: one value shared by ALL students (counts students created)
    public static int TotalStudents { get; private set; }

    public double Grade
    {
        get { return _grade; }
        set
        {
            if (value < 0 || value > 100)
                throw new ArgumentOutOfRangeException(nameof(value), "Grade must be between 0 and 100.");
            _grade = value;
        }
    }

    public Student()
    {
        TotalStudents++;
    }

    public Student(int id, string name, int age, double grade)
        : base(id, name, age)
    {
        Grade = grade;
        TotalStudents++;
    }

    public override string GetRole()
    {
        return "Student";
    }

    public override void DisplayInfo()
    {
        base.DisplayInfo();
        Console.WriteLine($"   Grade: {Grade}");
    }

    public void Log()
    {
        Console.WriteLine($"[LOG] Student '{Name}' (ID {Id}) was accessed.");
    }

    // Lets us do students.Sort() -> sorts by grade, lowest first
    public int CompareTo(Student? other)
    {
        if (other == null) return 1;
        return Grade.CompareTo(other.Grade);
    }

    public override string ToString()
    {
        return $"{Name} (ID {Id}, Grade {Grade})";
    }
}
```

#### `Models/Teacher.cs`

```csharp
namespace SchoolManagement;

public class Teacher : Person, ILoggable
{
    private double _salary;

    public static int TotalTeachers { get; private set; }

    public DepartmentType Department { get; set; }

    public double Salary
    {
        get { return _salary; }
        set
        {
            if (value <= 0)
                throw new ArgumentException("Salary must be greater than 0.");
            _salary = value;
        }
    }

    public Teacher()
    {
        TotalTeachers++;
    }

    public Teacher(int id, string name, int age, double salary, DepartmentType department)
        : base(id, name, age)
    {
        Salary = salary;
        Department = department;
        TotalTeachers++;
    }

    public override string GetRole()
    {
        return "Teacher";
    }

    public override void DisplayInfo()
    {
        base.DisplayInfo();
        Console.WriteLine($"   Department: {Department}, Salary: {Salary}");
    }

    public void Log()
    {
        Console.WriteLine($"[LOG] Teacher '{Name}' (ID {Id}) was accessed.");
    }

    public override string ToString()
    {
        return $"{Name} (ID {Id}, {Department})";
    }
}
```

#### `Models/Course.cs`

```csharp
namespace SchoolManagement;

public class Course : ILoggable
{
    private readonly List<Student> _students = new List<Student>();
    private readonly HashSet<int> _studentIds = new HashSet<int>(); // HashSet = no duplicates

    public int Id { get; set; }
    public string Name { get; set; } = "";

    // Read-only view: outside code can look but not modify the list directly
    public IReadOnlyList<Student> Students
    {
        get { return _students; }
    }

    public Course() { }

    public Course(int id, string name)
    {
        Id = id;
        Name = name;
    }

    // Overload 1: add one student. Returns false if already enrolled.
    public bool AddStudent(Student student)
    {
        if (!_studentIds.Add(student.Id))
            return false;

        _students.Add(student);
        return true;
    }

    // Overload 2: add many students at once
    public void AddStudent(List<Student> students)
    {
        foreach (Student student in students)
            AddStudent(student);
    }

    public bool RemoveStudent(int studentId)
    {
        Student? student = _students.FirstOrDefault(s => s.Id == studentId);
        if (student == null)
            return false;

        _students.Remove(student);
        _studentIds.Remove(studentId);
        return true;
    }

    public void Log()
    {
        Console.WriteLine($"[LOG] Course '{Name}' (ID {Id}) was accessed.");
    }

    public override string ToString()
    {
        return $"{Name} (ID {Id}, {_students.Count} students)";
    }
}
```

#### `Models/Department.cs`

```csharp
namespace SchoolManagement;

public class Department
{
    private readonly List<Teacher> _teachers = new List<Teacher>();

    public DepartmentType Type { get; }

    public IReadOnlyList<Teacher> Teachers
    {
        get { return _teachers; }
    }

    public Department(DepartmentType type)
    {
        Type = type;
    }

    public void AddTeacher(Teacher teacher)
    {
        _teachers.Add(teacher);
    }
}
```

#### `Models/School.cs`

```csharp
using System.Collections;

namespace SchoolManagement;

// IEnumerable<Student> lets you write: foreach (Student s in school)
public class School : IEnumerable<Student>
{
    // Composition: the School "owns" these collections
    private readonly List<Student> _students = new List<Student>();
    private readonly List<Teacher> _teachers = new List<Teacher>();
    private readonly List<Course> _courses = new List<Course>();
    private readonly Dictionary<DepartmentType, Department> _departments = new Dictionary<DepartmentType, Department>();

    public string Name { get; set; }

    public IReadOnlyList<Student> Students { get { return _students; } }
    public IReadOnlyList<Teacher> Teachers { get { return _teachers; } }
    public IReadOnlyList<Course> Courses { get { return _courses; } }

    public School(string name)
    {
        Name = name;

        // Create one Department for each value in the enum
        foreach (DepartmentType type in Enum.GetValues<DepartmentType>())
            _departments[type] = new Department(type);
    }

    // ---------- Add / Delete ----------

    public void AddStudent(Student student)
    {
        if (FindStudentById(student.Id) != null)
            throw new InvalidOperationException($"A student with ID {student.Id} already exists.");

        _students.Add(student);
    }

    public void AddTeacher(Teacher teacher)
    {
        if (_teachers.Any(t => t.Id == teacher.Id))
            throw new InvalidOperationException($"A teacher with ID {teacher.Id} already exists.");

        _teachers.Add(teacher);
        _departments[teacher.Department].AddTeacher(teacher);
    }

    public void AddCourse(Course course)
    {
        if (FindCourseById(course.Id) != null)
            throw new InvalidOperationException($"A course with ID {course.Id} already exists.");

        _courses.Add(course);
    }

    public void RegisterStudent(int studentId, int courseId)
    {
        Student? student = FindStudentById(studentId);
        if (student == null)
            throw new InvalidOperationException($"No student with ID {studentId}.");

        Course? course = FindCourseById(courseId);
        if (course == null)
            throw new InvalidOperationException($"No course with ID {courseId}.");

        if (!course.AddStudent(student))
            throw new InvalidOperationException($"{student.Name} is already in {course.Name}.");
    }

    public bool DeleteStudent(int studentId)
    {
        Student? student = FindStudentById(studentId);
        if (student == null)
            return false;

        _students.Remove(student);

        // Also remove the student from every course
        foreach (Course course in _courses)
            course.RemoveStudent(studentId);

        return true;
    }

    // ---------- LINQ queries ----------

    public Student? FindStudentById(int id)
    {
        return _students.FirstOrDefault(s => s.Id == id);
    }

    public Course? FindCourseById(int id)
    {
        return _courses.FirstOrDefault(c => c.Id == id);
    }

    public List<Student> SearchStudentsByName(string text)
    {
        return _students
            .Where(s => s.Name.Contains(text, StringComparison.OrdinalIgnoreCase))
            .ToList();
    }

    public List<Student> GetStudentsAbove(double minGrade)
    {
        return _students.Where(s => s.Grade >= minGrade).ToList();
    }

    public List<Student> GetStudentsSortedByGrade()
    {
        return _students.OrderByDescending(s => s.Grade).ToList();
    }

    public List<Student> GetTopStudents(int count)
    {
        return _students.OrderByDescending(s => s.Grade).Take(count).ToList();
    }

    public double GetAverageGrade()
    {
        if (_students.Count == 0)
            return 0;

        return _students.Average(s => s.Grade);
    }

    // ---------- IEnumerable ----------

    public IEnumerator<Student> GetEnumerator()
    {
        return _students.GetEnumerator();
    }

    IEnumerator IEnumerable.GetEnumerator()
    {
        return GetEnumerator();
    }
}
```

#### `Services/JsonStorage.cs`

```csharp
using System.Text.Json;

namespace SchoolManagement;

// Only job: save a School to a file and load it back
public static class JsonStorage
{
    // Simple "plain data" classes used only for the file
    public class CourseData
    {
        public int Id { get; set; }
        public string Name { get; set; } = "";
        public List<int> StudentIds { get; set; } = new List<int>();
    }

    public class SchoolData
    {
        public string Name { get; set; } = "";
        public List<Student> Students { get; set; } = new List<Student>();
        public List<Teacher> Teachers { get; set; } = new List<Teacher>();
        public List<CourseData> Courses { get; set; } = new List<CourseData>();
    }

    public static void Save(School school, string filePath)
    {
        var data = new SchoolData
        {
            Name = school.Name,
            Students = school.Students.ToList(),
            Teachers = school.Teachers.ToList(),
            Courses = school.Courses.Select(c => new CourseData
            {
                Id = c.Id,
                Name = c.Name,
                StudentIds = c.Students.Select(s => s.Id).ToList()
            }).ToList()
        };

        var options = new JsonSerializerOptions { WriteIndented = true };
        File.WriteAllText(filePath, JsonSerializer.Serialize(data, options));
    }

    public static School Load(string filePath)
    {
        string json = File.ReadAllText(filePath);
        SchoolData data = JsonSerializer.Deserialize<SchoolData>(json) ?? new SchoolData();

        var school = new School(data.Name);

        foreach (Student student in data.Students)
            school.AddStudent(student);

        foreach (Teacher teacher in data.Teachers)
            school.AddTeacher(teacher);

        foreach (CourseData courseData in data.Courses)
        {
            var course = new Course(courseData.Id, courseData.Name);
            foreach (int studentId in courseData.StudentIds)
            {
                Student? student = school.FindStudentById(studentId);
                if (student != null)
                    course.AddStudent(student);
            }
            school.AddCourse(course);
        }

        return school;
    }
}
```

#### `Program.cs`

```csharp
using SchoolManagement;

const string FilePath = "school.json";

School school = new School("My School");

if (File.Exists(FilePath))
{
    try
    {
        school = JsonStorage.Load(FilePath);
        Console.WriteLine("Data loaded from school.json");
    }
    catch (Exception ex)
    {
        Console.WriteLine($"Could not load saved data: {ex.Message}");
    }
}

bool running = true;
while (running)
{
    ShowMenu();
    string choice = Console.ReadLine() ?? "";

    try
    {
        switch (choice)
        {
            case "1": AddStudent(); break;
            case "2": AddTeacher(); break;
            case "3": AddCourse(); break;
            case "4": RegisterStudent(); break;
            case "5": ShowStudents(); break;
            case "6": ShowTeachers(); break;
            case "7": SearchStudent(); break;
            case "8": DeleteStudent(); break;
            case "9":
                JsonStorage.Save(school, FilePath);
                Console.WriteLine("Data saved. Goodbye!");
                running = false;
                break;
            default:
                Console.WriteLine("Invalid choice.");
                break;
        }
    }
    catch (ArgumentException ex)          // bad age, grade, salary
    {
        Console.WriteLine($"Invalid value: {ex.Message}");
    }
    catch (InvalidOperationException ex)  // duplicate ID, not found, etc.
    {
        Console.WriteLine($"Error: {ex.Message}");
    }
}

// ---------------- Menu actions ----------------

void ShowMenu()
{
    Console.WriteLine();
    Console.WriteLine($"=== {school.Name} ===");
    Console.WriteLine("1. Add Student");
    Console.WriteLine("2. Add Teacher");
    Console.WriteLine("3. Add Course");
    Console.WriteLine("4. Register Student in Course");
    Console.WriteLine("5. Show Students");
    Console.WriteLine("6. Show Teachers");
    Console.WriteLine("7. Search Student");
    Console.WriteLine("8. Delete Student");
    Console.WriteLine("9. Save and Exit");
    Console.Write("Choose: ");
}

void AddStudent()
{
    int id = ReadInt("ID: ");
    string name = ReadText("Name: ");
    int age = ReadInt("Age: ");
    double grade = ReadDouble("Grade (0-100): ");

    school.AddStudent(new Student(id, name, age, grade));
    Console.WriteLine("Student added.");
}

void AddTeacher()
{
    int id = ReadInt("ID: ");
    string name = ReadText("Name: ");
    int age = ReadInt("Age: ");
    double salary = ReadDouble("Salary: ");
    DepartmentType department = ReadDepartment();

    school.AddTeacher(new Teacher(id, name, age, salary, department));
    Console.WriteLine("Teacher added.");
}

void AddCourse()
{
    int id = ReadInt("Course ID: ");
    string name = ReadText("Course name: ");

    school.AddCourse(new Course(id, name));
    Console.WriteLine("Course added.");
}

void RegisterStudent()
{
    int studentId = ReadInt("Student ID: ");
    int courseId = ReadInt("Course ID: ");

    school.RegisterStudent(studentId, courseId);
    Console.WriteLine("Student registered.");
}

void ShowStudents()
{
    if (school.Students.Count == 0)
    {
        Console.WriteLine("No students yet.");
        return;
    }

    foreach (Student student in school.GetStudentsSortedByGrade())
        student.DisplayInfo();

    Console.WriteLine();
    Console.WriteLine($"Total students created: {Student.TotalStudents}");
    Console.WriteLine($"Average grade: {school.GetAverageGrade():F1}");

    Console.WriteLine("Top 3 students:");
    foreach (Student student in school.GetTopStudents(3))
        Console.WriteLine($"  {student}");
}

void ShowTeachers()
{
    if (school.Teachers.Count == 0)
    {
        Console.WriteLine("No teachers yet.");
        return;
    }

    foreach (Teacher teacher in school.Teachers)
        teacher.DisplayInfo();

    Console.WriteLine($"Total teachers created: {Teacher.TotalTeachers}");
}

void SearchStudent()
{
    int id = ReadInt("Student ID: ");
    Student? student = school.FindStudentById(id);

    if (student == null)
    {
        Console.WriteLine("Student not found.");
        return;
    }

    student.Log();
    student.DisplayInfo();
}

void DeleteStudent()
{
    int id = ReadInt("Student ID to delete: ");

    if (school.DeleteStudent(id))
        Console.WriteLine("Student deleted.");
    else
        Console.WriteLine("Student not found.");
}

// ---------------- Input helpers ----------------

string ReadText(string prompt)
{
    Console.Write(prompt);
    return Console.ReadLine() ?? "";
}

int ReadInt(string prompt)
{
    while (true)
    {
        Console.Write(prompt);
        if (int.TryParse(Console.ReadLine(), out int value))
            return value;

        Console.WriteLine("Please enter a whole number.");
    }
}

double ReadDouble(string prompt)
{
    while (true)
    {
        Console.Write(prompt);
        if (double.TryParse(Console.ReadLine(), out double value))
            return value;

        Console.WriteLine("Please enter a number.");
    }
}

DepartmentType ReadDepartment()
{
    while (true)
    {
        Console.Write($"Department ({string.Join(", ", Enum.GetNames<DepartmentType>())}): ");
        string input = Console.ReadLine() ?? "";

        if (Enum.TryParse(input, true, out DepartmentType department) && Enum.IsDefined(department))
            return department;

        Console.WriteLine("Invalid department.");
    }
}
```

#### `SchoolManagement.csproj`

```xml
<Project Sdk="Microsoft.NET.Sdk">

  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>net8.0</TargetFramework>
    <ImplicitUsings>enable</ImplicitUsings>
    <Nullable>enable</Nullable>
  </PropertyGroup>

</Project>
```

### 4.5 Concept to code map

- **Encapsulation:** setters of `Age`, `Grade`, `Salary`; private lists with read-only views.
- **Inheritance:** `Student : Person`, `Teacher : Person`.
- **Abstraction:** `abstract class Person`, `abstract string GetRole()`.
- **Interfaces:** `ILoggable`, `IComparable<Student>` (`CompareTo` compares grades), `IEnumerable<Student>` on `School` (two enumerator methods, the second is the old non-generic one).
- **Polymorphism:** `DisplayInfo()` is `virtual` in `Person` and overridden in both children. `Person.DisplayInfo` calls `GetRole()`, which resolves to the child's version.
- **Overloading:** `Course.AddStudent(Student)` and `Course.AddStudent(List<Student>)`.
- **Static:** `Student.TotalStudents`, `Teacher.TotalTeachers`, `JsonStorage` (static class). *Limitation:* the counters count objects **created**, they never decrease on delete.
- **Collections:** `List` (school/course lists), `HashSet<int>` (course enrollment ids), `Dictionary<DepartmentType, Department>`.
- **LINQ:** `FirstOrDefault` (find by id), `Any` (duplicate check), `Where` (filter and name search), `OrderByDescending` (sort), `Take` (top N), `Average`, `Select` (map to DTOs in `JsonStorage`), `ToList`.
- **Exceptions:** setters throw `ArgumentException` / `ArgumentOutOfRangeException`; `School` throws `InvalidOperationException`; `Program.cs` catches both inside the menu loop.
- **ToString:** overridden in `Student`, `Teacher`, `Course`.

### 4.6 Mistakes and lessons from the chat

- **CS5001 "Program does not contain a static Main method":** the learner's `Program.cs` was empty (unsaved). Fix: put code in `Program.cs` (top-level statements create `Main` automatically) and press Ctrl+S on all files.
- Visual Studio created `DepartmentType` as a **class** with unnecessary `using` lines and the namespace `SchoolManagement.Enum`. It must be an `enum`, and the namespace must be `SchoolManagement` (a namespace ending in `.Enum` clashes with `System.Enum`).
- **Where is `school.json`?** The path has no folder, so it is created in the program's working directory (`bin/Debug/net8.0/` next to the exe). Tip: print `Path.GetFullPath("school.json")`.
- `Student?` vs `Student`: the `?` means nullable. `FirstOrDefault` returns null when nothing matches.
- `using` lines are needed only in files that **write the type name**.

### 4.7 Known imperfections (stated honestly to the learner)

Static counters never decrease. IDs can be negative. Names are not validated. `Log()` is duplicated in three classes. `Department` adds little. Saving only happens on Exit. Enums are saved as numbers in JSON. No tests. `Program.cs` mixes flow, menu actions and input helpers, which should become `ConsoleMenu` + `ConsoleInput` classes in a bigger project.

### 4.8 Extension ideas (if asked)

Add a `Staff` class inheriting `Person`. Add "search by name" and "students above grade X" menu options (methods already exist in `School`). Add `Phone` validation to `Person`. Move the menu into `ConsoleMenu`. Save after every change. Add xUnit tests for the validation rules.

---

## 5. Phase B: Data Structures session and the DataStructuresLab project

### 5.1 What the PDF ("Data Structures", Session 3, algorithm analysis) taught

Core idea: **a data structure is a layout plus rules, and the layout decides the cost.** There is no best structure, only the best fit for the operation you do most. Memory has two shapes: **contiguous** (arrays: fast to read by position, expensive to reshape) and **linked** (nodes with pointers: cheap to splice once you hold the node, no indexing).

- **Array:** `address = base + index x item_size`, so access is O(1). Insert or delete at the front or middle is O(N) (items shift). Appending is amortized O(1). Growth copies everything into a bigger block, which is why lists double in capacity. Default list in most languages is an array (C# `List<T>`).
- **Linked list:** reaching item i costs i hops, O(N). Inserting after a node you already hold is O(1) (two pointer writes). Finding the spot is still O(N). In practice arrays win about 90% of the time because of CPU cache behaviour.
- **Stack (LIFO):** push, pop, peek, all O(1). Used for undo, the call stack, bracket matching, depth-first search, expression evaluation.
- **Queue (FIFO):** enqueue, dequeue, O(1) if implemented with a ring buffer or linked list (removing index 0 of an array is O(N)). Used for background jobs, rate limiting and buffers, printing, breadth-first search. Variants: priority queue, deque.
- **Tree (binary search tree):** left < parent < right. Search, insert, delete O(log N) **while balanced**. In-order traversal gives sorted output. Inserting sorted data into a plain BST degenerates into a linked list (O(N)). Self-balancing trees (AVL, Red-Black, B-Tree) fix it. SQL indexes are B-Trees, Java `TreeMap` is Red-Black. Also used for hierarchies (folders, DOM) and tries (autocomplete).
- **Hash map:** hash(key) to bucket index, then array jump, O(1) average. Collisions are normal. Load factor above about 0.75 triggers a resize (O(N) for that insert). Worst case O(N). **Keys must be immutable, and overriding `equals` requires overriding `hashCode`.** Never rely on iteration order.
- **Set:** a hash map without values: uniqueness plus O(1) membership. Set algebra (union, intersection, difference) replaces nested loops. Used for "seen" checks, dedup, permissions, idempotent webhooks, visited nodes.

**Cheat sheet (average case):** array access O(1), search O(N), insert/delete O(N) middle and O(1) end. Linked list access O(N), insert O(1) at a node. Stack/queue O(1) at their open ends. Balanced tree O(log N) for everything and ordered. Hash map and set O(1), unordered.

**Decision guide:** lookup by key or id means hash map. "Have I seen this?" means set. Item number i or loop over everything means array. Most recent thing back means stack. Arrival order means queue. Sorted data, ranges or nesting means tree. Constant splicing at a held node means linked list. Unsure? Start with an array, profile, then swap.

**Four traps:** (1) searching a list inside a loop gives accidental O(N squared) (10k x 50k = 500,000,000 comparisons), so build a set or map once. (2) Removing from the front of an array in a loop (`list.pop(0)`), so use a deque or queue. (3) Mutating an object after using it as a map key. (4) Trusting hash map iteration order.

**Pre-test (the banned-list check) and answers:**
- Q1: worst case is 50,000 comparisons per login (scan the whole list).
- Q2: 10,000 logins per minute x 50,000 = 500,000,000 comparisons per minute.
- Q3: change the banned **list into a set/hash map** (build once, then each check is O(1)).
- Post-test: fixed cost becomes O(1) because hashing jumps straight to the bucket regardless of size. What you give up: ordering (and position access). To show banned users sorted by ban date, use a tree (or a sorted structure).

**Structure Detective cards and defensible C# answers:**
1. Undo last 50 actions: `Stack<T>` (hot operation: get the most recent back; naive list removal from the end is also fine but a stack models intent).
2. Autocomplete as the user types: a **trie** (tree). .NET has no built-in trie. Build one with `Dictionary<char, Node>`. A `SortedSet` prefix range is an alternative.
3. Unique visitors by IP, millions of hits: `HashSet<string>` (naive list `Contains` is O(N) per hit).
4. Notifications oldest-first while new ones arrive: `Queue<T>`.
5. Fetch 12 products by id out of 200,000: `Dictionary<int, Product>` (naive list scan 12 x 200,000).
6. Products priced between 100 and 250, sorted: `SortedSet<T>` with `GetViewBetween`, or a database B-Tree index.

**Rapid-fire answers in the PDF:** back button stack; printer queue; password vs 600M leaked list set; folder tree tree; image pixels array; matching braces stack; DB index on `created_at` tree; blocking duplicate webhooks set; stack trace frames stack; friends-of-friends queue (BFS).

**The "Forfeit" slide** (hidden slide 43): the lowest scorer in Structure Detective picks a penalty (3-minute defence, coffee run, live debug, or "Ship It": refactor a real O(N) lookup to a hash map with before/after timing). Not relevant to code, only to the course culture.

### 5.2 DataStructuresLab (console project, one runnable example per structure)

Created as `DataStructuresLab.zip`. The menu in `Program.cs` runs: 1 Array/List, 2 Linked list, 3 Stack, 4 Queue, 5 Tree, 6 Hash map, 7 Set, 8 pre-test benchmark (List vs HashSet with `Stopwatch`), 9 trap (`List.RemoveAt(0)` vs `Queue.Dequeue`). It targets `net8.0`. **It was not compiled by the assistant**, and it is unconfirmed whether the learner has run it.

Design choices: one static class with a `Run()` method per structure, heavy comments, a tiny console menu, the slides' own numbers (50,000 banned IDs, 10,000 logins) so the benchmark reproduces the lesson. Hand-written `LinkedNode` and `BinarySearchTree` classes show the mechanism, and the built-in types (`LinkedList<T>`, `SortedSet<T>`, `Stack<T>`, `Queue<T>`, `PriorityQueue<T,int>`, `Dictionary`, `HashSet`) show what to use in real code.

#### Full code

#### `Program.cs`

```csharp
using DataStructuresLab;

while (true)
{
    Console.WriteLine();
    Console.WriteLine("=== Data Structures Lab ===");
    Console.WriteLine("1. Array / List");
    Console.WriteLine("2. Linked List");
    Console.WriteLine("3. Stack");
    Console.WriteLine("4. Queue");
    Console.WriteLine("5. Tree");
    Console.WriteLine("6. Hash Map (Dictionary)");
    Console.WriteLine("7. Set (HashSet)");
    Console.WriteLine("8. Pre-test benchmark: List vs HashSet");
    Console.WriteLine("9. Trap: removing from the front");
    Console.WriteLine("0. Exit");
    Console.Write("Choose: ");

    string choice = Console.ReadLine() ?? "";
    Console.WriteLine();

    switch (choice)
    {
        case "1": ArrayDemo.Run(); break;
        case "2": LinkedListDemo.Run(); break;
        case "3": StackDemo.Run(); break;
        case "4": QueueDemo.Run(); break;
        case "5": TreeDemo.Run(); break;
        case "6": HashMapDemo.Run(); break;
        case "7": SetDemo.Run(); break;
        case "8": BenchmarkDemo.RunPreTest(); break;
        case "9": BenchmarkDemo.RunFrontRemovalTrap(); break;
        case "0": return;
        default: Console.WriteLine("Invalid choice."); break;
    }
}
```

#### `DataStructuresLab.csproj`

```xml
<Project Sdk="Microsoft.NET.Sdk">

  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>net8.0</TargetFramework>
    <ImplicitUsings>enable</ImplicitUsings>
    <Nullable>enable</Nullable>
  </PropertyGroup>

</Project>
```

#### `Examples/ArrayDemo.cs`

```csharp
namespace DataStructuresLab;

public static class ArrayDemo
{
    public static void Run()
    {
        Console.WriteLine("=== ARRAY / LIST ===");

        // 1. A real array: fixed size, items sit side by side in memory.
        int[] numbers = { 12, 7, 9, 4, 21 };

        // 2. Read by index = O(1). The computer calculates the address, it does not search.
        Console.WriteLine($"numbers[3] = {numbers[3]}");

        // 3. Insert at the FRONT of an array: every item has to move one slot. O(N).
        int[] bigger = new int[numbers.Length + 1];
        bigger[0] = 99;
        int moves = 0;
        for (int i = 0; i < numbers.Length; i++)
        {
            bigger[i + 1] = numbers[i];   // each old item is copied one slot to the right
            moves++;
        }
        Console.WriteLine($"After inserting 99 at the front: {string.Join(", ", bigger)}");
        Console.WriteLine($"Items moved: {moves} (N items = N moves)");

        // 4. List<int> is an array that grows by itself.
        List<int> list = new List<int> { 12, 7, 9, 4, 21 };
        list.Add(50);          // at the END: O(1) amortised
        list.Insert(0, 99);    // at the FRONT: O(N), same shifting as above
        Console.WriteLine($"List: {string.Join(", ", list)}");
        Console.WriteLine($"Contains 9? {list.Contains(9)}   (O(N): it checks one by one)");

        // 5. Why lists double in size: growing means copying everything into a bigger block.
        List<int> growing = new List<int>();
        int lastCapacity = growing.Capacity;
        Console.WriteLine($"Capacity starts at {lastCapacity}");
        for (int i = 1; i <= 20; i++)
        {
            growing.Add(i);
            if (growing.Capacity != lastCapacity)
            {
                Console.WriteLine($"Added item {i}: capacity {lastCapacity} -> {growing.Capacity} (everything was copied)");
                lastCapacity = growing.Capacity;
            }
        }
    }
}
```

#### `Examples/LinkedListDemo.cs`

```csharp
namespace DataStructuresLab;

// A node = a value + the address of the next node. That is the whole structure.
public class LinkedNode
{
    public int Value;
    public LinkedNode? Next;

    public LinkedNode(int value)
    {
        Value = value;
    }
}

public static class LinkedListDemo
{
    public static void Run()
    {
        Console.WriteLine("=== LINKED LIST ===");

        // Build by hand: 12 -> 7 -> 9 -> 4
        LinkedNode head = new LinkedNode(12);
        head.Next = new LinkedNode(7);
        head.Next.Next = new LinkedNode(9);
        head.Next.Next.Next = new LinkedNode(4);
        Print(head);

        // Access item number 3: there is no index math, we must WALK from the head. O(N).
        LinkedNode current = head;
        int hops = 0;
        while (hops < 3 && current.Next != null)
        {
            current = current.Next;
            hops++;
        }
        Console.WriteLine($"Item at position 3 = {current.Value} (took {hops} hops)");

        // Insert 99 after 7. Finding 7 costs a walk, but the insert itself is only 2 pointer writes.
        LinkedNode seven = Find(head, 7)!;
        LinkedNode newNode = new LinkedNode(99);
        newNode.Next = seven.Next;   // 1. new node points to 9
        seven.Next = newNode;        // 2. 7 points to new node
        Console.WriteLine("After inserting 99 after 7 (nothing was moved):");
        Print(head);

        // The built-in version: LinkedList<T> (a doubly linked list)
        LinkedList<int> builtIn = new LinkedList<int>(new[] { 12, 7, 9, 4 });
        LinkedListNode<int> sevenNode = builtIn.Find(7)!;   // O(N) to find
        builtIn.AddAfter(sevenNode, 99);                    // O(1) once we hold the node
        Console.WriteLine($"Built-in LinkedList<int>: {string.Join(" -> ", builtIn)}");
    }

    private static LinkedNode? Find(LinkedNode head, int value)
    {
        LinkedNode? current = head;
        while (current != null)
        {
            if (current.Value == value)
                return current;
            current = current.Next;
        }
        return null;
    }

    private static void Print(LinkedNode head)
    {
        LinkedNode? current = head;
        while (current != null)
        {
            Console.Write(current.Value + " -> ");
            current = current.Next;
        }
        Console.WriteLine("null");
    }
}
```

#### `Examples/StackDemo.cs`

```csharp
namespace DataStructuresLab;

public static class StackDemo
{
    public static void Run()
    {
        Console.WriteLine("=== STACK (last in, first out) ===");

        // 1. Undo history
        Stack<string> undo = new Stack<string>();
        undo.Push("open file.txt");
        undo.Push("type hello");
        undo.Push("delete line 4");

        Console.WriteLine($"Top of the stack (peek): {undo.Peek()}");
        Console.WriteLine($"Undo -> {undo.Pop()}");   // newest action comes off first
        Console.WriteLine($"Undo -> {undo.Pop()}");
        Console.WriteLine($"Actions left: {undo.Count}");

        // 2. Undo + Redo = two stacks
        Stack<string> redo = new Stack<string>();
        string undone = undo.Pop();   // undo "open file.txt"
        redo.Push(undone);            // remember it so we can redo it
        Console.WriteLine($"Undid '{undone}', redo stack now has {redo.Count} item");

        // 3. Bracket matching: how parsers check your code
        string[] tests = { "{ [ ( ) ] }", "( ( )", "{ ( } )" };
        foreach (string test in tests)
            Console.WriteLine($"'{test}' balanced? {BracketsMatch(test)}");
    }

    private static bool BracketsMatch(string text)
    {
        Stack<char> openers = new Stack<char>();

        foreach (char c in text)
        {
            if (c == '(' || c == '[' || c == '{')
            {
                openers.Push(c);
            }
            else if (c == ')' || c == ']' || c == '}')
            {
                if (openers.Count == 0)
                    return false;               // closer with nothing to match

                char open = openers.Pop();
                if (!IsPair(open, c))
                    return false;               // wrong kind of closer
            }
        }

        return openers.Count == 0;              // leftover openers = broken
    }

    private static bool IsPair(char open, char close)
    {
        return (open == '(' && close == ')')
            || (open == '[' && close == ']')
            || (open == '{' && close == '}');
    }
}
```

#### `Examples/QueueDemo.cs`

```csharp
namespace DataStructuresLab;

public static class QueueDemo
{
    public static void Run()
    {
        Console.WriteLine("=== QUEUE (first in, first out) ===");

        // 1. Background jobs
        Queue<string> jobs = new Queue<string>();
        jobs.Enqueue("export report");
        jobs.Enqueue("send email");
        jobs.Enqueue("resize image");

        Console.WriteLine($"Next job (peek): {jobs.Peek()}");
        while (jobs.Count > 0)
            Console.WriteLine($"Worker runs: {jobs.Dequeue()}");   // oldest first

        // 2. Priority queue: urgent first, not arrival order
        PriorityQueue<string, int> tasks = new PriorityQueue<string, int>();
        tasks.Enqueue("clean up logs", 5);
        tasks.Enqueue("server is down!", 1);   // lower number = more urgent
        tasks.Enqueue("update docs", 9);
        Console.WriteLine("Priority order:");
        while (tasks.Count > 0)
            Console.WriteLine($"  {tasks.Dequeue()}");

        // 3. Breadth-first search: friends of friends
        Dictionary<string, List<string>> friends = new Dictionary<string, List<string>>
        {
            ["Ali"] = new List<string> { "Sara", "Omar" },
            ["Sara"] = new List<string> { "Ali", "Lina" },
            ["Omar"] = new List<string> { "Ali", "Kareem" },
            ["Lina"] = new List<string> { "Sara" },
            ["Kareem"] = new List<string> { "Omar" }
        };

        Console.WriteLine("People within 2 hops of Ali:");
        FriendsWithinHops(friends, "Ali", 2);
    }

    private static void FriendsWithinHops(Dictionary<string, List<string>> friends, string start, int maxHops)
    {
        HashSet<string> visited = new HashSet<string> { start };      // stops us looping forever
        Queue<(string Name, int Depth)> queue = new Queue<(string Name, int Depth)>();
        queue.Enqueue((start, 0));

        while (queue.Count > 0)
        {
            var (name, depth) = queue.Dequeue();

            if (depth > 0)
                Console.WriteLine($"  {name} is {depth} hop(s) away");

            if (depth == maxHops)
                continue;

            foreach (string friend in friends[name])
            {
                if (visited.Add(friend))             // Add returns false if already seen
                    queue.Enqueue((friend, depth + 1));
            }
        }
    }
}
```

#### `Examples/TreeDemo.cs`

```csharp
namespace DataStructuresLab;

public class TreeNode
{
    public int Value;
    public TreeNode? Left;
    public TreeNode? Right;

    public TreeNode(int value)
    {
        Value = value;
    }
}

// Rule: everything on the left is smaller, everything on the right is bigger.
public class BinarySearchTree
{
    private TreeNode? _root;

    public void Insert(int value)
    {
        _root = Insert(_root, value);
    }

    private TreeNode Insert(TreeNode? node, int value)
    {
        if (node == null)
            return new TreeNode(value);          // found an empty spot

        if (value < node.Value)
            node.Left = Insert(node.Left, value);
        else if (value > node.Value)
            node.Right = Insert(node.Right, value);

        return node;
    }

    public bool Contains(int value)
    {
        TreeNode? current = _root;
        int comparisons = 0;

        while (current != null)
        {
            comparisons++;

            if (value == current.Value)
            {
                Console.WriteLine($"Found {value} in {comparisons} comparisons");
                return true;
            }

            // Each step throws away half of what is left.
            current = value < current.Value ? current.Left : current.Right;
        }

        Console.WriteLine($"{value} not found after {comparisons} comparisons");
        return false;
    }

    // In-order: left, me, right. The data comes out SORTED.
    public void PrintInOrder()
    {
        InOrder(_root);
        Console.WriteLine();
    }

    private void InOrder(TreeNode? node)
    {
        if (node == null)
            return;

        InOrder(node.Left);
        Console.Write(node.Value + " ");
        InOrder(node.Right);
    }

    public int Height()
    {
        return Height(_root);
    }

    private int Height(TreeNode? node)
    {
        if (node == null)
            return 0;

        return 1 + Math.Max(Height(node.Left), Height(node.Right));
    }
}

public static class TreeDemo
{
    public static void Run()
    {
        Console.WriteLine("=== TREE (binary search tree) ===");

        BinarySearchTree tree = new BinarySearchTree();
        foreach (int value in new[] { 20, 8, 30, 4, 14, 25, 40 })
            tree.Insert(value);

        tree.Contains(14);    // 20 -> 8 -> 14 = 3 comparisons
        tree.Contains(99);

        Console.Write("In-order (sorted for free): ");
        tree.PrintInOrder();

        // The catch: balance
        BinarySearchTree balanced = new BinarySearchTree();
        foreach (int value in new[] { 3, 2, 4, 1, 5 })
            balanced.Insert(value);

        BinarySearchTree degenerate = new BinarySearchTree();
        foreach (int value in new[] { 1, 2, 3, 4, 5 })     // sorted input ruins a plain tree
            degenerate.Insert(value);

        Console.WriteLine($"Balanced height: {balanced.Height()}   Sorted-input height: {degenerate.Height()} (it became a linked list)");

        // The built-in self-balancing tree: SortedSet<T> (a Red-Black tree)
        SortedSet<int> prices = new SortedSet<int> { 250, 40, 180, 100, 90, 310, 150 };
        Console.WriteLine($"SortedSet prices: {string.Join(", ", prices)}");
        Console.WriteLine($"Between 100 and 250: {string.Join(", ", prices.GetViewBetween(100, 250))}");
    }
}
```

#### `Examples/HashMapDemo.cs`

```csharp
namespace DataStructuresLab;

public record User(int Id, string Name);
public record Order(int Id, int UserId);

public static class HashMapDemo
{
    public static void Run()
    {
        Console.WriteLine("=== HASH MAP (Dictionary) ===");

        // 1. Key -> value. Lookup by key is O(1) on average.
        Dictionary<string, string> emailToName = new Dictionary<string, string>
        {
            ["ali@x.com"] = "Ali",
            ["sara@x.com"] = "Sara"
        };
        emailToName["omar@x.com"] = "Omar";                 // add or overwrite

        Console.WriteLine($"ali@x.com -> {emailToName["ali@x.com"]}");

        // Safe lookup: indexer throws if the key is missing, TryGetValue does not.
        if (emailToName.TryGetValue("nobody@x.com", out string? name))
            Console.WriteLine($"Found {name}");
        else
            Console.WriteLine("nobody@x.com is not in the map");

        Console.WriteLine($"ContainsKey sara@x.com? {emailToName.ContainsKey("sara@x.com")}");

        // 2. Counting words: the classic use
        string text = "the cat saw the dog and the cat ran";
        Dictionary<string, int> counts = new Dictionary<string, int>();
        foreach (string word in text.Split(' '))
        {
            counts.TryGetValue(word, out int current);      // current is 0 if missing
            counts[word] = current + 1;
        }
        foreach (var pair in counts)
            Console.WriteLine($"  {pair.Key}: {pair.Value}");

        // 3. The slide's BEFORE and AFTER
        List<User> users = new List<User>();
        for (int i = 1; i <= 1000; i++)
            users.Add(new User(i, "User" + i));

        List<Order> orders = new List<Order>();
        for (int i = 1; i <= 1000; i++)
            orders.Add(new Order(i, (i * 7) % 1000 + 1));

        // BEFORE: scans the whole list for every order  -> O(N x M)
        int slowMatches = 0;
        foreach (Order order in orders)
        {
            User? user = users.FirstOrDefault(u => u.Id == order.UserId);
            if (user != null) slowMatches++;
        }

        // AFTER: build the dictionary once (O(N)), then each lookup is O(1)
        Dictionary<int, User> byId = users.ToDictionary(u => u.Id);
        int fastMatches = 0;
        foreach (Order order in orders)
        {
            if (byId.TryGetValue(order.UserId, out User? user))
                fastMatches++;
        }

        Console.WriteLine($"Slow matches: {slowMatches}, fast matches: {fastMatches} (same answer, very different work)");
    }
}
```

#### `Examples/SetDemo.cs`

```csharp
namespace DataStructuresLab;

public static class SetDemo
{
    public static void Run()
    {
        Console.WriteLine("=== SET (HashSet) ===");

        // 1. Uniqueness: duplicates are ignored, and Add tells you what happened
        HashSet<string> ids = new HashSet<string>();
        foreach (string id in new[] { "A", "B", "A", "C", "B" })
        {
            bool isNew = ids.Add(id);
            Console.WriteLine($"Add {id}: {(isNew ? "added" : "duplicate, ignored")}");
        }
        Console.WriteLine($"Set holds {ids.Count} items: {string.Join(", ", ids)}");

        // 2. Instant membership test: O(1)
        Console.WriteLine($"Contains B? {ids.Contains("B")}");

        // 3. Set algebra: replaces nested loops
        HashSet<string> sawA = new HashSet<string> { "Ali", "Sara", "Omar" };
        HashSet<string> sawB = new HashSet<string> { "Sara", "Omar", "Lina" };

        HashSet<string> union = new HashSet<string>(sawA);
        union.UnionWith(sawB);               // in either group

        HashSet<string> both = new HashSet<string>(sawA);
        both.IntersectWith(sawB);            // in both groups

        HashSet<string> onlyA = new HashSet<string>(sawA);
        onlyA.ExceptWith(sawB);              // in A but not in B

        Console.WriteLine($"Union: {string.Join(", ", union)}");
        Console.WriteLine($"Intersection: {string.Join(", ", both)}");
        Console.WriteLine($"Difference (A - B): {string.Join(", ", onlyA)}");

        // 4. "Have I processed this already?" - idempotent webhook handler
        HashSet<string> processed = new HashSet<string>();
        foreach (string webhookId in new[] { "evt_1", "evt_2", "evt_1" })
        {
            if (processed.Add(webhookId))
                Console.WriteLine($"Processing {webhookId}");
            else
                Console.WriteLine($"Skipping {webhookId} (already handled)");
        }
    }
}
```

#### `Examples/BenchmarkDemo.cs`

```csharp
using System.Diagnostics;

namespace DataStructuresLab;

public static class BenchmarkDemo
{
    // The PDF's pre-test: 50,000 banned ids, 10,000 logins.
    public static void RunPreTest()
    {
        Console.WriteLine("=== PRE-TEST: banned list check ===");

        List<int> bannedList = new List<int>();
        for (int i = 0; i < 50_000; i++)
            bannedList.Add(i);

        HashSet<int> bannedSet = new HashSet<int>(bannedList);

        int found = 0;

        // List: every check scans the list. IDs 100000+ are never banned = worst case.
        Stopwatch watch = Stopwatch.StartNew();
        for (int login = 0; login < 10_000; login++)
        {
            int userId = 100_000 + login;
            if (bannedList.Contains(userId))
                found++;
        }
        watch.Stop();
        Console.WriteLine($"List.Contains:    {watch.ElapsedMilliseconds} ms (found {found})");

        // HashSet: every check is one hash computation.
        found = 0;
        watch.Restart();
        for (int login = 0; login < 10_000; login++)
        {
            int userId = 100_000 + login;
            if (bannedSet.Contains(userId))
                found++;
        }
        watch.Stop();
        Console.WriteLine($"HashSet.Contains: {watch.ElapsedMilliseconds} ms (found {found})");

        Console.WriteLine("Worst case for the list: 10,000 x 50,000 = 500,000,000 comparisons.");
    }

    // Trap 2 from the slides: removing from the front of a list in a loop.
    public static void RunFrontRemovalTrap()
    {
        Console.WriteLine("=== TRAP: removing from the front ===");

        const int count = 50_000;

        List<int> list = new List<int>();
        for (int i = 0; i < count; i++)
            list.Add(i);

        Stopwatch watch = Stopwatch.StartNew();
        while (list.Count > 0)
            list.RemoveAt(0);               // shifts every remaining item, O(N) each time
        watch.Stop();
        Console.WriteLine($"List.RemoveAt(0): {watch.ElapsedMilliseconds} ms");

        Queue<int> queue = new Queue<int>();
        for (int i = 0; i < count; i++)
            queue.Enqueue(i);

        watch.Restart();
        while (queue.Count > 0)
            queue.Dequeue();                // O(1) each time
        watch.Stop();
        Console.WriteLine($"Queue.Dequeue():  {watch.ElapsedMilliseconds} ms");
    }
}
```

---

## 6. Phase C: Backend Session 9 (slides) and the Products spec

### 6.1 The course

"Intern Online Orders" is a 4-session backend mini-course on **ASP.NET Core Web API**: **S9** (week 5) HTTP and REST, Products spec and seed data. **S10** (week 5) database: connection string, wire the project to SQL, run the seed script, implement `GET /products`, search and filter. **S11** (week 6) Auth (register, login, me), JWT, Cart CRUD. **S12** (week 6) Orders (submit, list, detail), stock safety, Postman end-to-end. Learning outcomes: **Explain** (HTTP cycle, REST, client-server), **Design** (one resource well, Products spec first), **Build** (schema, Products API, auth, cart), **Prove** (order submit, stock safe, Postman E2E). Every 2-hour session: agenda 10 min, concepts 40, mini Q&A 10, hands-on lab 50, recap 10.

### 6.2 Concepts taught (as shown in the slides)

- **Frontend** (screens, calls the backend, does not own business rules) vs **backend** (business logic, database and security, returns JSON and status codes).
- **Client-server:** the client sends an **HTTP request**, the server returns a **JSON response**.
- **One API call, 4 steps:** **Request** (method + URL), **Route** (the controller), **Logic** (database), **Response** (status + JSON).
- **HTTP request anatomy:** request line = method + URL path + query string + HTTP version. Headers (`Content-Type`, `Authorization: Bearer <jwt>`, `Accept`, `User-Agent`). Body (used by POST, PUT, PATCH).
- **Methods:** GET read (safe), POST create, PUT update, DELETE remove.
- **REST rules:** nouns in URLs (`/products` OK, `/getProducts` bad); the method is the verb; stateless (each request carries what it needs, for example a JWT); JSON with predictable shapes (DTOs).
- **Status codes on the slide:** 200 OK, 204 No Content, 400 Bad Request, 404 Not Found. A meme warns against returning `200 OK` with an error inside the body. Also worth knowing: 201, 401, 403, 409, 500.
- **Path vs query parameters:** `{id}` is required and identifies one thing. `?search=` narrows a list and is optional.

### 6.3 Database information on the slides

- **Categories:** `Id` (PK), `Name` (unique). One category has many products. Seed: 1 Electronics, 2 Clothing, 3 Books, 4 Home & Kitchen.
- **Products:** `Id, CategoryId, Name, Description, Price, Stock, IsActive`. Search by Name/Description, filter by CategoryId, **return active products only**.
- Seed products: Wireless Mouse 249.99, USB-C Hub 599.00, Bluetooth Headphones 1299.00 (Electronics); Cotton T-Shirt 199.00 (Clothing); Clean Code 450.00 (Books); Coffee Maker 899.00 (Home & Kitchen). Test ideas: `?search=Mouse` and `?categoryId=1`. Source: instructor's `CreateDatabase.sql`.
- **ER diagram (slide 20):** Users (`user_id, name, email, password_hash, created_at`), Orders (`order_id, user_id, order_date, status, total_amount`), OrderItems (`order_item_id, order_id, product_id, quantity, unit_price, subtotal`), CartItems (`cart_item_id, user_id, product_id, quantity, added_at`), Categories (`category_id, name, description, created_at`), Products (`product_id, category_id, name, description, price DECIMAL(10,2), stock_quantity, created_at`). All relationships one-to-many.
- **Discrepancies noticed:** slide 18 lists `Stock` and `IsActive`, but the ER diagram shows `stock_quantity` and **no `IsActive`**. Slide 6 mentions connecting to SQL Server, but the agenda, lab and next-session slides place that in Session 10. **Update:** slide 13 of the Session 2 deck lists `IsActive` and a unique category name in text, so the ER diagram is a simplified picture (details in Section 13.6). **The real source of truth is the instructor's SQL script. Our code assumes column names `Id, CategoryId, Name, Description, Price, Stock, IsActive` and `Id, Name, Description`. If the real script differs, adjust the entities or add mapping (`[Column]` or Fluent API).**

### 6.4 Today vs later (slide 21)

Today (public): `GET /api/Products`, `GET /api/Products/{id}`, `GET /api/Products?search=`, `GET /api/Products?categoryId=`, `GET /api/Categories`. Later: Session 11 Auth (register/login/me) and Cart CRUD, JWT protection; Session 12 Orders submit/list/detail.

### 6.5 The lab and a good spec row

Lab (50 min): design a **Products-only spec** (plus optional Categories) from the seed data. No Auth, Cart or Orders. Do **not** change the connection string. Each team presents for 3 minutes, then the class merges **one** Products spec. A spec row contains: method + path, auth required?, request body, success response, error responses, edge cases (empty search, unknown `categoryId`, inactive product).

Exit-check answers (suggested): seed data gave concrete names and categories, so examples such as `search=Mouse` and edge cases were realistic; categories (Electronics, Books), product (Wireless Mouse); query params are `search` and `categoryId`, both optional and combinable; the connection string waits for Session 10 because today is design; the spec is ready once every endpoint has method/path, auth, success response, errors and edge cases.

### 6.6 Spec decisions we made (and why)

- **Empty results are `200` with `[]`, never `404`.** `404` means a specific thing was not found.
- **Unknown `categoryId`:** `200` with `[]` (valid question, no results). Alternative: `404`. Implemented as `200 []`.
- **Empty or missing `search`:** no filter, return all active products.
- **`categoryId=abc` or `/api/Products/abc`:** `400`. Implemented automatically by `[ApiController]` model binding.
- **Inactive product by id:** `404` (treated as not existing for the public).
- **Search and filter combine with AND.** Case-insensitive partial match (relies on SQL Server's default case-insensitive collation).
- **DTOs:** list item `{id, name, price, stock, category, categoryId}`; detail adds `description`. `IsActive` is deliberately **not** exposed. The `category` name field follows the Postman example on slide 3.
- Out of scope for now: paging, sorting, price range.
- **Pharma adaptation (real project):** same endpoints, different data. Search should also cover the **active ingredient**. The catalog is probably **not public** in a B2B app (wholesale prices), which implies JWT login. Open questions: do providers become their own table, and do prices differ per provider; what unit is `stock` (boxes, strips, units); Arabic and/or English names (use Unicode columns, test Arabic search); prescription-only items; expiry and batches; currency and decimal handling.

---

## 7. Phase D: The Ibn Sina pharma API (ASP.NET Core, Clean Architecture) **(ACTIVE)**

### 7.1 What is being built

A REST API for the **Ibn Sina pharma app**. **Pharmacies buy products from providers.** Products are **medicines and also cosmetics and care items** (shampoos, creams, baby care), plus medical supplies. The learner must build endpoints for **Products** and **Categories**: list/search/filter/get-by-id (GET) and also **POST, PUT, DELETE**. The course slides only required GET today, but classmates did write endpoints too, so the learner decided to build them.

The learner asked for: **ASP.NET Core Web API in Visual Studio 2022, Clean Architecture, as simple as possible.** The assistant kept the architecture to its minimum: four projects, plain classes, no MediatR, no AutoMapper, no generic repository, no unit-of-work.

### 7.2 Clean Architecture as used here (the explanation given to the learner)

Restaurant analogy: **Domain** is the recipe book (what a Product and Category *are*). **Application** is the kitchen rules (what the app can *do*, and the shapes of data going in and out). **Infrastructure** is the storage room (the code that talks to SQL Server). **API (`IbnSina`)** is the waiter (HTTP in, HTTP out).

**Dependency rule: dependencies point inward toward Domain. Domain depends on nothing.**

```
IbnSina (API)  ------>  Application  ------>  Domain
      |                      ^
      +----> Infrastructure -+      (Infrastructure also uses Domain through Application)
```

Project references (exact):
- `Application` references `Domain`.
- `Infrastructure` references `Application`.
- `IbnSina` (API) references `Application` and `Infrastructure`.

Request flow (the slides' four steps with layers named):
1. **Request** arrives at the API (`GET /api/Products?search=Mouse`).
2. **Route:** `ProductsController` receives it (`[Route("api/[controller]")]`).
3. **Logic:** the controller calls `ProductService` (Application). The service calls `IProductRepository` (an interface in Application). The real `ProductRepository` (Infrastructure) builds an EF Core query and runs it on SQL Server.
4. **Response:** entities are converted into **DTOs** and the controller returns `Ok(...)` (200), `NotFound()` (404), `CreatedAtAction(...)` (201), `NoContent()` (204), `BadRequest(...)` (400) or `Conflict(...)` (409).

**Why interfaces in Application, implementations in Infrastructure:** the logic layer states what it needs without knowing about SQL Server, so the database can be swapped without touching it. Dependency injection (registered in `Program.cs`) supplies the real class at run time.

### 7.3 Setup (what the learner did, in order)

1. Created the ASP.NET Core Web API project in VS 2022 and named it **`IbnSina`** (.NET 7).
2. Added three **Class Library** projects to the same solution: `Domain`, `Application`, `Infrastructure` (same .NET version as the API).
3. Added project references as listed in 7.2 (right-click **Dependencies**, then Add Project Reference).
4. Deleted `Class1.cs` from the libraries and the template's `WeatherForecast.cs` plus `Controllers/WeatherForecastController.cs`.
5. NuGet: **Infrastructure** gets `Microsoft.EntityFrameworkCore.SqlServer` **version 7.x** (match the .NET version). **API** gets `Swashbuckle.AspNetCore` 6.x only if `AddSwaggerGen` is missing.
6. Created the folders and files below, building (Ctrl+Shift+B) after each project.

**Folder layout:**

```
Domain/Entities/Category.cs, Product.cs
Application/DTOs/ProductListItemDto.cs, ProductDetailDto.cs, CategoryDto.cs, ProductInputDto.cs, CategoryInputDto.cs
Application/Interfaces/IProductRepository.cs, ICategoryRepository.cs
Application/Services/ProductService.cs, CategoryService.cs
Infrastructure/Data/AppDbContext.cs
Infrastructure/Repositories/ProductRepository.cs, CategoryRepository.cs
IbnSina/Controllers/ProductsController.cs, CategoriesController.cs
IbnSina/Program.cs, appsettings.json
```

### 7.4 The full code (current version, including write endpoints)

#### Domain project

`Domain/Entities/Category.cs`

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

`Domain/Entities/Product.cs`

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

Notes: plain classes with no logic. `public` is required so other projects can see them. `string?` allows null (optional description). `decimal` is used for money. `IsActive` enables **soft delete** (hide without deleting, preserving order history). `Category? Category` is the navigation property (each product belongs to one category), and `List<Product> Products` is the reverse (one category has many products). `CategoryId` is the foreign key.

#### Application project: DTOs

`Application/DTOs/ProductListItemDto.cs`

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

`Application/DTOs/ProductDetailDto.cs`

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

`Application/DTOs/CategoryDto.cs`

```csharp
namespace Application.DTOs;

public record CategoryDto(int Id, string Name, string? Description);
```

`Application/DTOs/ProductInputDto.cs` (request body for POST and PUT; validation attributes make `[ApiController]` return 400 automatically)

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

`Application/DTOs/ProductUpdateDto.cs` (**new in Batch 1**: the body of `PUT /api/Products/{id}`, the same as the input DTO but with no stock)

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

`Application/DTOs/PagedResult.cs` (**new in B1.5**: the paged response of `GET /api/Products`)

```csharp
namespace Application.DTOs;

public record PagedResult<T>(List<T> Items, int Total, int Page, int PageSize);
```

*Batch 1 note (13 Dec): `IProductRepository`, `ProductRepository`, `ProductService.GetAllAsync` and `ProductsController.GetAll` above are the **B1.5 paged versions**.*

*Also new in Batch 1 (full code in 17.4): `Domain/Constants/StockStatus.cs`, `Application/Settings/InventorySettings.cs`. The product DTOs now end with `ImageUrl` and `StockStatus`, and `ProductService` takes an `InventorySettings` parameter.*

`Application/DTOs/CategoryInputDto.cs`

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

Notes: a **DTO** is the exact shape of data crossing the API boundary. Output DTOs are `record`s (short syntax for data-only types; `public record X(int A)` is shorthand for a class with a property `A`). Input DTOs are classes because attributes on classes are easier for a beginner than on positional records. The entity `Product` is never exposed directly, so internal fields such as `IsActive` stay hidden.

#### Application project: interfaces

`Application/Interfaces/IProductRepository.cs`

```csharp
using Application.DTOs;
using Domain.Entities;

namespace Application.Interfaces;

public interface IProductRepository
{
    Task<PagedResult<Product>> GetActivePageAsync(string? search, int? categoryId, int page, int pageSize);
    Task<Product?> GetActiveByIdAsync(int id);
    Task AddAsync(Product product);
    Task SaveChangesAsync();
}
```

`Application/Interfaces/ICategoryRepository.cs`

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

Notes: `using Domain.Entities;` is required here because the interfaces write the type names `Product` and `Category`. `Task<...>` and the `Async` suffix mark asynchronous (awaitable) methods.

#### Application project: services

`Application/Services/ProductService.cs`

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

    public ProductService(
        IProductRepository productRepository,
        ICategoryRepository categoryRepository,
        InventorySettings inventory)
    {
        _productRepository = productRepository;
        _categoryRepository = categoryRepository;
        _inventory = inventory;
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
            Name = input.Name,
            Description = input.Description,
            Price = input.Price,
            Stock = input.Stock,
            ImageUrl = CleanImageUrl(input.ImageUrl),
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

        product.Name = input.Name;
        product.Description = input.Description;
        product.Price = input.Price;
        product.ImageUrl = CleanImageUrl(input.ImageUrl);
        product.CategoryId = category.Id;
        product.Category = category;
        // Stock is NOT changed here. It gets its own admin endpoint later.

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

    // Empty text becomes null. Otherwise it must be a path (/images/...) or a web address.
    private static string? CleanImageUrl(string? url)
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

`Application/Services/CategoryService.cs`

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

Service notes: the service is the middleman. The controller asks the service, the service asks the repository, the entities come back, and the service converts them to DTOs. The constructor receives its dependencies (**dependency injection**). `await` waits for the database without blocking the server. `product.Category?.Name ?? ""` means "the category name, or empty text if the category is missing". **Error signalling convention:** a method returns `null` or `false` for "not found" (the controller maps it to 404). It throws `ArgumentException` for bad references (mapped to 400, for example a non-existent `CategoryId`) and `InvalidOperationException` for conflicts (mapped to 409, for example a duplicate category name or deleting a category that still has products).

#### Infrastructure project

`Infrastructure/Data/AppDbContext.cs`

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

`Infrastructure/Repositories/ProductRepository.cs`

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

`Infrastructure/Repositories/CategoryRepository.cs`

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

Infrastructure notes: `AppDbContext` represents the database connection. Each `DbSet<T>` is a table (default table names `Products` and `Categories` match the SQL script). `HasPrecision(10, 2)` matches `DECIMAL(10,2)`. `IQueryable<Product> query` is a query being **built**, not yet executed. Each `.Where` adds a condition, and `ToListAsync()` / `FirstOrDefaultAsync()` / `AnyAsync()` actually run it. `Include(p => p.Category)` loads the category so its name can be shown. Entities loaded through the context are **tracked**: changing a property and calling `SaveChangesAsync()` writes an UPDATE, which is why `UpdateAsync` and `DeleteAsync` in the service have no explicit "update" call. Case-insensitive search relies on SQL Server's default collation.

#### API project (`IbnSina`)

`appsettings.json` (the backslash must be doubled in JSON; **updated in Session 11 with the `Jwt` section**)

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

`Program.cs` (**updated in Session 11** with authentication, Swagger bearer and the new registrations)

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
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidIssuer = jwtSettings.Issuer,
            ValidateAudience = true,
            ValidAudience = jwtSettings.Audience,
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtSettings.Key)),
            ValidateLifetime = true,
            ClockSkew = TimeSpan.Zero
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
    app.UseSwaggerUI();
}
else
{
    app.UseHttpsRedirection();   // only outside Development, so a phone can use the plain http address
}

app.UseStaticFiles();      // serves wwwroot (product images)
app.UseAuthentication();   // who are you?   (reads the token)
app.UseAuthorization();    // what may you do? ([Authorize] checks)
app.MapControllers();

app.Run();
```

`Controllers/ProductsController.cs`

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
    [Authorize(Roles = Roles.Admin)]   // admin only (reported by the learner, 10 Dec 2026)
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
    [Authorize(Roles = Roles.Admin)]   // admin only (reported by the learner, 10 Dec 2026)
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
    [Authorize(Roles = Roles.Admin)]   // admin only (reported by the learner, 10 Dec 2026)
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

`Controllers/CategoriesController.cs`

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
    [Authorize(Roles = Roles.Admin)]   // admin only (reported by the learner, 10 Dec 2026)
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
    [Authorize(Roles = Roles.Admin)]   // admin only (reported by the learner, 10 Dec 2026)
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
    [Authorize(Roles = Roles.Admin)]   // admin only (reported by the learner, 10 Dec 2026)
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

Controller notes: `[ApiController]` turns on API behaviour, including **automatic 400** for unparseable values (`categoryId=abc`, `/api/Products/abc`) and for failed validation attributes on input DTOs, and it binds complex parameters from the **JSON body**. `[Route("api/[controller]")]` on `ProductsController` produces `/api/Products`. `string? search, int? categoryId` are optional query parameters. `CreatedAtAction(...)` returns **201** plus a `Location` header. `NoContent()` is **204**.

### 7.5 Endpoint reference

| Method and path | Purpose | Success | Errors |
|---|---|---|---|
| `GET /api/Products?search=&categoryId=&page=&pageSize=` | **paged** list of active products, optional filters, combinable. Default `page=1`, `pageSize=20`, `pageSize` clamped to 1..50, ordered by Name then Id | 200 `{ items, total, page, pageSize }` (empty `items` is valid) | 400 if `categoryId` is not a number |
| `GET /api/Products/{id}` | one active product | 200 | 404 if missing or inactive, 400 if id not numeric |
| `POST /api/Products` | create | 201 + product | 400 invalid body or unknown `categoryId` |
| `PUT /api/Products/{id}` | replace all editable fields | 200 + product | 404, 400 |
| `DELETE /api/Products/{id}` | **soft delete** (`IsActive = false`) | 204 | 404 |
| `GET /api/Categories` | all categories, sorted by name | 200 | none |
| `GET /api/Categories/{id}` | one category | 200 | 404 |
| `POST /api/Categories` | create | 201 | 400 invalid body, 409 duplicate name |
| `PUT /api/Categories/{id}` | update | 200 | 404, 400, 409 duplicate name |
| `DELETE /api/Categories/{id}` | hard delete | 204 | 404, **409 if the category still has products** |

**Authentication exists (Session 11, Section 14) and, since 10 Dec 2026, the Products and Categories write endpoints are Admin-only** (`[Authorize(Roles = Roles.Admin)]`, learner-reported). `PUT /api/Products/{id}` no longer changes stock (Batch 1, see 17).

### 7.6 Database script

The learner's real course script is the instructor's `CreateDatabase.sql` (not seen). A stand-in pharma and cosmetics script (`IbnSinaDatabase.sql`) was provided. It creates database **`IbnSinaPharma`**, tables `Categories` and `Products` with `IDENTITY` primary keys (so ids are auto-generated and POST does not need an id), 7 categories, 18 active products and **one inactive product (id 19)** to test the active-only rule. All data is made up. A first generic script (`CreateDatabase.sql`, electronics/clothing/books, database `InternOnlineOrders`) was replaced and is **not used**.

How to run it in Visual Studio: **View, SQL Server Object Explorer, SQL Server, `(localdb)\MSSQLLocalDB`, right-click, New Query**, paste, Execute. (The other instance, `(localdb)\ProjectModels`, belongs to Visual Studio itself and should be ignored.) If LocalDB is missing, add the **Data storage and processing** workload in Visual Studio Installer.

```sql
-- Ibn Sina pharma app: Products and Categories database (training / development data).
-- The names and prices below are made-up examples. Replace them with the real catalog later.
-- WARNING: running this script again deletes the two tables and rebuilds them.

IF DB_ID(N'IbnSinaPharma') IS NULL
    CREATE DATABASE IbnSinaPharma;
GO

USE IbnSinaPharma;
GO

-- Products first, because it points to Categories
IF OBJECT_ID(N'dbo.Products', N'U') IS NOT NULL DROP TABLE dbo.Products;
IF OBJECT_ID(N'dbo.Categories', N'U') IS NOT NULL DROP TABLE dbo.Categories;
GO

CREATE TABLE dbo.Categories
(
    Id          INT IDENTITY(1,1) PRIMARY KEY,   -- IDENTITY = the database numbers it for you
    Name        NVARCHAR(100) NOT NULL UNIQUE,
    Description NVARCHAR(255) NULL
);

CREATE TABLE dbo.Products
(
    Id          INT IDENTITY(1,1) PRIMARY KEY,
    CategoryId  INT NOT NULL REFERENCES dbo.Categories(Id),
    Name        NVARCHAR(150) NOT NULL,
    Description NVARCHAR(MAX) NULL,
    Price       DECIMAL(10,2) NOT NULL,
    Stock       INT NOT NULL DEFAULT 0,
    IsActive    BIT NOT NULL DEFAULT 1
);
GO

-- Categories (they get Ids 1 to 7 in this order)
INSERT INTO dbo.Categories (Name, Description) VALUES
    (N'Pain Relief',             N'Analgesics and anti-inflammatory products'),
    (N'Antibiotics',             N'Antibacterial medicines'),
    (N'Vitamins and Supplements',N'Vitamins, minerals and nutritional supplements'),
    (N'Medical Supplies',        N'Devices and consumables used in pharmacies and clinics'),
    (N'Skin Care',               N'Creams, lotions and sun protection'),
    (N'Hair Care',               N'Shampoos and conditioners'),
    (N'Baby Care',               N'Products for babies and infants');

-- Products. Products 1 to 18 are active. Product 19 is inactive, to test the "active only" rule.
INSERT INTO dbo.Products (CategoryId, Name, Description, Price, Stock, IsActive) VALUES
    (1, N'Paracetamol 500 mg Tablets',       N'Active ingredient: Paracetamol. Pack of 20 tablets.',            25.50, 300, 1),
    (1, N'Ibuprofen 400 mg Tablets',         N'Active ingredient: Ibuprofen. Pack of 20 tablets.',              38.00, 220, 1),
    (1, N'Diclofenac Gel 50 g',              N'Active ingredient: Diclofenac. Topical gel, 50 g tube.',          55.00, 140, 1),
    (2, N'Amoxicillin 500 mg Capsules',      N'Active ingredient: Amoxicillin. Pack of 16 capsules.',            62.00, 180, 1),
    (2, N'Azithromycin 500 mg Tablets',      N'Active ingredient: Azithromycin. Pack of 3 tablets.',             85.00, 120, 1),
    (3, N'Vitamin C 1000 mg Effervescent',   N'Active ingredient: Ascorbic acid. Tube of 20 effervescent tablets.', 70.00, 250, 1),
    (3, N'Multivitamin Tablets (30)',        N'Daily multivitamin and mineral tablets. Pack of 30.',            120.00, 160, 1),
    (3, N'Omega-3 Capsules (60)',            N'Fish oil supplement. Bottle of 60 capsules.',                    210.00,  90, 1),
    (4, N'Digital Thermometer',              N'Digital thermometer with flexible tip.',                         150.00,  75, 1),
    (4, N'Surgical Gloves (Box of 100)',     N'Disposable latex-free gloves, box of 100.',                      180.00, 200, 1),
    (4, N'Elastic Bandage 6 cm',             N'Elastic compression bandage, 6 cm wide.',                         22.00, 400, 1),
    (4, N'Blood Pressure Monitor',           N'Automatic upper-arm blood pressure monitor.',                    750.00,  30, 1),
    (5, N'Moisturizing Cream 100 ml',        N'Daily moisturizing cream for dry skin.',                          95.00, 130, 1),
    (5, N'Sunscreen SPF 50 (120 ml)',        N'High protection sunscreen lotion.',                              185.00,  85, 1),
    (6, N'Anti-Dandruff Shampoo 400 ml',     N'Shampoo for dandruff-prone scalp.',                              110.00, 150, 1),
    (6, N'Hair Conditioner 250 ml',          N'Conditioner for dry and damaged hair.',                           90.00, 110, 1),
    (7, N'Baby Shampoo 200 ml',              N'Gentle tear-free shampoo for babies.',                            65.00, 170, 1),
    (7, N'Baby Diapers Size 3 (Pack of 44)', N'Disposable diapers, size 3, pack of 44.',                        240.00,  95, 1),
    (6, N'Old Formula Shampoo 400 ml',       N'Discontinued, must stay hidden.',                                 80.00,   0, 0);
GO

-- Quick check: you should see 18 active products and 7 categories
SELECT COUNT(*) AS ActiveProducts FROM dbo.Products WHERE IsActive = 1;
SELECT COUNT(*) AS TotalCategories FROM dbo.Categories;
GO
```

### 7.7 How to test (Swagger, then Postman)

Press F5 with the API project as the startup project. Swagger is at `/swagger`. Suggested checks:

1. `GET /api/Products` returns 18 products. `search=Paracetamol` returns 1. `search=shampoo` returns the active shampoos only (not product 19). `categoryId=2` returns 2 antibiotics. `categoryId=1&search=ibuprofen` returns 1. `categoryId=99` returns `[]` with 200. `categoryId=abc` returns 400.
2. `GET /api/Products/19` returns 404 (inactive). `GET /api/Products/9999` returns 404.
3. `POST /api/Categories` with `{ "name": "Cosmetics", "description": "Makeup and beauty" }` returns 201. Repeat for 409.
4. `POST /api/Products` with `{ "name": "Vitamin D3 1000 IU Capsules", "description": "Active ingredient: Cholecalciferol. Bottle of 30 capsules.", "price": 95.00, "stock": 120, "categoryId": 3 }` returns 201. With `categoryId: 99` returns 400. Empty name or price `-5` returns 400.
5. `PUT /api/Products/1` with a changed price returns 200. `PUT /api/Products/9999` returns 404.
6. `DELETE /api/Products/1` returns 204, then `GET /api/Products/1` returns 404.
7. `DELETE /api/Categories/1` returns 409 (still has products).

**Swagger vs Postman:** Swagger UI is generated from the controllers and is the quickest check. Postman is a separate app used in Session 12 for end-to-end tests. In Postman, use the HTTPS address and port that Visual Studio shows on run (not the `localhost:3000` shown in the slide's example).

### 7.8 Design choices and alternatives (the "why")

- **Four projects instead of one.** Required by the learner's brief (Clean Architecture). The separation is the point, even though it is more files than a small API strictly needs. *Simpler alternative:* one Web API project with folders `Models`, `Services`, `Data`. Perfectly valid for a small app, but it is not what was asked.
- **Interfaces for repositories, none for services.** Only the database boundary needs swapping and mocking. Services are registered as concrete classes to save files. *Alternative:* `IProductService` for easier unit testing of controllers.
- **No generic repository, no unit of work, no MediatR, no AutoMapper.** Each adds concepts without helping a beginner. Mapping is two small private methods. *Alternative:* AutoMapper and a generic `IRepository<T>` once there are many entities.
- **Specific repository methods** (`GetActiveAsync`, `GetActiveByIdAsync`) rather than exposing `IQueryable`. The "active only" rule and search live in one obvious place.
- **Soft delete for products** (`IsActive = false`). Orders will later reference products, and hard-deleting would break history. **Categories use hard delete** but are refused (409) while they have products.
- **Exceptions mapped to HTTP codes in controllers with try/catch.** Easy to read for a beginner. *Alternative:* one global exception-handling middleware, or a result type, to avoid repeating try/catch.
- **PUT replaces all editable fields** (full update) and cannot change `IsActive`. *Alternative:* `PATCH` for partial updates and an explicit activate/deactivate endpoint.
- **Validation with data annotations on input DTOs.** The framework returns 400 automatically. *Alternative:* FluentValidation (more powerful, one more package).
- **`decimal` with `HasPrecision(10, 2)` for money, `int` ids, auto-generated ids** (`IDENTITY`). Ids are never entered by the client.
- **Read-only first, writes second.** The slides' spec is GET-only. Writes were added because the learner wanted them, and the "no login yet" risk was stated.
- **EF Core code-first mapping over an existing database (script-created tables).** No migrations are used in this phase. The SQL script defines the schema, and entity names were chosen to match it.
- **Entity names and columns follow the slides** (`Stock`, `IsActive`), not the ER diagram (`stock_quantity`, no `IsActive`), pending the instructor's real script.

### 7.9 Known limitations and unverified points

- **Nothing in Phase D was compiled or run by the assistant.** Steps 1 to 3 were built by the learner with 0 errors. The API project, the database script and the write endpoints are unconfirmed.
- Authentication and authorization exist since Session 11 (Section 14), and the product and category write endpoints are Admin-only since 10 Dec 2026 (learner-reported). No pagination yet (B1.5) or sorting options. No `IsActive` reactivation endpoint. No concurrency control (two users editing the same product: last write wins). No stock reservation logic yet (needed in orders). A global exception handler (`UseExceptionHandler` in `Program.cs`) was added on 23 Nov and returns a generic 500 JSON message, but there is no structured logging beyond the default `ILogger` output. No CORS configuration (needed when a browser frontend calls the API from another origin). No automated tests.
- Search uses `Contains` (SQL `LIKE '%text%'`), which cannot use an index and will be slow on very large catalogs. Case-insensitivity and Arabic text behaviour depend on the database collation and `NVARCHAR` columns (the script uses `NVARCHAR`).
- If the instructor's real table or column names differ, entity properties need renaming, or mapping attributes or Fluent API configuration must be added.
- If the template targets .NET 7, every EF Core package must be 7.x. A mismatch (for example EF Core 8 on .NET 7) causes restore or build errors.

---

## 8. Roadmap and suggested future additions

Always keep the teaching style in Section 1: one small step, build, confirm, next.

### 8.1 Immediate next steps (in order)

*Update (10 Dec 2026): the roadmap now follows the Flutter plan's backend batches (Section 16.3, Section 17.8). The list below is the older, pre-Flutter version.*

1. **Confirm the build** of the whole solution after the write-endpoint changes (Ctrl+Shift+B, 0 errors). Fix any typo-level errors the learner pastes.
2. **Run the SQL script**, then check the connection string (`Server=(localdb)\\MSSQLLocalDB;Database=IbnSinaPharma;...`).
3. **Run the API (F5)** and walk through the test list in 7.7 in Swagger.
4. **Compare with the instructor's real `CreateDatabase.sql`** once received (run the column query in 13.6 to read its names). Align entity names (`Stock` vs `stock_quantity`, presence of `IsActive`, `CreatedAt`) and adjust the code. If column names differ, use `[Column("stock_quantity")]` on the property or `modelBuilder.Entity<Product>().Property(p => p.Stock).HasColumnName("stock_quantity")`. If the real table has no `IsActive`, soft delete needs another approach, so ask the instructor.
5. **Postman:** create a collection with the same requests as the Swagger tests (Session 12 requires Postman end-to-end).

### 8.2 Course sessions still ahead (what to teach next)

- **Session 10 (database):** connection string, EF Core wiring, seed script, `GET /products` with search and filter. Mostly done already in Phase D.
- **Session 11 (auth and cart): IMPLEMENTED, see Section 14 (this original sketch is kept for history).** `POST /api/Auth/register`, `POST /api/Auth/login`, `GET /api/Auth/me`, then JWT protection. Cart CRUD: `GET/POST /api/Cart`, `PUT /api/Cart/{id}`, `DELETE /api/Cart/{id}`. Suggested simple design:
  - Domain: `User` (`Id, Name, Email, PasswordHash, CreatedAt`), `CartItem` (`Id, UserId, ProductId, Quantity, AddedAt`).
  - Application: `IUserRepository`, `ICartRepository`, `AuthService`, `CartService`, DTOs `RegisterDto`, `LoginDto`, `AuthResponseDto`, `CartItemDto`. An `IPasswordHasher` or `ITokenService` interface in Application, implemented in Infrastructure.
  - **Never store plain passwords.** Use `PasswordHasher<TUser>` from ASP.NET Core Identity's abstractions (simple) or BCrypt (`BCrypt.Net-Next`).
  - JWT: package `Microsoft.AspNetCore.Authentication.JwtBearer` (version matching .NET), configure `AddAuthentication().AddJwtBearer(...)` in `Program.cs`, put the secret key in configuration (user secrets in development, never committed), add `app.UseAuthentication()` **before** `app.UseAuthorization()`, and `[Authorize]` on protected controllers or actions. Read the user id from the token claims.
  - Then **protect the write endpoints** of Products and Categories (for example an admin role) and decide whether the catalog GETs also require login (probably yes for a B2B pharma app).
- **Session 12 (orders):** `POST /api/Orders` (submit from cart), `GET /api/Orders`, `GET /api/Orders/{id}`. Entities `Order`, `OrderItem`. **Stock safety:** inside a single database transaction, check stock, subtract it and create the order, so two buyers cannot take the same last unit. Capture `UnitPrice` on the order item at order time (prices change later). Return 400 with a clear message on insufficient stock. Test end to end in Postman: register, login, add to cart, submit order, check the stock decreased.

### 8.3 Ibn Sina domain additions to discuss with the supervisor (not yet decided)

- **Providers** (suppliers): a `Provider` entity, products linked to a provider, and possibly price per provider. Pharmacies are likely the **users**.
- **Search by active ingredient** (a new `ActiveIngredient` column or search in the description as now).
- **Authentication for the catalog** (wholesale prices should not be public).
- **Units** (what `Stock` counts), **currency**, **Arabic and English names**, **prescription-only flag**, **expiry date and batch** (a bigger design), **minimum order quantity**.

### 8.4 Quality improvements (in increasing complexity, introduce only when asked)

1. A global exception-handling middleware to remove repeated try/catch in controllers.
2. Pagination (`page`, `pageSize`) and sorting on `GET /api/Products`, returning a wrapper such as `{ items, total, page, pageSize }`.
3. `PATCH` or dedicated endpoints to activate or deactivate a product.
4. Split `Program.cs` registrations into extension methods (`AddApplication()`, `AddInfrastructure(config)`), the usual Clean Architecture idiom.
5. Unit tests (xUnit) for services with a fake repository, and integration tests with `WebApplicationFactory`.
6. Logging (`ILogger<T>`), CORS for a frontend, health check endpoint, API versioning.
7. EF Core **migrations** instead of a hand-written SQL script (a design change, discuss with the instructor first).
8. Optional libraries (only if the learner is comfortable): FluentValidation, AutoMapper or Mapster.

### 8.5 Possible refactor for the OOP project (not applied)

Split `Program.cs` into `ConsoleMenu` (receives `School` through its constructor) and a static `ConsoleInput` class.

---

## 9. Troubleshooting: errors met or likely

| Symptom | Cause | Fix |
|---|---|---|
| CS5001: no static Main | `Program.cs` empty or unsaved | Fill `Program.cs` (top-level statements) and save all files (Ctrl+S). |
| Type not found, "are you missing a using directive" | Missing `using Domain.Entities;` etc. | Add the `using` for the namespace that holds the type. Needed in any file that *writes* the type's name. |
| `Product`/`Category` unknown inside `Task<List<...>>` in the interfaces | Missing `using Domain.Entities;` in Application | Add it (the learner hit this). The reference `Application` to `Domain` must also exist. |
| Namespace weirdness for the enum | Visual Studio generated a class and a `.Enum` namespace | Make it a real `enum` and use `namespace SchoolManagement;`. |
| Cannot find `UseSqlServer` or `DbContext` | EF Core package missing or wrong project | Install `Microsoft.EntityFrameworkCore.SqlServer` (7.x) in **Infrastructure**. |
| Restore errors about versions | EF Core version newer than the project's .NET | Install the package version that matches the target framework (7.x for .NET 7). |
| `AddSwaggerGen` or `UseSwagger` not found | Swashbuckle not installed | Install `Swashbuckle.AspNetCore` 6.x in the API project. |
| `Unable to resolve service for type ...` at run time | Missing registration in `Program.cs` | Add `AddScoped` lines for the repository interfaces and the services. |
| Cannot connect to the database | Wrong `Server=` or `Database=`, script not run | Use `(localdb)\\MSSQLLocalDB`, database `IbnSinaPharma`, and run the SQL script first. Backslash must be doubled in JSON. |
| `Invalid object name 'Products'` | Tables do not exist yet | Run the script. Table names must be `Products` and `Categories`. |
| `Invalid column name 'IsActive'` (or `Stock`) | Real script uses different columns | Align names (see 8.1 item 4). |
| `Cannot insert explicit value for identity column` or null id on insert | `Id` column is not `IDENTITY` | Make the id auto-increment in the table definition. |
| POST returns 400 with validation messages | Input DTO rules failed | Send a valid body: non-empty `name`, `price` >= 0.01, `stock` >= 0, `categoryId` >= 1 and existing. |
| DELETE category returns 409 | Category still has products | Move or soft-delete the products first (soft-deleted rows still count, because the check includes inactive products). |
| `school.json` not found (OOP project) | Wrong folder | It is under `bin/Debug/<framework>/`. |
| API refuses to start: `Jwt:Key is missing or shorter than 32 characters` | User Secret not set on this machine | Right-click the API project, Manage User Secrets, add `{ "Jwt:Key": "<32+ characters>" }`. |
| `Roles` or `Domain.Constants` not found in a controller | API has no direct reference to Domain | Add a project reference from the API to Domain. |
| `Authorize` button missing in Swagger | Swagger security definition not added | Use the `AddSwaggerGen` block from `Program.cs` in 14.7. |
| 401 on a protected call although a token was pasted | Pasted with the word `Bearer` twice, token expired, or `UseAuthentication()` missing/after `UseAuthorization()` | Paste only the token. Log in again. Keep `UseAuthentication()` before `UseAuthorization()`. |
| 403 on `GET /api/Users` | Logged in as a normal user, or the role changed after the token was issued | Promote the user in SQL and **log in again** (the role is inside the token). |
| Expired token still accepted for 5 more minutes | Default `ClockSkew` | Set `ClockSkew = TimeSpan.Zero` (already done). |
| Package version conflict around `Microsoft.IdentityModel.*` or `System.IdentityModel.Tokens.Jwt` | Newest JWT package with JwtBearer 7 | Pin `System.IdentityModel.Tokens.Jwt` to 6.35.0 in Infrastructure. |
| Cannot drop table `Products` when re-running `IbnSinaDatabase.sql` | `CartItems` (and later `OrderItems`) reference it | Run `DROP TABLE IF EXISTS dbo.CartItems;` first (and `OrderItems` once it exists). |
| `secrets.json` appears in Git | It should not (it lives outside the repo) | Remove it from the index and check `.gitignore`. Never commit keys. If a key was pushed, treat it as leaked and change it. |
| Every product call fails: `Invalid column name 'RowVersion'` | `IbnSinaOrders.sql` was not run, or `IbnSinaDatabase.sql` was re-run afterwards (it recreates `Products` without the column) | Run `IbnSinaOrders.sql`. |
| Re-running `IbnSinaDatabase.sql` fails to drop `Products` | `CartItems`, `OrderItems` (and `Orders`) reference it | `DROP TABLE IF EXISTS dbo.OrderItems; DROP TABLE IF EXISTS dbo.Orders; DROP TABLE IF EXISTS dbo.CartItems;` first, then re-run the three scripts in order. |
| `POST /api/Orders` returns 409 `Stock changed while placing your order` | Another buyer or an admin edit changed the product between the read and the save | Retry the request. |
| `POST /api/Orders` returns 400 `Your cart is empty` | Nothing in the cart (for example the order was already placed) | Add items first. |
| Postman: `Self-signed certificate` error | Local HTTPS development certificate | Postman Settings, General, SSL certificate verification OFF (development only). |
| Postman variables empty (`{{token}}` shown literally) | Environment not selected, or the login/register request was not run first | Select "Ibn Sina Local" at the top right and run folder 1 in order. |
| Postman: a happy-path test fails on stock or cart count | Earlier runs changed data, or the cart already had items | The collection registers a fresh user each run (empty cart). For the stock test make sure the first product has at least 3 in stock, or reset the data. |
| Image URL `/images/products/test.jpg` gives 404 in the browser | `wwwroot` folder missing or misspelled, file name differs, `app.UseStaticFiles();` missing or placed after `MapControllers()`, or the API was not restarted | Folders exactly `wwwroot/images/products`, file `test.jpg`, `UseStaticFiles()` right after `UseHttpsRedirection()`, restart. |
| Build error: a product DTO "does not take 8 arguments" (or 9) | Another file builds `ProductListItemDto` or `ProductDetailDto` with the old argument list | The two DTOs now end with `ImageUrl` and `StockStatus`. Update every `new ProductListItemDto(...)`/`new ProductDetailDto(...)` call. |
| Every product call fails: `Invalid column name 'ImageUrl'` | `IbnSinaBatch1.sql` was not run (the entity expects the column) | Run `IbnSinaBatch1.sql`. |
| `PUT /api/Products/{id}` ignores `stock` | By design since B1.4 (`ProductUpdateDto` has no stock) | Change stock in SQL until the Batch 3 stock endpoint exists. |
| `PUT` or `DELETE` product returns 409 `This product was changed by someone else` | `RowVersion` mismatch (another request changed the row) | Reload the product and retry. |
| `PUT`/`POST` product returns 400 `Image URL must start with / or http` | `imageUrl` does not begin with `/`, `http://` or `https://` | Use `/images/products/<file>.jpg` or a full web address. |
| 403 on product or category write calls | Token is not Admin (or the role was changed after the token was issued) | Promote the user in SQL and log in again. |
| `ALTER TABLE ... ADD CONSTRAINT CK_...` fails in `IbnSinaBatch1.sql` | A row already breaks the rule (for example negative stock) | Fix that row, then run the script again. |
| Build error: `IProductRepository` has no `GetActiveAsync` | B1.5 renamed it to `GetActivePageAsync(search, categoryId, page, pageSize)` | Update the caller to the paged method. |
| Postman `04 GET Products` and tests `05`/`06` fail | The list is now `{ items, total, page, pageSize }`, not an array | Read `body.items` (part of B1.9). |
| Build error: `UserDto` "does not take 5 arguments" | B1.6 added `Phone` and `Address` at the end | Update every `new UserDto(...)` (use `UserDto.From(user)`). |
| Build error: `Regex` not found in `AuthService` | Missing `using System.Text.RegularExpressions;` | Add it at the top of `AuthService.cs`. |
| `POST /api/Auth/register` or `PUT /api/Auth/me` returns 400 `Enter a valid phone number.` | Phone has fewer than 8 or more than 15 digits, or contains letters | Use 8 to 15 digits with an optional leading `+`. Spaces and dashes are removed. |
| Dates in JSON have no `Z` | `ConfigureConventions` or `UtcDateTimeConverters.cs` missing | Add both (17.10). |
| Cart shows `canCheckout: false` | Empty cart, a hidden product, stock 0, or a quantity above the current stock | Remove or reduce the offending lines. |
| `PUT /api/Cart/{id}` returns 400 `... is no longer available. Remove it from your cart.` | The product was hidden after it was added (fix #1) | Remove the line with `DELETE /api/Cart/{id}`. |
| Phone or emulator cannot reach the API, requests fail or redirect | `UseHttpsRedirection()` redirects plain http to https (fix #5) | It now runs only outside Development. Use the plain `http` launch profile and the machine's LAN address. |
| Search with a trailing space finds nothing | Search text was not trimmed (fix #3) | `search.Trim()` is now applied in `GetActivePageAsync`. |
| After running `IbnSinaDemoData.sql` the **first order has Id 0** (or cart line Id 0) | `DBCC CHECKIDENT ... RESEED, 0` on a table that **never had a row** makes the next identity 0 | Use the conditional reseed in 17.11 (reseed only if `sys.identity_columns.last_value IS NOT NULL`). |
| Phone typed with Arabic digits (for example ٠١٠...) is rejected | `CleanPhone` keeps only Latin digits | Optional fix in 17.11. |
| `GET /api/Products?page=2147483647` returns 500 | `(page - 1) * pageSize` overflows `int` (the overflow guard was deliberately skipped) | One-line fix in 17.11 (use `long skip`). |

---

## 10. Rules for any AI continuing this work

**Do:**
- Follow Section 1. Keep answers short and mobile-friendly. Lead with the direct answer.
- Give **complete file contents** for new or heavily changed files, with exact file paths and the project they belong to.
- Preserve the **exact names** in 3 (projects, namespaces, class and method names) so new code fits the existing code.
- Keep to the **simple style**: block-bodied methods, explicit types or `var` for obvious cases, small classes, comments only where they teach.
- Explain *why*, and say what the simpler or more advanced alternative would be and what it costs.
- State clearly when something is **not verified** (the assistant could not compile or run .NET).
- Ask for the **exact error text** and the **file** when something fails.
- Keep the Clean Architecture dependency rule: **Domain has no dependencies. Application depends only on Domain. Infrastructure depends on Application. The API depends on Application and Infrastructure.** Controllers contain no database code. Repositories contain no business rules beyond data access queries (the active-only filter is the one agreed exception).
- Mention security and data-protection concerns where relevant (no auth yet, never store plain passwords, secrets out of source control).
- Treat the pharma domain carefully: names, prices and descriptions in seed data are made up. Do not give medical advice, dosing or clinical claims.

**Do not:**
- Introduce MediatR, CQRS, generic repositories, unit of work, AutoMapper, or similar patterns unless the learner asks or the instructor requires them.
- Change target framework or package versions without checking the version match (.NET 7 with EF Core 7.x).
- Rename the existing endpoints or DTO fields without telling the learner what else must change (Swagger, Postman collection, any frontend).
- Overwhelm: more than one project's worth of new files per step is too much.
- Assume the learner's country, currency or language. They never stated them. (The company name suggests the Middle East, but Arabic or English names, currency and units are open questions.)
- Skip verification steps.

**Additional rules learned in Session 11:**
- **Never put secrets in files that go to GitHub.** The project is in a GitHub repository. Use User Secrets (development) or environment variables (production).
- **Never trust a user id from a request body.** Read it from the token with `User.GetUserId()`. Always scope user data queries by that id.
- **Never return `PasswordHash`, refresh token hashes or raw entities.** Use DTOs (`UserDto.From`).
- Keep **package versions on the learner's .NET major version** (7.x, and `System.IdentityModel.Tokens.Jwt` 6.35.0).
- The **role is embedded in the token**: after changing a role, tell the learner to log in again.
- Report what is **not yet tested** honestly (the Cart at the time of writing).
- When the learner says "I will test later", do not assume it works. Ask for results next time.

**Additional rules learned in Session 12:**
- Orders must be **atomic**: validate first, then change and save in **one transaction**. Never decrement stock outside the transaction.
- Always scope order reads by the token's user id and answer **404** (not 403) for other users' orders.
- Order items **snapshot** name and price. Never recompute history from the live product.
- The `Products.RowVersion` column is required by the code. Remind the learner to run `IbnSinaOrders.sql` before running the API after any database reset.
- Keep the Postman collection in sync with the API (names, status codes, DTO fields). Never put real tokens or passwords in committed Postman files.
- If an earlier assistant reply was cut off, re-deliver the missing code instead of assuming the learner has it.

**Additional rules learned in Phase 2 (Flutter plan and Batch 1):**
- `PLAN_1_.md` (embedded in 16.3) is the **owner's source of truth** for the app. Do not change its decisions silently. Propose changes explicitly.
- **Stock is changed only by checkout, cancel, and (later) the admin stock endpoint**, never by `PUT /api/Products/{id}`.
- Money is `decimal` with 2 decimals (EGP). Dates are UTC and must serialize with a trailing `Z` (B1.7).
- Server-computed labels (such as `stockStatus`) are decided **once on the server**, the app never recomputes them.
- Product images are stored as a **relative path** (`/images/products/...`) or a full http(s) address. The app prefixes the API address.
- Follow the numbered steps in 17.1 and 17.8. Give **complete files** for new or heavily changed files. For small edits give the exact lines and say where.
- Keep this file current: after each step, record what was done, what was tested and what was not.
- **When two assistants work in parallel, never write a step the other one has already delivered.** Record the delivered files, review them, and wait for the learner's results. (B1.9 was written by the other assistant on 14 Dec, this assistant only reviewed and recorded it.)
- **Never assume the learner replaced a whole file.** They often apply only the small edit. Ask or use the version they paste. (They kept their own `GetActivePageAsync` and added only the search trim.)
- **Do not push the learner to change a working database.** Offer a backup first.
- **Keep the B1.x step numbers. Never reuse a number for different work.** When another assistant's update file is pasted, record it as written, replace the affected code everywhere, and do not regenerate or redo those steps.

**Conversation tone:** warm, patient, concise. Reassure briefly when the learner feels lost, then give the next concrete action.

---

## 11. Glossary

- **API / endpoint:** the set of operations a backend offers / one method plus path, such as `GET /api/Products`.
- **REST:** conventions for APIs: nouns in URLs, HTTP methods as verbs, stateless requests, JSON.
- **HTTP method:** GET read, POST create, PUT replace/update, PATCH partial update, DELETE remove.
- **Status code:** 2xx success (200 OK, 201 Created, 204 No Content), 4xx client mistake (400 Bad Request, 401 Unauthorized, 403 Forbidden, 404 Not Found, 409 Conflict), 5xx server fault (500).
- **Path parameter / query parameter:** `{id}` in the path (which one thing) vs `?search=` (optional narrowing).
- **JSON:** text format for data: `{ "key": value }`.
- **DTO:** Data Transfer Object, the agreed shape of data going in or out, separate from database entities.
- **Entity:** a class that represents a database table row (`Product`, `Category`).
- **Repository:** a class that reads and writes data for one kind of entity. The interface lives in Application, the implementation in Infrastructure.
- **Service:** a class holding application logic and mapping entities to DTOs.
- **Controller:** receives HTTP requests and returns responses.
- **Dependency injection (DI):** the framework gives each class the objects it needs (registered in `Program.cs`) instead of the class creating them. `AddScoped` means one instance per HTTP request.
- **EF Core:** Entity Framework Core, an ORM that lets C# code query and change the database. `DbContext` is the connection plus tables, `DbSet<T>` is a table, `IQueryable` is a query not yet run.
- **LocalDB:** a lightweight SQL Server included with Visual Studio.
- **Clean Architecture:** layers whose dependencies point toward the Domain so business logic is independent of frameworks and the database.
- **Soft delete:** marking a row inactive (`IsActive = false`) instead of removing it.
- **JWT:** JSON Web Token, a signed token that proves who the caller is. Sent in the `Authorization: Bearer <token>` header (Session 11).
- **Seed data:** sample rows loaded into the database for development.
- **Nullable reference types:** `string?` means "can be null", plain `string` means "should never be null".
- **`record`:** a short type declaration for data-holding types. **`async`/`await`/`Task`:** asynchronous code that waits for I/O without blocking the thread.
- **LINQ:** query methods on collections (`Where`, `Select`, `OrderBy`, `FirstOrDefault`, `Any`, `Take`, `Average`, `ToList`).
- **Big-O:** how the cost of an operation grows with input size (O(1), O(log N), O(N)).
- **Authentication vs authorization:** authentication = who are you (the token is validated, `UseAuthentication`); authorization = what may you do (`[Authorize]`, roles, `UseAuthorization`).
- **JWT access token:** a signed token `header.payload.signature` with claims and an expiry, sent as `Authorization: Bearer <token>`. Signed, not encrypted.
- **Claim:** a fact inside the token (user id, email, name, role).
- **Refresh token:** a long-lived random secret used only to obtain a new access token. Stored hashed on the server, rotated on use, revoked on logout.
- **Rotation:** issuing a new refresh token every time one is used, so the old one stops working.
- **BCrypt / salt:** a deliberately slow password hashing algorithm that mixes in a random salt, so identical passwords give different hashes.
- **401 / 403 / 404 (auth context):** 401 no valid identity, 403 identity known but not allowed, 404 not found (also used to hide other users' data).
- **User Secrets:** a development-only store of configuration values kept in the user's profile, outside the repository (`secrets.json`).
- **ClockSkew:** the tolerance JWT validation adds around the expiry time (default 5 minutes, set to 0 here).
- **Extension method:** a static method that looks like it belongs to another type (`User.GetUserId()`).
- **cURL:** a command-line tool that sends HTTP requests (`curl.exe` on Windows).
- **Idempotent script:** a SQL script that can be run more than once without damage (`IF OBJECT_ID(...) IS NULL CREATE TABLE ...`).
- **Transaction:** a group of database changes that either **all succeed (commit)** or **all are undone (rollback)**. Used so an order, its items, the stock change and the cart clearing never end up half done.
- **Atomic:** all-or-nothing.
- **Snapshot (order items):** copying the product name and price into the order item at purchase time, so later catalog changes do not alter past orders.
- **IDOR (Insecure Direct Object Reference):** a flaw where changing an id in the URL exposes another user's data. Prevented here by always filtering by the token's user id and answering 404.
- **Optimistic concurrency / RowVersion:** detect that someone else changed the same row meanwhile (SQL `ROWVERSION` column plus EF `IsRowVersion()`), instead of locking rows. A conflict throws `DbUpdateConcurrencyException` (mapped to 409).
- **409 Conflict:** the request is valid but clashes with the current state (duplicate name, stock changed).
- **Postman collection / environment / variable:** a collection is a saved group of requests, an environment holds variables such as `{{baseUrl}}` and `{{token}}`, and the Collection Runner runs all requests in order and reports pass/fail for the test scripts.
- **Static files / `wwwroot`:** files an ASP.NET Core app serves as they are (images, CSS). Everything inside is public.
- **CHECK constraint:** a rule enforced by SQL Server itself (`Stock >= 0`, `Quantity > 0`), a last safety net below the application code.
- **StockStatus:** the server-computed label `InStock`, `Low` or `OutOfStock` derived from stock and the `Inventory:LowStockThreshold` setting (default 20).
- **Pagination:** returning a list in pages (`page`, `pageSize`) with a `total`, so the app can scroll through many items (B1.5).
- **DTO position (records):** positional records are matched **by position**, so adding a field means updating every place that constructs them.
- **Flutter / provider / Antigravity:** Flutter builds the Android app, `provider` is the simple state-management package chosen in the plan, Antigravity is the AI agent that will write the Flutter code from the plan.
- **PagedResult:** `{ items, total, page, pageSize }`, the shape of paged lists. The app stops loading when `page * pageSize >= total`.
- **Value converter (EF Core):** code that transforms a value when it is written to or read from the database (here: mark dates as UTC).
- **`isAvailable` / `canCheckout` (cart):** server-decided flags. A line is available when its product is active and has stock above 0. Checkout is possible when the cart is not empty and every line is available and within stock.

---

## 12. Reference material created during the chat

- **Study guide #1** (Claude Doc): the OOP project, Part 1 concepts and Part 2 line-by-line code walkthrough, sections 1 to 33: https://claude.ai/artifact/8TbgL6fpbJ6aHGknL8qAe3
- **Study guide #2** (Claude Doc): Backend Session 9 concepts, draft Products spec, Clean Architecture overview and pharma adaptation, sections 1 to 13: https://claude.ai/artifact/YYTaFgC4CicynP4s2FBrQL
- **Zips and scripts produced:** `SchoolManagement.zip`, `DataStructuresLab.zip`, `CreateDatabase.sql` (generic, replaced), `IbnSinaDatabase.sql` (current).
- **Uploaded course material:** `Session_1_Backend.pptx` and `.PDF` (the Session 9 deck), `Session_2_Backend.PDF` (course Session 10: connect SQL + Products API), `Session_3_Backend.PDF` (course Session 11: Auth + Cart), and the Data Structures PDF (a different course's "Session 3").
- **Scripts produced for the database:** `IbnSinaDatabase.sql` (Categories, Products and seed data, destructive on re-run) and `IbnSinaUsersAndCart.sql` (Users and CartItems, idempotent).
- **Session 12 artifacts:** `IbnSinaOrders.sql` (RowVersion column, Orders, OrderItems), `IbnSina.postman_collection.json` and `IbnSina.postman_environment.json` (embedded in Section 15.9), and the uploaded deck `Session_4_Backend__2_.PDF`.
- **Phase 2 artifacts:** `PLAN_1_.md` (embedded in 16.3), `IbnSina_Pharma_design_system_4_.html` (digest in 16.4, hosted at https://claude.ai/artifact/PoP7i8gttqKyF1znkKj64S), `IbnSinaBatch1.sql` (embedded in 17.5).
- **B1.9 artifacts (written by the other assistant, uploaded 14 Dec 2026):** `IbnSinaDemoData.sql` (embedded in 17.11) and the 36-request `IbnSina.postman_collection.json` (embedded in 15.9). The environment file is unchanged (two new variables, `page1Ids` and `productsTotal`, are created automatically by the scripts).
- **Complete list of files produced by the assistant over time:** `SchoolManagement.zip`, `DataStructuresLab.zip`, `CreateDatabase.sql` (generic, replaced), `IbnSinaDatabase.sql`, `IbnSinaUsersAndCart.sql`, `IbnSinaOrders.sql`, `IbnSinaBatch1.sql`, `IbnSina.postman_collection.json`, `IbnSina.postman_environment.json`, and this `PROJECT_CONTEXT.md`.
- **GitHub:** the learner uploaded the project to a GitHub repository (not visible to the assistant).

---

## 13. Session 2 PDF (course "Session 10"): review, coverage check and the full database schema

### 13.1 Numbering note (the decks are labelled inconsistently)

The uploaded file `Session_2_Backend.PDF` is titled **"Session 2 — Connect SQL + Products API"** (week 5), but its agenda says **"Session 10"**, and its last slide calls the next one **"Session 3"**. In the course's own numbering: S9 = Backend Session 1 (spec), **S10 = Backend Session 2 (this one: connect SQL, build Products APIs)**, S11 = Backend Session 3 (JWT auth, register/login, cart CRUD), S12 = Orders and Postman end-to-end. Throughout this file, "Session 10" means this deck.

### 13.2 What the deck teaches

- **Connection string** = the address the API uses to find SQL Server. Parts: `Server=` (PC name, `.`, `(localdb)\MSSQLLocalDB` or `.\SQLEXPRESS`), `Database=` (the deck uses `InternOnlineOrders`), `Trusted_Connection=True` (Windows login, no SQL password), `TrustServerCertificate=True` (fine for local dev only).
- **Wiring is two files:** `appsettings.json` holds `ConnectionStrings:DefaultConnection`, and `Program.cs` calls `AddDbContext<AppDbContext>(options => options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection")))`. Flow: `appsettings.json` then `Program.cs` then SQL Server.
- **Connect checklist:** (1) open SSMS and find the server name; (2) run `Database/CreateDatabase.sql` (creates `InternOnlineOrders` + seed products); (3) set `Server=` in `appsettings.json`; (4) the same in `appsettings.Development.json` if it contains a connection string (that file **overrides** `appsettings.json` in Development); (5) confirm `AddDbContext` + `UseSqlServer` in `Program.cs`; (6) run the API (F5), Swagger at `/swagger`; (7) if it fails: is the SQL service running, is the server name right, was the database created.
- **SQL vs NoSQL:** SQL is the project's choice (tables and relationships, strong consistency, good for stock and orders, SQL Server + EF Core). NoSQL is awareness only (documents, fewer joins, logs/feeds, MongoDB/Redis).
- **Shared schema** (ER diagram, slide 12) and **schema responsibilities** (slide 13). See 13.6.
- **Layers, from DB to JSON (slide 14):** Request, Controller (HTTP, validates input, calls the service), DTO (data contract), Service/Logic (business rules, coordinates with the data layer), DbContext (EF Core data access), SQL Server. **Layer rules (slide 15):** models are tables in code; DbContext is the EF Core gateway; controllers are the HTTP boundary (routes and status codes); DTOs are the JSON contracts; **never return `PasswordHash` or raw entities blindly; keep the DB shape separate from the API response shape.**
- **Product endpoints to build today (slides 16 and 17):** list `GET /api/Products` (active only), search `?search=phone` (name/description), filter `?categoryId=2`, detail `GET /api/Products/{id}` (200 or 404). Path = which resource, query string = how to filter; filtering belongs on the server so web and mobile share one rule; filters combine freely; also useful: `GET /api/Categories` for filter dropdowns.
- **Suggested response DTO fields (slide 18):** `id` (int), `name`, `price` (decimal), `stock` (int, availability hint), `categoryId / name` (filter UI), `isActive` (bool, "usually true only").
- **Lab (55 min):** set the connection string, run the SQL script, confirm `AddDbContext`/`UseSqlServer`, run the API (Swagger opens with no SQL error), implement `GET /api/Products` per the Session 9 spec, add `?search=` and `?categoryId=`, demo "all / search=Mouse / categoryId=1". **Deliverable:** project connected to SQL Server with working product listing/search/filter.
- **Exit check, with answers:** what a connection string tells the app (where the database is and how to log in); `DefaultConnection` is stored in `appsettings.json` under `ConnectionStrings`; `Program.cs` calls `AddDbContext`/`UseSqlServer`; `search=Mouse` should return the seeded Wireless Mouse (with the instructor's data; in the learner's pharma data use an equivalent such as `search=Paracetamol`); DTOs instead of raw entities because the database shape must stay separate from the API shape and internal fields (for example a password hash) must never leak.

### 13.3 Coverage check against "Product Endpoints to Build Today"

| Requirement from the deck | Status in the learner's project |
|---|---|
| `GET /api/Products` (active only) | Implemented (`ProductsController.GetAll`, repository filters `IsActive`). |
| `?search=` on name or description | Implemented (`Contains` on `Name` or `Description`). |
| `?categoryId=` | Implemented, combinable with search. |
| `GET /api/Products/{id}`, 200 or 404 | Implemented (`GetById`; inactive counts as 404). |
| `GET /api/Categories` | Implemented (plus `GET /api/Categories/{id}`). |
| Connection string in `appsettings.json` and `AddDbContext`/`UseSqlServer` in `Program.cs` | Implemented in the code given. Database name is `IbnSinaPharma`, not `InternOnlineOrders`. |
| DTOs instead of raw entities | Done (`ProductListItemDto`, `ProductDetailDto`, `CategoryDto`). |
| Response fields `id, name, price, stock, categoryId/name` | Done. |
| Response field `isActive` | **Not included on purpose** (the list only returns active rows, so it would always be `true`). Open decision, see 13.8. |
| (Not required) POST, PUT, DELETE for products and categories | Implemented as an extra at the learner's request. |

So **the whole Session 10 list is covered by the code that was given**. What is not proven is that it runs against the learner's database.

### 13.4 Learner-reported status (23 November 2026)

The learner wrote: "I think we already did the connection string and created the .sql db and ran the API in Swagger and implemented the GET and POST and DELETE stuff". No error output or test results were pasted, so treat these as **probably done, unconfirmed**. They also stressed again: **the data is pharma and cosmetics (shampoos, conditioners, medicine), not general data.** The learner uploaded an AI-generated explanation of the ER diagram (reviewed in 13.6).

### 13.5 Differences between the course setup and the learner's setup

- **Layers:** the course shows Controller, DTO, Service, DbContext. The learner's solution adds a **Repository** layer between Service and DbContext (because Clean Architecture was requested). It is a valid superset; the data still flows Controller to Service to data access.
- **Database name:** course `InternOnlineOrders`, learner `IbnSinaPharma`.
- **Seed data:** course seed is electronics/clothing/books (the instructor's `Database/CreateDatabase.sql`), learner's seed is pharma and cosmetics (`IbnSinaDatabase.sql`). The instructor's script **has not been seen by the assistant**. Whether the learner received it is an open question.
- **Parameter name:** the Session 10 title slide mentions `category=` but every other slide uses **`categoryId`**. The code uses `categoryId`.
- **Context class name:** slide 7 shows `ApplicationDbContext`, slide 8 uses `AppDbContext`. The code uses `AppDbContext`.

### 13.6 The full database schema (merged from the diagram, slide 13 and the AI explanation)

**Three sources, in order of authority:** (1) the instructor's SQL script (not yet seen, the real truth); (2) slide 13 "Schema Responsibilities" (written text, more detailed); (3) the ER diagram on slide 12 (a **simplified** picture). An AI-written explanation of the diagram was supplied by the learner and was reviewed: it is **accurate to the diagram** and a good teaching text, but it describes only what the picture shows, so it misses the extra details in slide 13. Example money amounts in it use "EGP" for illustration only.

**Tables and columns as drawn in the ER diagram (snake_case, SQL types):**

- **Users:** `user_id` INT PK, `name` VARCHAR(100), `email` VARCHAR(150), `password_hash` VARCHAR(255), `created_at` DATETIME.
- **Categories:** `category_id` INT PK, `name` VARCHAR(100), `description` VARCHAR(255), `created_at` DATETIME.
- **Products:** `product_id` INT PK, `category_id` INT FK, `name` VARCHAR(150), `description` TEXT, `price` DECIMAL(10,2), `stock_quantity` INT, `created_at` DATETIME.
- **CartItems:** `cart_item_id` INT PK, `user_id` INT FK, `product_id` INT FK, `quantity` INT, `added_at` DATETIME.
- **Orders:** `order_id` INT PK, `user_id` INT FK, `order_date` DATETIME, `status` VARCHAR(50), `total_amount` DECIMAL(10,2).
- **OrderItems:** `order_item_id` INT PK, `order_id` INT FK, `product_id` INT FK, `quantity` INT, `unit_price` DECIMAL(10,2), `subtotal` DECIMAL(10,2).

**Extra details only in the written text (slide 13):**

- Users: identity + `PasswordHash` (never plain text).
- Categories: **unique name**.
- Products: name, price, stock, **`IsActive`**, `CategoryId`.
- CartItems: `UserId + ProductId + Quantity` with a **unique (UserId, ProductId) pair**.
- Orders: **order number**, status, total, **shipping address**, `UserId`.
- OrderItems: a **snapshot of `ProductName` + `UnitPrice` + `Quantity`**. Reason: catalog prices can change tomorrow, so orders must stay historically correct.

**Relationships (all one-to-many, crow's foot):** Users to Orders (`Orders.user_id`), Users to CartItems, Orders to OrderItems, Products to OrderItems, Products to CartItems, Categories to Products (`Products.category_id`). The foreign key always lives in the **child** (the "many" side) table.

**Design points from the explanation that are worth remembering:**

- There is **no separate Cart table**: cart rows attach directly to a user.
- A product belongs to **one** category (many-to-many would need a junction table).
- `CartItems` (not yet bought) and `OrderItems` (purchased, historical) are separate on purpose.
- `unit_price` on an order item is the **price at purchase time**, while `Products.price` is the current price.
- `subtotal` is stored even though it equals `quantity x unit_price`.
- The diagram does not show optionality, unique email, payments, shipping, reviews, discounts or stock reservation.
- Splitting into tables avoids duplicating customer and product data (normalization).

**Naming conflict to resolve with the real script:** the diagram uses `snake_case` (`stock_quantity`, `category_id`) and no `IsActive`, while slide 13 uses PascalCase names (`IsActive`, `CategoryId`, `PasswordHash`, `UserId`, `ProductName`, `UnitPrice`). The learner's code currently assumes **`Id`, `CategoryId`, `Name`, `Description`, `Price`, `Stock`, `IsActive`** and category columns **`Id`, `Name`, `Description`**. If the real script differs, map names with `[Column("...")]` or `HasColumnName(...)`, or rename the properties.

**Query to read the real column names** (run in SQL Server Object Explorer or SSMS, against the instructor's database):

```sql
SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE, IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN ('Products', 'Categories')
ORDER BY TABLE_NAME, ORDINAL_POSITION;
```

### 13.7 Design sketch for the entities still to come (Sessions 11 and 12), adapted to a pharmacy buyer (Users and CartItems are now implemented, see Section 14. Orders and OrderItems are still only a sketch, see 14.12)

**Unverified until the instructor's script is seen. Use PascalCase names that match the existing entities.**

- `User`: `Id`, `Name`, `Email` (unique), `PasswordHash`, `CreatedAt`. For the pharma app a user is probably a **pharmacy account** (consider `PharmacyName` later).
- `CartItem`: `Id`, `UserId`, `ProductId`, `Quantity`, `AddedAt`. Unique index on (`UserId`, `ProductId`). Adding the same product again increases the quantity instead of creating a second row.
- `Order`: `Id`, `OrderNumber`, `UserId`, `OrderDate`, `Status`, `TotalAmount`, `ShippingAddress`.
- `OrderItem`: `Id`, `OrderId`, `ProductId`, `ProductName` (snapshot), `UnitPrice` (snapshot), `Quantity`, optionally `Subtotal`.
- Order submit (Session 12) must run in **one transaction**: re-check stock for each cart item, subtract stock, create the order and its items from the cart (copy name and price into the snapshot), clear the cart. Use a clear 400 message when stock is insufficient.
- Never return `PasswordHash`. Output DTOs for users must exclude it.
- Folder placement stays as before: entities in `Domain/Entities`, DTOs/interfaces/services in `Application`, EF mapping and repositories in `Infrastructure`, controllers in `IbnSina`.

### 13.8 Open questions for the learner (answers change the next steps)

1. **Do you have the instructor's `CreateDatabase.sql`?** If yes, are you using it or our pharma script `IbnSinaDatabase.sql`? If the instructor's script is the one your team shares, paste the result of the column query in 13.6 so the entities can be aligned.
2. **Should the product DTOs include `isActive`** to match slide 18 exactly? Recommendation: keep it out of the public GET (always true) unless the instructor or the team's merged spec insists. If added, it is a one-line change in each DTO and in the two mapping methods.
3. **Which results have you actually seen?** (Swagger loads, `GET /api/Products` returns the pharma items, `search=Paracetamol` works, POST returns 201.) Pasting any error makes the next fix faster.
4. Is the **catalog public or only for logged-in pharmacies** in your real app (this decides how Session 11's JWT is applied)?


### 13.9 Answers received (23 November 2026) and how-to for running SQL

- **Instructor script:** not received. The learner pasted `IbnSinaDatabase.sql` as what they currently use. The entities already match it, so no code change is needed. When the instructor's script arrives, run the column query in 13.6 and align names. The deck refers to it as `Database/CreateDatabase.sql`, so the learner may ask the instructor where it is shared.
- **Swagger results:** list, get-by-id and search work. PUT and DELETE untested, POST unconfirmed.
- **Learner confusion about running queries:** after running the script once, the learner could not see a database dropdown ("master is not showing at the top nor is anything else") and did not know how to run queries again.

**How to run SQL in Visual Studio 2022 (what the learner needs):**

1. **View, SQL Server Object Explorer.**
2. Expand **SQL Server, (localdb)\MSSQLLocalDB, Databases, IbnSinaPharma** (right-click **Databases, Refresh** if it is not listed).
3. **Right-click `IbnSinaPharma`, New Query.** The window is then connected to that database. If no database dropdown is visible, start the query with `USE IbnSinaPharma;`, which works regardless.
4. Type the query and click the green **Execute** arrow (or **Ctrl+Shift+E**). If text is selected, only the selection runs. Results show in the bottom panel.
5. No typing needed to view rows: expand **Tables**, right-click `dbo.Products`, **View Data**.
6. **Do not re-run the full setup script** unless a reset is wanted: it drops and recreates both tables and erases anything created through POST.

Handy checks: `SELECT DB_NAME();` (which database am I in), `SELECT Id, Name, Price, Stock, IsActive FROM dbo.Products;`, `SELECT * FROM dbo.Categories;`, `SELECT Id, Name, IsActive FROM dbo.Products WHERE IsActive = 0;` (soft-deleted rows stay in the table).

**Test list handed to the learner for the write endpoints:** `PUT /api/Products/1` with a changed price returns 200 (and the change shows in `GET` and in SQL); `PUT /api/Products/9999` returns 404; `PUT` with `categoryId` 99 returns 400; `DELETE /api/Products/2` returns 204, then `GET /api/Products/2` returns 404 while SQL shows the row with `IsActive = 0`; `DELETE /api/Products/9999` returns 404; `POST /api/Categories` new name returns 201, `PUT /api/Categories/{newId}` rename returns 200, `DELETE /api/Categories/{newId}` returns 204, `DELETE /api/Categories/1` returns 409.

### 13.10 Confirmed results, fixes and explanations (23 November 2026, later message)

**Learner's test results:** `POST /api/Products` returned 201 and the row appeared in SQL and in GET. `PUT` returned 200 and the change showed in both GET and SQL. `DELETE` returned 204; repeating it returned 404; `GET /api/Products/{id}` then returned 404; the product no longer appears in the list but **the row is still in the SQL table**. `POST /api/Categories` returned 201, `PUT` worked, category `DELETE` not yet tested. Swagger labelled the 201, 204 and 404 responses **"Undocumented"**.

**1. "Undocumented" in Swagger is cosmetic.** It means the API works (the status code was returned) but the Swagger document does not declare that code. Fix applied: `[ProducesResponseType(...)]` attributes under the HTTP verb attribute of each action (see the updated controller code in 7.4). They change documentation only, not behaviour. Success results that carry data declare the type (`typeof(ProductDetailDto), StatusCodes.Status201Created`). `StatusCodes` comes from `Microsoft.AspNetCore.Http`, which is an implicit using in Web API projects (add the `using` line if implicit usings are off).

**2. The product row staying in SQL is correct, not a bug.** `DELETE /api/Products/{id}` is a **soft delete**: it sets `IsActive = 0`. The API then hides the product everywhere (list, search, get-by-id, update, delete all treat it as not found, which is why a second DELETE returns 404). Check in SQL with `SELECT Id, Name, IsActive FROM dbo.Products WHERE Id = <id>;`. **Reasons:** later `CartItems` and `OrderItems` will reference products by foreign key, a hard delete would fail or erase order history, and the course slides say "Return Active products only". **If a hard delete is ever required:** add `DeleteAsync(Product)` to `IProductRepository`/`ProductRepository` (`_context.Products.Remove(...)` then `SaveChanges`) and call it from `ProductService.DeleteAsync`. It will fail with a foreign key error once any cart or order refers to the product, so it must then be refused with 409. Not applied. Optional later: an endpoint to reactivate a product.

**3. Category DELETE is deliberately different:** it is a **hard delete** (the row is removed) but is refused with **409 Conflict** while the category still has products (soft-deleted ones count). Test with a freshly POSTed category.

**4. Dependency injection is already implemented** (nothing to add). In `Program.cs`: `AddDbContext<AppDbContext>(...)`, `AddScoped<IProductRepository, ProductRepository>()`, `AddScoped<ICategoryRepository, CategoryRepository>()`, `AddScoped<ProductService>()`, `AddScoped<CategoryService>()`. Constructors ask for what they need: `ProductsController(ProductService)`, `ProductService(IProductRepository, ICategoryRepository)`, `ProductRepository(AppDbContext)`. **Scoped** means one instance per HTTP request, so a controller, its service and both repositories share the same `AppDbContext` within one request. This matters: the `Category` loaded in `ProductService` is the same tracked object as the one on the product, which is why `UpdateAsync` works. Other lifetimes (not used yet): **Singleton** (one instance for the whole app, for example a token service later) and **Transient** (a new instance every time it is requested). Services are registered as concrete classes. Registering `IProductService`/`ICategoryService` interfaces is an optional improvement for testing.

**5. Error handling now has three layers:** (a) `[ApiController]` returns **400** automatically for unparseable values, missing or invalid fields on the input DTOs and malformed JSON. (b) Controllers catch the **expected** errors thrown by services (`ArgumentException` to 400, `InvalidOperationException` to 409) and `null`/`false` results map to 404. (c) **New:** a global handler `app.UseExceptionHandler(...)` placed first in the pipeline in `Program.cs` catches everything else (for example the database being unreachable), logs it with `ILogger<Program>` and returns `500` with `{ "message": "Something went wrong on the server." }` instead of an exception page. Test: temporarily misspell the database name in `appsettings.json`, call a GET, expect 500 plus that message, then restore it. Needs `using Microsoft.AspNetCore.Diagnostics;`.


---

## 14. Session 3 (course "Session 11"): Authentication, Roles, Refresh Tokens and the Cart

### 14.1 Numbering and what the deck says

The file `Session_3_Backend.PDF` is titled **"Session 3 — Auth + Cart CRUD"** (week 6), and internally "Session 11". It follows S9 (spec) and S10 (SQL + Products). The next one is **S12 (Order submission, transactions and stock, shared Postman collection, full end-to-end team test)**. (Do not confuse it with the **Data Structures** deck, which was also called "Session 3" but belongs to a different course, see Section 5.)

Deck content (all slides):
- **Where we are:** done S9 + S10 (REST spec, SQL connected, Products APIs); **today S11: JWT auth, register/login, cart CRUD**; next S12.
- **Agenda (120 min):** warm-up 10 (why the cart needs identity, then spec Auth + Cart), auth concepts 35 (register/login, hashing, JWT, Authorize header), CRUD and errors 15 (cart operations and the status code map), hands-on lab 50 (spec Auth + Cart first, then implement and negative tests), recap 10 (prove the cart works only with a Bearer token).
- **Why authentication first:** catalog = store window (public browse OK); cart = personal basket (must know WHO before read/write); orders = personal purchase history (must be protected).
- **JWT flow (diagram):** 1 Register (name, email, password) then 2 Login (email, password) then 3 the server validates credentials and returns a signed JWT (header, payload, signature) then 4 the client sends the token in the `Authorization` header and the server verifies it before granting access to Cart and Orders. Key points: JWT is stateless and secure, the token is sent with each request, the server verifies it before granting access.
- **Auth steps:** Register (create user, BCrypt hash, return JWT), Login (verify hash, issue JWT), call API with header `Bearer <token>`, authorize (the server maps token to user id).
- **Auth endpoints:** `POST /api/Auth/register` (body `fullName, email, password`; 201 + token; 400 duplicate email), `POST /api/Auth/login` (body `email, password`; 200 + token; 401 bad credentials), `GET /api/Auth/me` (Bearer token; 200 profile; 401).
- **Security rules ("non-negotiable"):** never store plain-text passwords (use BCrypt); never return `PasswordHash` in JSON; **never trust a `userId` from the request body, read it from the token**; protected controllers use `[Authorize]`; missing or invalid token gives 401; header format `Authorization: Bearer <token>`.
- **Cart CRUD map:** `POST /api/Cart` (add product + qty), `GET /api/Cart` (**my cart lines only**), `PUT /api/Cart/{id}` (change quantity), `DELETE /api/Cart/{id}` plus `DELETE /api/Cart` (clear).
- **Error handling map:** 400 bad request (invalid quantity, missing fields), 401 unauthorized (no or bad token), 404 not found (product or line missing), 201/200 success.
- **Negative tests you must run:** cart without token gives 401; cart with garbage token gives 401; add an invalid `productId` gives 404/400; quantity 0 or negative gives 400; **update another user's cart line id gives 404 ("not found for you")**; register the same email twice gives 400.
- **Lab (50 min):** first 10 to 15 minutes: design the **Auth + Cart spec** (new work, not done in S9); implement register and login returning a JWT; protect Cart with `[Authorize]` and scope by the token's user id; Postman flow register, login, Bearer, add/update/delete; run the negative tests; **pair-break** (a teammate tries to break your API for 10 minutes). **Deliverable: Auth + Cart spec AND working protected Cart CRUD.**
- **Exit check:** where should the user id for cart queries come from (the token)? 401 vs 404 (401: no/invalid identity; 404: you are identified, but that thing does not exist for you)? Why hash passwords instead of storing them (a database leak must not expose passwords; BCrypt is one-way and salted)? Show login, add 2 items, update, delete. Is the Postman folder for Auth + Cart drafted?

### 14.2 What the learner asked for (decisions made with them)

- **Cart semantics:** "read" in the cart means **only the currently logged-in user's own cart**, tied to their token. Confirmed and implemented: the user id comes from the token and every query filters by it.
- **Roles:** the **admin must be able to assign and change user roles**; the role should **not** be chosen at registration. Implemented: register always creates `User`; `PUT /api/Users/{id}/role` (Admin only) changes it; the first admin is created once with a SQL `UPDATE`.
- **Refresh token:** "research it and apply it if easy". Implemented (one refresh token per user, stored hashed, rotated on use, revoked on logout).
- **Token expiry:** configurable (`AccessTokenMinutes` 30, `RefreshTokenDays` 7), `ClockSkew = 0`.
- **Swagger:** nothing was set up before. Added the **Authorize** button (Bearer scheme).
- **cURL:** asked to learn it and "maybe implement it". It is a client tool, nothing to implement. Taught `curl.exe` basics (see 14.10).
- **GitHub:** the learner uploaded the project to GitHub. Hence: the JWT secret is kept in **User Secrets**, never in the repo. The repo only contains a placeholder in `appsettings.json`. (The assistant cannot see the repository.)
- **Simplicity:** "do not over complicate things." No ASP.NET Identity, no MediatR, no AutoMapper.
- **.NET version question:** see 14.12.

### 14.3 Status (29 November 2026)

| Part | Status |
|---|---|
| Steps 1 to 3 (SQL script, Domain, Application for Auth) | Built, 0 errors (learner confirmed). |
| Step 4 (Infrastructure) and Step 5 (API, Swagger, secrets) | Delivered. **Learner reported "everything works"** after testing in Swagger (individual test results were not itemized). |
| Step 6 (Cart: entity, DTOs, repository, service, controller) | Built and **mostly tested by the learner on 30 Nov, all worked**. |
| Products and Categories write endpoints | **Still public** (no `[Authorize]` yet). See 14.12. |
| Auth + Cart **spec document** (a deck deliverable) | Not written as a separate document. 14.4 can serve as its basis. |
| Postman collection (Auth + Cart folder) | Not created. cURL basics taught. |

### 14.4 Auth + Cart spec (as implemented)

| Endpoint | Auth | Body | Success | Errors |
|---|---|---|---|---|
| `POST /api/Auth/register` | public | `fullName, email, password` (password min 8), optional `phone` (cleaned, 8 to 15 digits, optional leading `+`) | 201 + `{ token, expiresAt, refreshToken, user }` | 400 duplicate email, invalid fields or invalid phone |
| `POST /api/Auth/login` | public | `email, password` | 200 + same shape | 401 `Invalid email or password.` |
| `POST /api/Auth/refresh` | public (the refresh token is the credential) | `refreshToken` | 200 + new pair (old refresh token stops working) | 401 invalid or expired |
| `GET /api/Auth/me` | Bearer | none | 200 `{ id, fullName, email, role, createdAt, phone, address }` (dates end with `Z`) | 401 |
| `PUT /api/Auth/me` | Bearer | `fullName` (required), optional `phone`, optional `address` (email cannot be changed here) | 200 updated user | 400 invalid, 401 |
| `POST /api/Auth/logout` | Bearer | none | 204 (refresh token revoked) | 401 |
| `GET /api/Users` | Bearer + role Admin | none | 200 list of users | 401, 403 |
| `PUT /api/Users/{id}/role` | Bearer + role Admin | `role` (`User` or `Admin`) | 200 updated user | 400 invalid role or own id, 401, 403, 404 |
| `GET /api/Cart` | Bearer | none | 200 `{ items: [ { id, productId, productName, unitPrice, quantity, lineTotal, imageUrl, stock, isAvailable } ], totalAmount, itemCount, canCheckout }` (own lines only; `totalAmount` counts **available lines only**; `itemCount` is the sum of quantities; `canCheckout` is decided by the server) | 401 |
| `POST /api/Cart` | Bearer | `productId, quantity` (both >= 1) | 201 + the cart line (existing line is increased, not duplicated) | 400 quantity < 1 or above stock, 401, 404 product missing or inactive |
| `PUT /api/Cart/{id}` | Bearer | `quantity` (>= 1) | 200 + the cart line | 400 invalid, above stock, **or the product is hidden** (`... is no longer available. Remove it from your cart.`), 401, 404 line not yours or missing. `DELETE` of such a line still works |
| `DELETE /api/Cart/{id}` | Bearer | none | 204 | 401, 404 |
| `DELETE /api/Cart` | Bearer | none | 204 (clear, also 204 if already empty) | 401 |

**401 vs 403 vs 404:** 401 = no valid token (who are you?). 403 = valid token but the role is not allowed (Admin only endpoints). 404 = identified, but that thing does not exist **for you**, which deliberately hides other users' cart lines.

### 14.5 Architecture additions

Same four projects. New abstractions follow the dependency rule: **interfaces in Application, implementations in Infrastructure**.

- `Application` defines `IUserRepository`, `ICartRepository`, `IPasswordHasher`, `ITokenService`. `AuthService`, `UserService`, `CartService` use only those.
- `Infrastructure` implements them: `UserRepository`, `CartRepository` (EF Core), `BCryptPasswordHasher` (BCrypt.Net), `JwtTokenService` (System.IdentityModel.Tokens.Jwt). `JwtSettings` (bound from the `Jwt` config section) lives in `Infrastructure.Auth`.
- The API project holds the controllers, the JWT bearer validation setup and the Swagger Authorize button. `ClaimsPrincipalExtensions.GetUserId()` reads the user id from the token.
- `CartService` also depends on `IProductRepository` (existing) to check that a product is active and has stock.

### 14.6 Setup details

- **NuGet (Infrastructure):** `BCrypt.Net-Next` (latest stable) and `System.IdentityModel.Tokens.Jwt` **6.35.0** (pinned to the 6.x line that JwtBearer 7 expects; do not take the newest). `Microsoft.EntityFrameworkCore.SqlServer` 7.x already installed.
- **NuGet (API `IbnSina`):** `Microsoft.AspNetCore.Authentication.JwtBearer` a **7.x** version. If `Domain.Constants.Roles` is not found in a controller, add a project reference from the API to Domain.
- **User Secrets (API project, right-click, Manage User Secrets):** `{ "Jwt:Key": "<your own text, at least 32 characters>" }`. Stored in the learner's user profile, **not** in the repository. A teammate who clones the repo must set their own. `appsettings.json` only holds `"Key": "SET-THIS-IN-USER-SECRETS"`. `Program.cs` throws a clear error at start-up if the key is missing or under 32 characters (HMAC-SHA256 needs a long key).
- **Database:** run `IbnSinaUsersAndCart.sql` (below). It is idempotent (creates tables only if missing) and does not touch Products or Categories. **If `IbnSinaDatabase.sql` is ever re-run, first run `DROP TABLE IF EXISTS dbo.CartItems;`**, otherwise SQL Server cannot drop `Products` (foreign key).
- **First admin:** register through Swagger, then in SQL: `UPDATE dbo.Users SET Role = N'Admin' WHERE Email = N'<email>';` and **log in again** (the role is inside the token, so an old token still says User).

### 14.7 Full code (Session 11 additions and changed files)

#### Database script `IbnSinaUsersAndCart.sql`

```sql
-- Ibn Sina pharma app: Users (login) and CartItems (cart) tables.
-- SAFE TO RUN MORE THAN ONCE: it only creates a table if it does not exist yet.
-- It does NOT touch Products or Categories.
--
-- IMPORTANT: if you ever re-run IbnSinaDatabase.sql (the one that rebuilds Products),
-- run this FIRST, otherwise SQL Server refuses to drop Products (CartItems points to it):
--     DROP TABLE IF EXISTS dbo.CartItems;

USE IbnSinaPharma;
GO

IF OBJECT_ID(N'dbo.Users', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Users
    (
        Id                    INT IDENTITY(1,1) PRIMARY KEY,
        FullName              NVARCHAR(100) NOT NULL,
        Email                 NVARCHAR(150) NOT NULL UNIQUE,   -- no two accounts with the same email
        PasswordHash          NVARCHAR(255) NOT NULL,          -- BCrypt hash, never the real password
        Role                  NVARCHAR(20)  NOT NULL DEFAULT N'User',   -- 'User' or 'Admin'
        RefreshTokenHash      NVARCHAR(100) NULL,              -- hash of the current refresh token
        RefreshTokenExpiresAt DATETIME2     NULL,
        CreatedAt             DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME()
    );
END
GO

IF OBJECT_ID(N'dbo.CartItems', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.CartItems
    (
        Id        INT IDENTITY(1,1) PRIMARY KEY,
        UserId    INT NOT NULL REFERENCES dbo.Users(Id),
        ProductId INT NOT NULL REFERENCES dbo.Products(Id),
        Quantity  INT NOT NULL,
        AddedAt   DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
        CONSTRAINT UQ_CartItems_User_Product UNIQUE (UserId, ProductId)   -- one line per product per user
    );
END
GO

-- Check: both tables should be listed
SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME IN (N'Users', N'CartItems');
GO

-- LATER (after you register your own account through Swagger), make yourself the first admin.
-- Replace the email, select that one line and execute it:
-- UPDATE dbo.Users SET Role = N'Admin' WHERE Email = N'your-email@example.com';
-- SELECT Id, FullName, Email, Role FROM dbo.Users;
```

#### Domain project

`Domain/Constants/Roles.cs`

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

`Domain/Entities/User.cs`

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

`Domain/Entities/CartItem.cs`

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

#### Application project: DTOs

`Application/DTOs/RegisterDto.cs`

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

`Application/DTOs/LoginDto.cs`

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

`Application/DTOs/RefreshRequestDto.cs`

```csharp
using System.ComponentModel.DataAnnotations;

namespace Application.DTOs;

public class RefreshRequestDto
{
    [Required]
    public string RefreshToken { get; set; } = "";
}
```

`Application/DTOs/UpdateRoleDto.cs`

```csharp
using System.ComponentModel.DataAnnotations;

namespace Application.DTOs;

public class UpdateRoleDto
{
    [Required]
    public string Role { get; set; } = "";
}
```

`Application/DTOs/UserDto.cs`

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

`Application/DTOs/UpdateProfileDto.cs` (**new in B1.6**)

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

`Application/DTOs/AuthResponseDto.cs`

```csharp
namespace Application.DTOs;

public record AuthResponseDto(string Token, DateTime ExpiresAt, string RefreshToken, UserDto User);
```

`Application/DTOs/AddToCartDto.cs`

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

`Application/DTOs/UpdateCartItemDto.cs`

```csharp
using System.ComponentModel.DataAnnotations;

namespace Application.DTOs;

public class UpdateCartItemDto
{
    [Range(1, int.MaxValue)]
    public int Quantity { get; set; }
}
```

`Application/DTOs/CartItemDto.cs`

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

`Application/DTOs/CartDto.cs`

```csharp
namespace Application.DTOs;

public record CartDto(List<CartItemDto> Items, decimal TotalAmount, int ItemCount, bool CanCheckout);
```

#### Application project: interfaces

`Application/Interfaces/IUserRepository.cs`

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

`Application/Interfaces/IPasswordHasher.cs`

```csharp
namespace Application.Interfaces;

public interface IPasswordHasher
{
    string Hash(string password);
    bool Verify(string password, string hash);
}
```

`Application/Interfaces/ITokenService.cs`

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

`Application/Interfaces/ICartRepository.cs`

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

#### Application project: services

`Application/Services/AuthService.cs`

```csharp
using System.Text.RegularExpressions;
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

    public AuthService(
        IUserRepository userRepository,
        IPasswordHasher passwordHasher,
        ITokenService tokenService)
    {
        _userRepository = userRepository;
        _passwordHasher = passwordHasher;
        _tokenService = tokenService;
    }

    public async Task<AuthResponseDto> RegisterAsync(RegisterDto input)
    {
        string email = input.Email.Trim().ToLowerInvariant();

        if (await _userRepository.EmailExistsAsync(email))
            throw new ArgumentException("An account with this email already exists.");

        User user = new User
        {
            FullName = input.FullName.Trim(),
            Email = email,
            Phone = CleanPhone(input.Phone),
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
        user.Phone = CleanPhone(input.Phone);
        user.Address = string.IsNullOrWhiteSpace(input.Address) ? null : input.Address.Trim();

        await _userRepository.SaveChangesAsync();
        return UserDto.From(user);
    }

    // Empty becomes null. Spaces and dashes are removed. Must be 8 to 15 digits, with an optional leading +.
    private static string? CleanPhone(string? phone)
    {
        if (string.IsNullOrWhiteSpace(phone))
            return null;

        string cleaned = new string(phone.Where(c => char.IsDigit(c) || c == '+').ToArray());

        if (!Regex.IsMatch(cleaned, @"^\+?[0-9]{8,15}$"))
            throw new ArgumentException("Enter a valid phone number.");

        return cleaned;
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

`Application/Services/UserService.cs`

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

`Application/Services/CartService.cs`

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

#### Infrastructure project

`Infrastructure/Data/AppDbContext.cs` (current full version)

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

`Infrastructure/Auth/JwtSettings.cs`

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

`Infrastructure/Auth/BCryptPasswordHasher.cs`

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

`Infrastructure/Auth/JwtTokenService.cs`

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
            new Claim(ClaimTypes.NameIdentifier, user.Id.ToString()),
            new Claim(ClaimTypes.Email, user.Email),
            new Claim(ClaimTypes.Name, user.FullName),
            new Claim(ClaimTypes.Role, user.Role)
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

`Infrastructure/Repositories/UserRepository.cs`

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

`Infrastructure/Repositories/CartRepository.cs`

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

#### API project (`IbnSina`)

`appsettings.json` (current version, committed with a placeholder key only; now with the `Inventory` section)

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

User Secrets file (`secrets.json`, on the learner's machine only, never committed):

```json
{
  "Jwt:Key": "a-long-random-text-of-at-least-32-characters"
}
```

`Program.cs` (current full version: Cart, Orders, stock threshold and static files registrations; **this is the newest**)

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
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidIssuer = jwtSettings.Issuer,
            ValidateAudience = true,
            ValidAudience = jwtSettings.Audience,
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtSettings.Key)),
            ValidateLifetime = true,
            ClockSkew = TimeSpan.Zero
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
    app.UseSwaggerUI();
}
else
{
    app.UseHttpsRedirection();   // only outside Development, so a phone can use the plain http address
}

app.UseStaticFiles();      // serves wwwroot (product images)
app.UseAuthentication();   // who are you?   (reads the token)
app.UseAuthorization();    // what may you do? ([Authorize] checks)
app.MapControllers();

app.Run();
```

`Extensions/ClaimsPrincipalExtensions.cs`

```csharp
using System.Security.Claims;

namespace IbnSina.Extensions;

public static class ClaimsPrincipalExtensions
{
    public static int GetUserId(this ClaimsPrincipal user)
    {
        string? value = user.FindFirstValue(ClaimTypes.NameIdentifier);

        if (!int.TryParse(value, out int id))
            throw new InvalidOperationException("The token has no valid user id.");

        return id;
    }
}
```

`Controllers/AuthController.cs`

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

`Controllers/UsersController.cs` (admin only)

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

`Controllers/CartController.cs` (every action requires a token)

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

### 14.8 How it works, end to end (the explanations given to the learner)

**Register and login**
1. The client sends `POST /api/Auth/register` (or `login`) with JSON.
2. `[ApiController]` validates the DTO attributes (required fields, email format, password 8 to 100 characters). Failure gives 400 automatically.
3. `AuthService` trims and lower-cases the email. Register rejects an existing email (`ArgumentException`, mapped to 400). Login looks the user up and checks the password with BCrypt. **A wrong email and a wrong password give the same 401 message**, so attackers cannot discover which emails exist.
4. `CreateAuthResponseAsync` builds a **JWT access token** and a **random refresh token**. The user row stores only the **SHA-256 hash** of the refresh token plus its expiry. The response returns `token`, `expiresAt`, `refreshToken` and a safe `user` (never `PasswordHash`).

**What is inside a JWT:** three Base64 parts `header.payload.signature`. The payload holds the **claims** (user id as `NameIdentifier`, email, name, **role**) plus `exp` (expiry), `iss` (issuer) and `aud` (audience). It is **signed** (HMAC-SHA256, secret from `Jwt:Key`), so tampering is detected, but it is **not encrypted**: anyone can read the payload, so never put secrets in claims.

**Calling a protected endpoint:** the client sends `Authorization: Bearer <token>`. `UseAuthentication()` validates the signature, issuer, audience and expiry (`ClockSkew = 0`, so expiry is exact) and builds `User` (a `ClaimsPrincipal`) from the claims. `UseAuthorization()` enforces `[Authorize]` and `[Authorize(Roles = Roles.Admin)]`. Controllers read the caller's id with `User.GetUserId()`, **never from the request body**.

**Refresh (rotation):** when the access token expires (default 30 minutes), the client sends the refresh token to `POST /api/Auth/refresh`. The server hashes it, finds the user who owns that hash, checks the expiry (default 7 days) and issues a **new** access token **and a new refresh token** (the old one stops working). **Logout** clears the stored hash, so the refresh token is dead. The access token itself stays valid until it expires (stateless JWTs cannot be revoked early without extra machinery).

**Roles:** `Role` is a string column (`User` or `Admin`) copied into the token at login or refresh. Register always creates `User`. Only an Admin can change another user's role (not their own, to avoid locking everyone out). **Because the role lives in the token, a changed role takes effect at the user's next login or refresh**, up to `AccessTokenMinutes` later.

**Cart:** every cart query is scoped by the token's user id. `GET` returns only the caller's lines. `PUT`/`DELETE {id}` fetch the line by id **and** user id, so another user's line looks nonexistent (404). `POST` finds the active product (404 otherwise), merges with an existing line for the same product (the database also enforces a unique (UserId, ProductId) pair), and rejects totals above the product stock (400).

### 14.9 Design choices and alternatives

| Choice | Why | Simpler or other alternative |
|---|---|---|
| Hand-built auth: BCrypt + JWT, no ASP.NET Core Identity | Matches the deck ("BCrypt hash, JWT") and is easy to read. | Identity is a full framework (tables, UI helpers): much more to learn. |
| Short-lived access token (30 min) + refresh token (7 days) | Limits damage if a token leaks while keeping users logged in. | One long-lived access token (simplest, riskier). |
| Refresh token **rotation** | A stolen refresh token stops working as soon as the real user refreshes. | Reusable refresh tokens. |
| Refresh token stored **hashed** (SHA-256) on the `Users` row | A database leak does not expose usable tokens. SHA-256 is enough for long random values (BCrypt is for human passwords). | Plain text (weak). A separate `RefreshTokens` table allows several devices per user (more tables and code). |
| One refresh token per user | Simple. Limitation: logging in elsewhere replaces it. | `RefreshTokens` table. |
| BCrypt for passwords (`BCrypt.Net-Next`, default cost) | Slow and salted by design. | ASP.NET `PasswordHasher<T>`, Argon2. Never plain text or plain SHA-256. |
| `IPasswordHasher` and `ITokenService` as **interfaces in Application** | The logic layer stays free of BCrypt and JWT libraries. | Call the libraries directly from `AuthService` (fewer files, breaks the dependency rule). |
| Role as a **string column** with constants | Two roles, trivial to read. | A `Roles` table or enum with many-to-many (needed only for many roles or permissions). |
| Role copied into the **token** | No database call per request. | Look the role up in the database on each request (always fresh, slower). |
| First admin created by one **SQL update** | No extra code. | Seed an admin at start-up from configuration (better for real deployments). |
| Admin cannot change their **own** role | Prevents removing the last admin by accident. | Allow it and rely on care. |
| Duplicate email returns **400** (and not 409) | The deck's table says 400. | 409 Conflict is arguably more precise. Categories use 409 for duplicate names. |
| Emails stored **lower-case, trimmed** | `Ali@X.com` and `ali@x.com` are the same account. | Rely on the database collation only. |
| Login failure message is **generic** | No user enumeration. | Specific messages (friendlier, less secure). |
| `ClockSkew = TimeSpan.Zero` | Exact expiry. The default adds 5 extra minutes. | Keep the default. |
| `Jwt:Key` in **User Secrets**, placeholder in `appsettings.json`, start-up length check | The project is on GitHub. A leaked key lets anyone forge admin tokens. | Environment variables (also fine, used in production), never the committed file. |
| Swagger bearer scheme of type **Http / bearer** | The Authorize box takes only the token. | `ApiKey` type needs typing the word "Bearer " yourself. |
| `User.GetUserId()` extension method | Written once, used by every protected controller. | Repeat `int.Parse(User.FindFirstValue(...))` everywhere. |
| Cart: adding an existing product **increases** its quantity | Matches the unique (user, product) rule. | Reject duplicates with 409. |
| Cart: stock checked on add and update | Early feedback. The final authority is order submit (Session 12). | Check only at order time. |
| Cart returns `{ items, totalAmount }` | The total is useful to clients. | A plain list (agree with the team's shared spec). |
| Cart shows the product's **current** price | Simple. | Order items must **snapshot** price and name (Session 12). |
| `DELETE /api/Cart` clears everything (204 even when empty) | The deck lists it. | Skip it. |

### 14.10 Testing and cURL

**Auth tests the learner ran in Swagger (reported as working):** register 201 with tokens; Authorize with the token; `GET /api/Auth/me` 200 without `passwordHash`; no token 401; duplicate email 400; short password 400; wrong password 401; refresh gives a new pair and the old refresh token then fails with 401; logout 204 then refresh 401; promote a user to Admin in SQL, log in again, `GET /api/Users` 200 (a normal user gets 403), `PUT /api/Users/{id}/role` 200 (own id or an unknown role gives 400); optional expiry test with `AccessTokenMinutes = 1`; SQL check that `PasswordHash` starts with `$2a$` or `$2b$`.

**Cart tests (NOT yet run, learner will test later):**
1. As user A: `POST /api/Cart` `{ "productId": 1, "quantity": 2 }` gives 201. The same product with quantity 3 gives quantity 5 and a single row in `SELECT * FROM dbo.CartItems;`.
2. `productId` 9999 gives 404. `productId` 19 (inactive in the seed script) gives 404. `quantity` 0 or -1 gives 400. A huge quantity gives 400 `Only N in stock`.
3. `GET /api/Cart` shows the lines and `totalAmount`. `PUT /api/Cart/{id}` with `{ "quantity": 1 }` gives 200, quantity 0 gives 400.
4. As user B: `GET /api/Cart` is empty. `PUT` and `DELETE /api/Cart/{A's line id}` give 404.
5. As A: `DELETE /api/Cart/{id}` gives 204 and the same call again gives 404. `DELETE /api/Cart` gives 204 and `GET` is then empty.
6. No token gives 401. A garbage token (for example `abc`) gives 401.
7. Deck demo: login, add 2 items, update, delete.

**cURL (client tool, nothing to implement):** sends the same HTTP requests as Swagger or Postman. Swagger shows the exact `curl` command under each executed request. On Windows write `curl.exe` (in PowerShell plain `curl` is an alias for something else). Put JSON bodies in files to avoid quoting problems.

```
curl.exe -k -X POST "https://localhost:PORT/api/Auth/login" -H "Content-Type: application/json" -d @login.json
curl.exe -k "https://localhost:PORT/api/Auth/me" -H "Authorization: Bearer PASTE_TOKEN_HERE"
curl.exe -k -X POST "https://localhost:PORT/api/Cart" -H "Authorization: Bearer PASTE_TOKEN_HERE" -H "Content-Type: application/json" -d @item.json
```

`-X` method, `-H` header, `-d @file` body from a file, `-k` skips the HTTPS certificate check (development only), `PORT` is the number in the Swagger address. Postman can import a curl command (Import, Raw text), which is a quick way to start the shared Postman collection for Session 12. In Postman, a useful test script on the login request is `pm.environment.set("token", pm.response.json().token);` with the `Authorization` header set to `Bearer {{token}}` on protected requests.

### 14.11 Known limitations and security notes

- The Cart code was tested by the learner on 30 Nov (most tests, all worked).
- **Stale role in a token** until it expires or is refreshed (at most `AccessTokenMinutes`). A demoted admin keeps admin rights until then.
- **Access tokens cannot be revoked early.** Logout kills only the refresh token.
- **One refresh token per user**: a second login elsewhere replaces it.
- **No login rate limiting or lockout, no email verification, no password reset, no password complexity rule beyond length 8.**
- **Two simultaneous registrations with the same email**, or two simultaneous adds of the same product to a cart, can hit a database unique constraint and surface as a generic 500 (caught by the global handler). Rare, accepted for now.
- Products and Categories write endpoints were public until 10 Dec 2026 and are now Admin-only (learner-reported).
- The cart does not re-check that a product is still active when it was deactivated after being added. Order submit must.
- The JWT payload is readable by anyone. Never put secrets in claims. Changing `Jwt:Key` invalidates every token.
- HTTPS is required for real deployments. Do not log tokens or passwords.
- `secrets.json` is not in the repository. A teammate or a new machine needs its own `Jwt:Key`, or the API refuses to start with an explanatory error.

### 14.12 What happens next

**1. The learner tests the Cart** (14.10) and reports results or errors. Fix anything that fails before moving on.

**2. Protect the Products and Categories write endpoints: DONE by the learner on 10 Dec 2026 (the original recommendation is kept below for reference).** Keep the GETs public (or require login later, since a B2B catalog is likely private). Add to the POST, PUT and DELETE actions of both controllers:

```csharp
[Authorize(Roles = Roles.Admin)]
```

with `using Domain.Constants;` and `using Microsoft.AspNetCore.Authorization;` at the top of each controller, and add `[ProducesResponseType(StatusCodes.Status401Unauthorized)]` and `[ProducesResponseType(StatusCodes.Status403Forbidden)]` for Swagger. Then re-test: without a token 401, with a normal user 403, with an admin the usual results.

**3. Draft the deck's two deliverables:** the **Auth + Cart spec** (use the table in 14.4) and a **Postman folder** for Auth + Cart (see the cURL and Postman notes above).

**4. Session 12 (Orders, transactions, Postman end-to-end): IMPLEMENTED in Section 15 (the original sketch below is kept for history; the final design differs in small ways, for example a `RowVersion` token instead of an unspecified concurrency approach).**
- Tables (from slide 13): **Orders** (`Id`, `OrderNumber`, `UserId`, `OrderDate`, `Status`, `TotalAmount`, `ShippingAddress`) and **OrderItems** (`Id`, `OrderId`, `ProductId`, **`ProductName` and `UnitPrice` copied at order time**, `Quantity`, optional `Subtotal`). Write an idempotent script like `IbnSinaUsersAndCart.sql`. If `Products` must ever be dropped, drop `OrderItems` and `CartItems` first.
- Endpoints: `POST /api/Orders` (submit the caller's cart, body with `shippingAddress`), `GET /api/Orders` (my orders), `GET /api/Orders/{id}` (my order; another user's order is 404).
- Submit logic in an `OrderService` (Application): load the user's cart lines with products; reject an empty cart (400); for each line check the product is **active** and stock is enough (400 with a clear message); subtract stock; create the order, its items (snapshot name and price) and the total; **clear the cart**. Everything must succeed or fail together: a single `SaveChangesAsync()` in EF Core is already one database transaction, so load, change and add everything first and save once. To stop two buyers taking the last unit, add a concurrency token (a `rowversion` column on `Products`, `[Timestamp]` in the entity) and map `DbUpdateConcurrencyException` to **409**.
- Return DTOs (never raw entities), including the item snapshots.
- Then the deck's **shared Postman collection** and a full end-to-end team test: register, login, add to cart, submit order, check stock decreased and the cart is empty.

**5. Pharma-specific questions still open** (see 8.3 and 13.8): provider entity, active-ingredient search, public vs private catalog (now technically possible with `[Authorize]` on the GETs), units, language.

**6. GitHub hygiene:** commit after each working step; run `git status` before pushing and make sure `secrets.json`, `bin/`, `obj/` and `.vs/` are not committed (the Visual Studio `.gitignore` normally covers `bin`, `obj` and `.vs`); keep only the placeholder key in `appsettings.json`.

### 14.13 Decision record: the .NET version (29 November 2026)

The learner asked whether to stay on **.NET 7** or upgrade. Facts gathered by search (Microsoft's own announcements, June 2026): **.NET 6 ended support on 12 Nov 2024, .NET 7 on 14 May 2024, .NET 8 and .NET 9 both on 10 Nov 2026** (a few weeks before this date), and **.NET 10 (LTS, released 11 Nov 2025) is supported until Nov 2028**. Secondary sources (a developer blog and a Microsoft Q&A answer, not independently verified) say **.NET 10 requires Visual Studio 2026 and Visual Studio 2022 cannot target it**.

**Advice given: keep .NET 7 for now.** Moving to 8 or 9 means moving to versions that are already out of support, and the real upgrade is .NET 10 plus a new Visual Studio. Nothing in the code depends on the version. Keep all packages on the **7.x** line (EF Core 7.x, JwtBearer 7.x, `System.IdentityModel.Tokens.Jwt` 6.35.0). Ask the instructor which version the team uses and match it. **Upgrade path later:** change `<TargetFramework>` in the four `.csproj` files, update the package versions to the same major version, rebuild, then retest auth (newer JwtBearer versions use a different token handler, so run the full auth test list again). Offer to walk the learner through it.


---

## 15. Session 4 (course "Session 12"): Orders, transactions and the shared Postman collection

### 15.1 Numbering and what the deck says

The file `Session_4_Backend__2_.PDF` is titled **"Session 4 — Orders + Postman E2E"** (week 6) and is internally "Session 12", the **final** backend session. Slides (all 16):

- **Where we are:** done S9 (HTTP/REST, Products spec, seed preview), S10 (SQL connected, Products APIs, search/filter), S11 (JWT auth, register/login, cart CRUD). **Today S12: orders checkout, transactions, Postman end-to-end.** Team deliverable: **order submit endpoint + shared Postman collection**.
- **Agenda (120 min):** warm-up 10 (checkout is where consistency matters), order logic 30 (algorithm, transaction, stock, snapshots), Postman team practice 15 (environment, token, shared collection structure), hands-on lab 55 (**spec Orders first**, then build and full E2E team test), wrap-up 10 (checklist green and a Weeks 5 to 6 summary).
- **"Order Submission = Business Transaction" (diagram):** inside one **TRANSACTION**: 1 cart full, 2 check stock, 3 create order, 4 decrease stock, 5 clear cart, 6 success.
- **Checkout algorithm:** (1) read the user id from the JWT; (2) load the cart with product details; (3) if the cart is empty give **400**; (4) for each line `Stock >= Quantity`, else **400**; (5) **begin a DB transaction**; (6) create the Order and OrderItems (**name and price snapshot**); (7) decrease stock and clear the cart; (8) **commit** and return **201** with the order details. **If anything fails mid-way: rollback everything.**
- **Order endpoints:** `POST /api/Orders` (checkout the cart, JWT, rule: transaction + stock check), `GET /api/Orders` (my orders list, JWT, **current user only**), `GET /api/Orders/{id}` (order details, JWT, **owner-only, no IDOR**). IDOR = Insecure Direct Object Reference: guessing another user's id must not reveal their data.
- **Postman team standards:** one shared Collection for the whole team; environment variables `baseUrl` and `token`; after login save the token into the environment; name requests in order (`01 Register`, `02 Login`, `03 Products`, ...); include both **happy path and failure path** requests; the collection is an **onboarding kit** for any new teammate. (A slide shows Postman: request list, HTTP methods, collections, request body, response, and "always validate responses and status codes".)
- **E2E team checklist (12 steps):** 1 Register 201 + token, 2 Login save token, 3 GET Products, 4 Products `?search=`, 5 Products `?categoryId=`, 6 POST Cart (2 items), 7 PUT Cart quantity, 8 POST Orders 201, 9 cart empty + stock down, 10 GET Orders, 11 GET Order by id, 12 no token gives 401.
- **Failure paths to include:** order without token 401; order with empty cart 400; order when stock is insufficient 400; `GET /orders/{id}` for another user's order **404**; add-to-cart for a missing product 404/400; login with wrong password 401.
- **Lab (55 min):** first 10 minutes design the **Orders spec** (new work, not done in S9); implement `POST /api/Orders`, `GET /api/Orders`, `GET /api/Orders/{id}` with transaction + stock checks + cart clear; owner-only reads; build **ONE** shared Postman collection + environment; run happy and failure paths together; roles Driver (Postman) / Navigator (checklist) / Scribe (bugs). **Deliverable: Orders spec + working checkout + shared Postman collection.**
- **Bonus:** "Create APIs with integration to payment method".
- **Master summary:** S1 HTTP + REST + client/server gave the Products spec + seed data; S2 SQL schema + GET APIs gave Products + search/filter; S3 JWT + CRUD + errors gave Auth + Cart spec and CRUD; S4 transactions + E2E test gave Orders spec + Postman. **Key takeaways:** Contract (stable URLs, correct methods, honest status codes), Security (JWT protects user-specific data), Consistency (transactions keep stock and orders correct), Team proof (shared Postman = acceptance test).

### 15.2 What the learner said

- The learner ran **most of the Cart tests and they all work** (30 November 2026).
- Wants the next session built now, "no overcomplication", read the slides well, and this file updated.
- A previous assistant reply was cut off before the code was shown. The learner asked to continue and "give code, for the order endpoints" and to update this file.

### 15.3 Status (30 November 2026)

| Part | Status |
|---|---|
| Cart (Session 11) | Learner ran most tests, **all worked**. |
| `IbnSinaOrders.sql` (RowVersion column, Orders, OrderItems) | Delivered. **Must be run BEFORE starting the updated API.** Not yet confirmed run. |
| Orders code (Domain, Application, Infrastructure, API) | Delivered. **Not compiled or run by anyone yet.** |
| Postman collection + environment | Original 27-request version delivered in Session 12, **replaced by the 36-request B1.9 version, which the learner ran green** (14 Dec). |
| Orders spec document (deck deliverable) | The table in 15.4 is its basis. |
| Product/Category write endpoints Admin-only | Done by the learner on 10 Dec 2026. |
| Payment bonus | Not implemented (design note in 15.10). |

### 15.4 Orders spec (as implemented)

| Endpoint | Auth | Body | Success | Errors |
|---|---|---|---|---|
| `POST /api/Orders` | Bearer | `shippingAddress` (5 to 300 chars) | **201** + order `{ id, orderNumber, orderDate, status, totalAmount, shippingAddress, items: [ { productId, productName, unitPrice, quantity, subtotal } ] }` and a `Location` header to the new order | **400** empty cart, product inactive, quantity above stock, invalid body; **401** no token; **409** another buyer changed the stock at the same moment (retry) |
| `GET /api/Orders` | Bearer | none | 200 list of **my** orders (newest first): `{ id, orderNumber, orderDate, status, totalAmount, itemCount }` | 401 |
| `GET /api/Orders/{id}` | Bearer | none | 200 full order (as above) | 401; **404** if it does not exist **or belongs to someone else** (no 403, so existence is not revealed) |

Order number format `ORD-yyyyMMdd-XXXXXX` (UTC date plus 6 random hex characters). Initial status `Pending`. Order money values come from the **snapshot** taken at checkout, not from the live product.

### 15.5 Design choices and alternatives

| Choice | Why | Simpler or other alternative |
|---|---|---|
| **Validate every cart line first**, then build the order, then save once | Nothing is modified if any line fails. The 400 messages are clear. | Check and change line by line (more rollback risk). |
| **One `SaveChangesAsync()` inside an explicit transaction** (`BeginTransactionAsync` ... `CommitAsync`) | Matches the deck (begin, commit, rollback). The order, its items, the lower stock and the removal of the cart lines are saved **all or nothing**. Leaving the `await using` block without commit rolls back. | A single `SaveChanges` is already atomic, so the explicit transaction is mainly for clarity and for future multi-save steps. |
| Stock decrement happens in `OrderService` on **tracked** `Product` entities loaded by the cart query | The same scoped `AppDbContext` is shared by all repositories in one request, so `PlaceOrderAsync`'s save also writes the new stock. | An explicit repository method such as `DecreaseStockAsync` (more code, clearer data flow). |
| **`RowVersion` concurrency token** on `Products` (SQL `ROWVERSION` column, EF `IsRowVersion()`) | Prevents overselling: if another buyer changed the product after we read it, `SaveChanges` throws `DbUpdateConcurrencyException`, which becomes **409** (`Stock changed while placing your order. Please try again.`) and the transaction rolls back. This is the "stock safe" goal. | Skip it (simplest, but two simultaneous buyers could both take the last unit). Pessimistic row locks (`UPDLOCK`) or a conditional `UPDATE ... WHERE Stock >= @qty` via `ExecuteUpdateAsync` are other ways. |
| **Snapshot** `ProductName` and `UnitPrice` into `OrderItems` | Prices change tomorrow, orders must stay historically correct (deck, slide 13 of S10). The product row may even be deactivated later. | Reference the product only (history would change). |
| **404** for another user's order | Deck rule, avoids revealing that the id exists (no IDOR). | 403 Forbidden (reveals existence). |
| `GET /api/Orders` returns a **summary** list, details come from `GET /{id}` | Light list, same pattern as list vs detail for products. | Return full orders in the list. |
| Order number: date + 6 random hex characters, unique column | Human-friendly and effectively collision-free for a small system. | Use the numeric `Id` only, or a sequence-based number (needs a counter). |
| `ShippingAddress` required in the checkout body | Slide 13 of S10 lists a shipping address on Orders. | Make it optional or take it from the user profile. |
| Inactive product in the cart blocks checkout (400, "remove it from your cart") | Never sell something that is withdrawn. | Silently drop the line (surprising). |
| Errors reuse the established convention: `ArgumentException` maps to 400, `InvalidOperationException` maps to 409, `null` maps to 404 | Consistent with the rest of the API. | A global exception filter (later refactor). |

### 15.6 Setup order (important)

1. **Run `IbnSinaOrders.sql` first** (it adds `Products.RowVersion`, `Orders`, `OrderItems`). The updated API selects the `RowVersion` column in every product query, so **without the script every product call fails with `Invalid column name 'RowVersion'`**.
2. Add the code below (Domain, Application, Infrastructure, API), register the new services in `Program.cs` (two new lines in the registration block, shown in 14.7 and 7.4, are already updated in this file), then build and run.
3. If the database is ever reset: drop `OrderItems`, `Orders`, `CartItems` first (in that order), then re-run `IbnSinaDatabase.sql`, `IbnSinaUsersAndCart.sql` and `IbnSinaOrders.sql`.

### 15.7 Full code

#### Database script `IbnSinaOrders.sql`

```sql
-- Ibn Sina pharma app: Orders, OrderItems, and a RowVersion column on Products.
-- RUN THIS BEFORE you run the updated API (the API now expects the RowVersion column).
-- SAFE TO RUN MORE THAN ONCE: it only adds what is missing and never deletes data.
--
-- To RESET everything later (this erases data), drop in this order, then re-run the scripts:
--     DROP TABLE IF EXISTS dbo.OrderItems;
--     DROP TABLE IF EXISTS dbo.Orders;
--     DROP TABLE IF EXISTS dbo.CartItems;
--   then run IbnSinaDatabase.sql, IbnSinaUsersAndCart.sql (if Users was dropped) and this script.

USE IbnSinaPharma;
GO

-- 1) Stock safety: SQL Server fills this column automatically and changes it on every update.
--    EF Core uses it to detect "somebody else changed this product while I was checking out".
IF COL_LENGTH(N'dbo.Products', N'RowVersion') IS NULL
    ALTER TABLE dbo.Products ADD RowVersion ROWVERSION;
GO

-- 2) Orders
IF OBJECT_ID(N'dbo.Orders', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Orders
    (
        Id              INT IDENTITY(1,1) PRIMARY KEY,
        OrderNumber     NVARCHAR(30)  NOT NULL UNIQUE,            -- e.g. ORD-20261130-A1B2C3
        UserId          INT           NOT NULL REFERENCES dbo.Users(Id),
        OrderDate       DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME(),
        Status          NVARCHAR(30)  NOT NULL DEFAULT N'Pending',
        TotalAmount     DECIMAL(10,2) NOT NULL,
        ShippingAddress NVARCHAR(300) NOT NULL
    );
END
GO

-- 3) OrderItems: a SNAPSHOT of the product name and price at the moment of purchase
IF OBJECT_ID(N'dbo.OrderItems', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.OrderItems
    (
        Id          INT IDENTITY(1,1) PRIMARY KEY,
        OrderId     INT           NOT NULL REFERENCES dbo.Orders(Id),
        ProductId   INT           NOT NULL REFERENCES dbo.Products(Id),
        ProductName NVARCHAR(150) NOT NULL,                       -- copied from the product
        UnitPrice   DECIMAL(10,2) NOT NULL,                       -- copied from the product
        Quantity    INT           NOT NULL,
        Subtotal    DECIMAL(10,2) NOT NULL
    );
END
GO

-- Check: RowVersion should be listed, and both new tables should exist
SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = N'Products' AND COLUMN_NAME = N'RowVersion';
SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME IN (N'Orders', N'OrderItems');
GO

-- Handy checks after you place orders:
-- SELECT * FROM dbo.Orders;
-- SELECT * FROM dbo.OrderItems;
-- SELECT Id, Name, Stock FROM dbo.Products;
```

#### Domain project

#### `Domain/Constants/OrderStatus.cs`

```csharp
namespace Domain.Constants;

public static class OrderStatus
{
    public const string Pending = "Pending";
    public const string Paid = "Paid";
    public const string Shipped = "Shipped";
    public const string Delivered = "Delivered";
    public const string Cancelled = "Cancelled";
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
    public string ProductName { get; set; } = "";
    public decimal UnitPrice { get; set; }
    public int Quantity { get; set; }
    public decimal Subtotal { get; set; }
}
```

#### `Domain/Entities/Product.cs (changed: RowVersion in Session 12, ImageUrl in Batch 1; this is the current version)`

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

#### Application project

#### `Application/DTOs/CheckoutDto.cs`

```csharp
using System.ComponentModel.DataAnnotations;

namespace Application.DTOs;

public class CheckoutDto
{
    [Required, StringLength(300, MinimumLength = 5)]
    public string ShippingAddress { get; set; } = "";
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

#### `Application/Interfaces/IOrderRepository.cs`

```csharp
using Domain.Entities;

namespace Application.Interfaces;

public interface IOrderRepository
{
    Task<List<Order>> GetByUserAsync(int userId);
    Task<Order?> GetByIdForUserAsync(int id, int userId);
    Task PlaceOrderAsync(Order order, List<CartItem> cartLines);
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

    public OrderService(IOrderRepository orderRepository, ICartRepository cartRepository)
    {
        _orderRepository = orderRepository;
        _cartRepository = cartRepository;
    }

    public async Task<OrderDto> CheckoutAsync(int userId, CheckoutDto input)
    {
        // 2) Load the cart with product details
        List<CartItem> cartLines = await _cartRepository.GetByUserAsync(userId);

        // 3) Empty cart -> 400
        if (cartLines.Count == 0)
            throw new ArgumentException("Your cart is empty.");

        // 4) Check every line BEFORE changing anything
        foreach (CartItem line in cartLines)
        {
            Product product = line.Product!;

            if (!product.IsActive)
                throw new ArgumentException($"{product.Name} is no longer available. Remove it from your cart.");

            if (line.Quantity > product.Stock)
                throw new ArgumentException($"Only {product.Stock} in stock for {product.Name}.");
        }

        // 6) Build the order and its items (name and price are copied = snapshot)
        Order order = new Order
        {
            OrderNumber = CreateOrderNumber(),
            UserId = userId,
            ShippingAddress = input.ShippingAddress.Trim(),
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

            // 7) Decrease stock (saved together with the order, in one transaction)
            product.Stock -= line.Quantity;
        }

        order.TotalAmount = order.Items.Sum(i => i.Subtotal);

        // 5, 7, 8) Transaction: save order + items + new stock, clear the cart, commit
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

    private static string CreateOrderNumber()
    {
        string datePart = DateTime.UtcNow.ToString("yyyyMMdd");
        string randomPart = Guid.NewGuid().ToString("N").Substring(0, 6).ToUpperInvariant();
        return $"ORD-{datePart}-{randomPart}";
    }
}
```

#### Infrastructure project

#### `Infrastructure/Data/AppDbContext.cs (current full version)`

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

#### `Infrastructure/Repositories/OrderRepository.cs`

```csharp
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
            .Include(o => o.Items)
            .Where(o => o.UserId == userId)
            .OrderByDescending(o => o.OrderDate)
            .ToListAsync();
    }

    public async Task<Order?> GetByIdForUserAsync(int id, int userId)
    {
        return await _context.Orders
            .Include(o => o.Items)
            .FirstOrDefaultAsync(o => o.Id == id && o.UserId == userId);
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
            // and the removal of the cart lines.
            await _context.SaveChangesAsync();

            await transaction.CommitAsync();
        }
        catch (DbUpdateConcurrencyException)
        {
            // Another buyer changed the same product's stock a moment ago.
            throw new InvalidOperationException("Stock changed while placing your order. Please try again.");
        }
    }
}
```

#### API project (IbnSina)

`Program.cs`: add two lines to the existing registrations (the full current file is in 14.7, already updated):

```csharp
builder.Services.AddScoped<IOrderRepository, OrderRepository>();
builder.Services.AddScoped<OrderService>();
```

#### `Controllers/OrdersController.cs`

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
}
```

### 15.8 How the checkout code maps to the deck's algorithm

`OrderService.CheckoutAsync(userId, input)` (comments in the code carry the slide step numbers):

1. **Read the user id from the JWT:** done by `OrdersController`, which passes `User.GetUserId()` (never from the body).
2. **Load the cart with product details:** `_cartRepository.GetByUserAsync(userId)` (includes `Product`, tracked by EF).
3. **Empty cart gives 400:** `ArgumentException("Your cart is empty.")`.
4. **Stock check:** a first loop over all lines: inactive product gives 400, `Quantity > Stock` gives 400 `Only N in stock for X.` Nothing has been changed yet.
5. to 8. **Transaction:** a second loop builds the `OrderItem`s (copying `ProductName`, `UnitPrice`, computing `Subtotal`) and lowers `product.Stock`. Then `PlaceOrderAsync` opens the transaction, adds the order (EF adds its items), removes the cart lines, calls `SaveChangesAsync()` once and commits. The controller returns **201** with `CreatedAtAction` (it also sets the `Location` header). **Any exception before the commit rolls everything back.**

**Why stock is saved without an explicit "update stock" call:** `Product` entities were loaded through the shared scoped `AppDbContext`. Changing `product.Stock` marks them modified. `SaveChangesAsync()` writes every pending change in one transaction: new order and items, new stock values, deleted cart lines.

**What `RowVersion` does:** SQL Server changes this column on every update of the row. When EF writes the new stock it uses `UPDATE ... WHERE Id = @id AND RowVersion = @oldValue`. If someone else updated the product in between, zero rows match and EF throws `DbUpdateConcurrencyException`. The repository converts it to `InvalidOperationException`, the controller returns **409**, and the transaction is rolled back, so no order is created and no stock is lost. (It also protects `PUT /api/Products/{id}` from silent overwrites.)

**Errors summary for `POST /api/Orders`:** 400 (empty cart, unavailable product, not enough stock, invalid address), 401 (no or bad token), 409 (stock changed during checkout), 500 (unexpected, handled by the global handler).

### 15.9 Postman: shared collection and environment

**Updated 14 Dec 2026 (B1.9):** the collection embedded below is the **current 36-request version** (written by the other assistant, imported and run by the learner, reported "everything is good"). The request list and notes in the paragraphs of this section describe the **original 27-request version**. The current list and what changed are in **17.11**.

Files produced (generated by script, JSON-validated, **never imported into Postman by the assistant**): `IbnSina.postman_collection.json` (27 requests) and `IbnSina.postman_environment.json` (12 variables). They follow the deck's standards: one collection, `baseUrl` and `token` variables, the token saved after login, numbered names, happy path **and** failure path folders, a test script on every request.

**How to use:** Postman, Import, choose both files. Select the environment **"Ibn Sina Local"** (top right). Set `baseUrl` to the address of the running API, for example `https://localhost:PORT` (the port is in the Swagger address bar). For the local HTTPS development certificate, Postman may need **Settings, General, SSL certificate verification, OFF** (development only). Run the **API first (F5)**. Then open the collection, **Run**, run folder 1 and then folder 2 in the Collection Runner. **Every test should be green** (the deck's "checklist green").

**How it works:**
- **Variables:** `{{baseUrl}}` in every URL; collection-level auth is `Bearer {{token}}`; a request can override auth (`noauth` for public or no-token tests, `{{tokenB}}` for the second user).
- **Test scripts** (JavaScript in the Tests tab) use `pm.test`, `pm.response.to.have.status`, `pm.response.json()`, and **save values for later requests** with `pm.environment.set` (`token`, `refreshToken`, `productId`, `productId2`, `stockBefore`, `cartItemId`, `orderId`, `tokenB`).
- **Pre-request scripts** on the two register requests generate a fresh email each run (`"pharmacy" + Date.now() + "@example.com"`), so the happy path always starts with an empty cart and a new user.

**Folder 1, happy path (maps to the deck's 12-step checklist):** 01 Register (201, saves token), 02 Login (200, saves token), 03 Me, 04 GET Products (saves two product ids and `stockBefore`), 05 search `Paracetamol`, 06 `categoryId=1`, 07 POST Cart item A (quantity 2), 08 POST Cart item B (quantity 1), 09 PUT Cart item A to 3, 10 GET Cart (2 lines), **11 POST Orders (201; 2 items, `Pending`, total equals the sum of subtotals)**, 12 GET Cart (empty), 13 GET Product A (**stock decreased by 3**), 14 GET Orders (contains the order), 15 GET Order by id, 16 GET Orders without a token (401).

**Folder 2, failure paths:** F01 checkout with an empty cart (400), F02 cart quantity above stock (400), F03 quantity 0 (400), F04 missing product (404), F05 cart without token (401), F06 cart with a garbage token (401), F07 wrong password (401), F08 register the same email twice (400), F09 register a second user (saves `tokenB`), F10 **second user reads my order (404, not 403)**, F11 second user's order list is empty.

**Not automated (do manually):** *insufficient stock at checkout* (the cart add already blocks quantities above stock, so reproduce it like this): add a product with quantity 5 to the cart, run `UPDATE dbo.Products SET Stock = 1 WHERE Id = <id>;` in SQL, then `POST /api/Orders` returns **400 `Only 1 in stock ...`**. Restore the stock afterwards. *Rollback demonstration:* cart with product A (quantity 2) and product B (quantity 5), set B's stock to 1 in SQL, checkout returns 400, then confirm A's stock is unchanged, the cart still has both lines and no order was created. *Snapshot demonstration:* place an order, change the product's price with `PUT /api/Products/{id}`, then `GET /api/Orders/{id}` still shows the **old** price.

**cURL quick test of checkout:** `curl.exe -k -X POST "https://localhost:PORT/api/Orders" -H "Authorization: Bearer PASTE_TOKEN_HERE" -H "Content-Type: application/json" -d @order.json` with `order.json` containing `{ "shippingAddress": "12 Test Street, Test City" }`.

#### Postman environment `IbnSina.postman_environment.json`

```json
{
  "id": "ibnsina-local-environment",
  "name": "Ibn Sina Local",
  "values": [
    {
      "key": "baseUrl",
      "value": "https://localhost:7000",
      "type": "default",
      "enabled": true
    },
    {
      "key": "password",
      "value": "Passw0rd!",
      "type": "default",
      "enabled": true
    },
    {
      "key": "email",
      "value": "",
      "type": "default",
      "enabled": true
    },
    {
      "key": "emailB",
      "value": "",
      "type": "default",
      "enabled": true
    },
    {
      "key": "token",
      "value": "",
      "type": "secret",
      "enabled": true
    },
    {
      "key": "tokenB",
      "value": "",
      "type": "secret",
      "enabled": true
    },
    {
      "key": "refreshToken",
      "value": "",
      "type": "secret",
      "enabled": true
    },
    {
      "key": "productId",
      "value": "",
      "type": "default",
      "enabled": true
    },
    {
      "key": "productId2",
      "value": "",
      "type": "default",
      "enabled": true
    },
    {
      "key": "stockBefore",
      "value": "",
      "type": "default",
      "enabled": true
    },
    {
      "key": "cartItemId",
      "value": "",
      "type": "default",
      "enabled": true
    },
    {
      "key": "orderId",
      "value": "",
      "type": "default",
      "enabled": true
    }
  ],
  "_postman_variable_scope": "environment"
}
```

#### Postman collection `IbnSina.postman_collection.json` (**current version, updated in B1.9: 36 requests**)

```json
{
  "info": {
    "name": "Ibn Sina Pharma API",
    "description": "Shared team collection (onboarding kit). 1) Run IbnSinaDemoData.sql once so the demo catalog exists. 2) Import this file and select your environment (set baseUrl to your API address; password can stay). 3) Run the collection with the Collection Runner: every test should be green. Folder 1 is the happy path, folder 2 the failure paths (run it after folder 1). Admin-only product endpoints are tested only for 401 and 403, never as an admin.",
    "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json"
  },
  "auth": {
    "type": "bearer",
    "bearer": [
      {
        "key": "token",
        "value": "{{token}}",
        "type": "string"
      }
    ]
  },
  "item": [
    {
      "name": "1 Happy path (run in order)",
      "item": [
        {
          "name": "01 Register (new user each run)",
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{baseUrl}}/api/Auth/register",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Auth",
                "register"
              ]
            },
            "body": {
              "mode": "raw",
              "raw": "{\n  \"fullName\": \"Test Customer\",\n  \"email\": \"{{email}}\",\n  \"phone\": \"010 1234 5678\",\n  \"password\": \"{{password}}\"\n}",
              "options": {
                "raw": {
                  "language": "json"
                }
              }
            },
            "auth": {
              "type": "noauth"
            }
          },
          "response": [],
          "event": [
            {
              "listen": "prerequest",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.environment.set(\"email\", \"customer\" + Date.now() + \"@example.com\");"
                ]
              }
            },
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 201\", function () { pm.response.to.have.status(201); });",
                  "const body = pm.response.json();",
                  "pm.test(\"Response has token and refreshToken\", function () {",
                  "  pm.expect(body.token).to.be.a(\"string\").and.not.empty;",
                  "  pm.expect(body.refreshToken).to.be.a(\"string\").and.not.empty;",
                  "});",
                  "pm.test(\"Password hash is never returned\", function () {",
                  "  pm.expect(JSON.stringify(body)).to.not.include(\"passwordHash\");",
                  "});",
                  "pm.environment.set(\"token\", body.token);",
                  "pm.environment.set(\"refreshToken\", body.refreshToken);"
                ]
              }
            }
          ]
        },
        {
          "name": "02 Login (saves token)",
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{baseUrl}}/api/Auth/login",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Auth",
                "login"
              ]
            },
            "body": {
              "mode": "raw",
              "raw": "{\n  \"email\": \"{{email}}\",\n  \"password\": \"{{password}}\"\n}",
              "options": {
                "raw": {
                  "language": "json"
                }
              }
            },
            "auth": {
              "type": "noauth"
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 200\", function () { pm.response.to.have.status(200); });",
                  "const body = pm.response.json();",
                  "pm.test(\"Login returns a token\", function () { pm.expect(body.token).to.be.a(\"string\").and.not.empty; });",
                  "pm.environment.set(\"token\", body.token);",
                  "pm.environment.set(\"refreshToken\", body.refreshToken);"
                ]
              }
            }
          ]
        },
        {
          "name": "03 Me (who am I)",
          "request": {
            "method": "GET",
            "header": [],
            "url": {
              "raw": "{{baseUrl}}/api/Auth/me",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Auth",
                "me"
              ]
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 200\", function () { pm.response.to.have.status(200); });",
                  "const me = pm.response.json();",
                  "pm.test(\"Profile matches the registered email\", function () { pm.expect(me.email).to.eql(pm.environment.get(\"email\")); });",
                  "pm.test(\"Phone was cleaned (spaces removed)\", function () { pm.expect(me.phone).to.eql(\"01012345678\"); });",
                  "pm.test(\"Dates end with Z (UTC)\", function () { pm.expect(me.createdAt).to.match(/Z$/); });"
                ]
              }
            }
          ]
        },
        {
          "name": "03b PUT Me (update profile)",
          "request": {
            "method": "PUT",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{baseUrl}}/api/Auth/me",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Auth",
                "me"
              ]
            },
            "body": {
              "mode": "raw",
              "raw": "{\n  \"fullName\": \"Mariam Hassan\",\n  \"phone\": \"010-1234-5678\",\n  \"address\": \"12 Nile St, Ismailia\"\n}",
              "options": {
                "raw": {
                  "language": "json"
                }
              }
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 200\", function () { pm.response.to.have.status(200); });",
                  "pm.test(\"Profile was updated\", function () {",
                  "  const me = pm.response.json();",
                  "  pm.expect(me.fullName).to.eql(\"Mariam Hassan\");",
                  "  pm.expect(me.phone).to.eql(\"01012345678\");",
                  "  pm.expect(me.address).to.eql(\"12 Nile St, Ismailia\");",
                  "});"
                ]
              }
            }
          ]
        },
        {
          "name": "04 GET Products (page 1, saves 2 product ids)",
          "request": {
            "method": "GET",
            "header": [],
            "url": {
              "raw": "{{baseUrl}}/api/Products",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Products"
              ]
            },
            "auth": {
              "type": "noauth"
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 200\", function () { pm.response.to.have.status(200); });",
                  "const body = pm.response.json();",
                  "pm.test(\"Response is a page: items, total, page, pageSize\", function () {",
                  "  pm.expect(body).to.have.all.keys(\"items\", \"total\", \"page\", \"pageSize\");",
                  "  pm.expect(body.items).to.be.an(\"array\");",
                  "  pm.expect(body.page).to.eql(1);",
                  "  pm.expect(body.pageSize).to.eql(20);",
                  "});",
                  "pm.test(\"Every product has imageUrl and a valid stockStatus\", function () {",
                  "  body.items.forEach(function (p) {",
                  "    pm.expect(p).to.have.property(\"imageUrl\");",
                  "    pm.expect([\"InStock\", \"Low\", \"OutOfStock\"]).to.include(p.stockStatus);",
                  "  });",
                  "});",
                  "const usable = body.items.filter(function (p) { return p.stockStatus === \"InStock\"; });",
                  "pm.test(\"At least 2 products are well in stock\", function () { pm.expect(usable.length).to.be.at.least(2); });",
                  "pm.environment.set(\"productId\", usable[0].id);",
                  "pm.environment.set(\"productId2\", usable[1].id);",
                  "pm.environment.set(\"stockBefore\", usable[0].stock);"
                ]
              }
            }
          ]
        },
        {
          "name": "04b GET Products ?page=1&pageSize=2",
          "request": {
            "method": "GET",
            "header": [],
            "url": {
              "raw": "{{baseUrl}}/api/Products?page=1&pageSize=2",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Products"
              ],
              "query": [
                {
                  "key": "page",
                  "value": "1"
                },
                {
                  "key": "pageSize",
                  "value": "2"
                }
              ]
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 200\", function () { pm.response.to.have.status(200); });",
                  "const body = pm.response.json();",
                  "pm.test(\"Page 1 has exactly 2 items and pageSize 2\", function () {",
                  "  pm.expect(body.items.length).to.eql(2);",
                  "  pm.expect(body.pageSize).to.eql(2);",
                  "  pm.expect(body.total).to.be.above(2);",
                  "});",
                  "pm.environment.set(\"page1Ids\", JSON.stringify(body.items.map(function (p) { return p.id; })));",
                  "pm.environment.set(\"productsTotal\", body.total);"
                ]
              }
            }
          ]
        },
        {
          "name": "04c GET Products ?page=2&pageSize=2",
          "request": {
            "method": "GET",
            "header": [],
            "url": {
              "raw": "{{baseUrl}}/api/Products?page=2&pageSize=2",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Products"
              ],
              "query": [
                {
                  "key": "page",
                  "value": "2"
                },
                {
                  "key": "pageSize",
                  "value": "2"
                }
              ]
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 200\", function () { pm.response.to.have.status(200); });",
                  "const body = pm.response.json();",
                  "pm.test(\"Page 2 has different products and the same total\", function () {",
                  "  const page1 = JSON.parse(pm.environment.get(\"page1Ids\"));",
                  "  body.items.forEach(function (p) { pm.expect(page1).to.not.include(p.id); });",
                  "  pm.expect(body.total).to.eql(Number(pm.environment.get(\"productsTotal\")));",
                  "});"
                ]
              }
            }
          ]
        },
        {
          "name": "04d GET Products ?pageSize=1000 (limited to 50)",
          "request": {
            "method": "GET",
            "header": [],
            "url": {
              "raw": "{{baseUrl}}/api/Products?pageSize=1000",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Products"
              ],
              "query": [
                {
                  "key": "pageSize",
                  "value": "1000"
                }
              ]
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 200\", function () { pm.response.to.have.status(200); });",
                  "pm.test(\"pageSize is limited to 50\", function () {",
                  "  const body = pm.response.json();",
                  "  pm.expect(body.pageSize).to.eql(50);",
                  "  pm.expect(body.items.length).to.be.at.most(50);",
                  "});"
                ]
              }
            }
          ]
        },
        {
          "name": "05 GET Products ?search=Paracetamol",
          "request": {
            "method": "GET",
            "header": [],
            "url": {
              "raw": "{{baseUrl}}/api/Products?search=Paracetamol",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Products"
              ],
              "query": [
                {
                  "key": "search",
                  "value": "Paracetamol"
                }
              ]
            },
            "auth": {
              "type": "noauth"
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 200\", function () { pm.response.to.have.status(200); });",
                  "pm.test(\"Search finds at least one product\", function () {",
                  "  pm.expect(pm.response.json().items.length).to.be.at.least(1);",
                  "});"
                ]
              }
            }
          ]
        },
        {
          "name": "06 GET Products ?categoryId=1",
          "request": {
            "method": "GET",
            "header": [],
            "url": {
              "raw": "{{baseUrl}}/api/Products?categoryId=1",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Products"
              ],
              "query": [
                {
                  "key": "categoryId",
                  "value": "1"
                }
              ]
            },
            "auth": {
              "type": "noauth"
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 200\", function () { pm.response.to.have.status(200); });",
                  "pm.test(\"Every product is in category 1, and total matches\", function () {",
                  "  const body = pm.response.json();",
                  "  pm.expect(body.total).to.be.at.least(1);",
                  "  body.items.forEach(function (p) { pm.expect(p.categoryId).to.eql(1); });",
                  "});"
                ]
              }
            }
          ]
        },
        {
          "name": "07 POST Cart (item A, quantity 2)",
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{baseUrl}}/api/Cart",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Cart"
              ]
            },
            "body": {
              "mode": "raw",
              "raw": "{\n  \"productId\": {{productId}},\n  \"quantity\": 2\n}",
              "options": {
                "raw": {
                  "language": "json"
                }
              }
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 201\", function () { pm.response.to.have.status(201); });",
                  "pm.environment.set(\"cartItemId\", pm.response.json().id);"
                ]
              }
            }
          ]
        },
        {
          "name": "08 POST Cart (item B, quantity 1)",
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{baseUrl}}/api/Cart",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Cart"
              ]
            },
            "body": {
              "mode": "raw",
              "raw": "{\n  \"productId\": {{productId2}},\n  \"quantity\": 1\n}",
              "options": {
                "raw": {
                  "language": "json"
                }
              }
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 201\", function () { pm.response.to.have.status(201); });"
                ]
              }
            }
          ]
        },
        {
          "name": "09 PUT Cart (item A quantity to 3)",
          "request": {
            "method": "PUT",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{baseUrl}}/api/Cart/{{cartItemId}}",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Cart",
                "{{cartItemId}}"
              ]
            },
            "body": {
              "mode": "raw",
              "raw": "{\n  \"quantity\": 3\n}",
              "options": {
                "raw": {
                  "language": "json"
                }
              }
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 200\", function () { pm.response.to.have.status(200); });",
                  "pm.test(\"Quantity is now 3\", function () { pm.expect(pm.response.json().quantity).to.eql(3); });"
                ]
              }
            }
          ]
        },
        {
          "name": "10 GET Cart (2 lines, new fields)",
          "request": {
            "method": "GET",
            "header": [],
            "url": {
              "raw": "{{baseUrl}}/api/Cart",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Cart"
              ]
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 200\", function () { pm.response.to.have.status(200); });",
                  "const cart = pm.response.json();",
                  "pm.test(\"Cart has 2 lines\", function () { pm.expect(cart.items.length).to.eql(2); });",
                  "pm.test(\"itemCount is 4 (3 of item A + 1 of item B) and canCheckout is true\", function () {",
                  "  pm.expect(cart.itemCount).to.eql(4);",
                  "  pm.expect(cart.canCheckout).to.eql(true);",
                  "});",
                  "pm.test(\"Each line has imageUrl, stock and isAvailable\", function () {",
                  "  cart.items.forEach(function (l) {",
                  "    pm.expect(l).to.have.property(\"imageUrl\");",
                  "    pm.expect(l.stock).to.be.a(\"number\");",
                  "    pm.expect(l.isAvailable).to.eql(true);",
                  "  });",
                  "});"
                ]
              }
            }
          ]
        },
        {
          "name": "11 POST Orders (checkout)",
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{baseUrl}}/api/Orders",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Orders"
              ]
            },
            "body": {
              "mode": "raw",
              "raw": "{\n  \"shippingAddress\": \"12 Test Street, Test City\"\n}",
              "options": {
                "raw": {
                  "language": "json"
                }
              }
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 201\", function () { pm.response.to.have.status(201); });",
                  "const order = pm.response.json();",
                  "pm.test(\"Order has 2 items, Pending status and a total\", function () {",
                  "  pm.expect(order.items.length).to.eql(2);",
                  "  pm.expect(order.status).to.eql(\"Pending\");",
                  "  pm.expect(order.totalAmount).to.be.above(0);",
                  "});",
                  "pm.test(\"Total equals the sum of the subtotals\", function () {",
                  "  const sum = order.items.reduce(function (s, i) { return s + i.subtotal; }, 0);",
                  "  pm.expect(Math.round(order.totalAmount * 100)).to.eql(Math.round(sum * 100));",
                  "});",
                  "pm.environment.set(\"orderId\", order.id);"
                ]
              }
            }
          ]
        },
        {
          "name": "12 GET Cart (now empty)",
          "request": {
            "method": "GET",
            "header": [],
            "url": {
              "raw": "{{baseUrl}}/api/Cart",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Cart"
              ]
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 200\", function () { pm.response.to.have.status(200); });",
                  "pm.test(\"Cart is empty after checkout\", function () {",
                  "  const cart = pm.response.json();",
                  "  pm.expect(cart.items.length).to.eql(0);",
                  "  pm.expect(cart.totalAmount).to.eql(0);",
                  "  pm.expect(cart.itemCount).to.eql(0);",
                  "  pm.expect(cart.canCheckout).to.eql(false);",
                  "});"
                ]
              }
            }
          ]
        },
        {
          "name": "13 GET Product A (stock went down by 3)",
          "request": {
            "method": "GET",
            "header": [],
            "url": {
              "raw": "{{baseUrl}}/api/Products/{{productId}}",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Products",
                "{{productId}}"
              ]
            },
            "auth": {
              "type": "noauth"
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 200\", function () { pm.response.to.have.status(200); });",
                  "pm.test(\"Stock decreased by the ordered quantity (3)\", function () {",
                  "  const before = parseInt(pm.environment.get(\"stockBefore\"));",
                  "  pm.expect(pm.response.json().stock).to.eql(before - 3);",
                  "});"
                ]
              }
            }
          ]
        },
        {
          "name": "14 GET Orders (my orders)",
          "request": {
            "method": "GET",
            "header": [],
            "url": {
              "raw": "{{baseUrl}}/api/Orders",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Orders"
              ]
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 200\", function () { pm.response.to.have.status(200); });",
                  "const orders = pm.response.json();",
                  "pm.test(\"My list contains the new order\", function () {",
                  "  const ids = orders.map(function (o) { return o.id; });",
                  "  pm.expect(ids).to.include(Number(pm.environment.get(\"orderId\")));",
                  "});",
                  "pm.test(\"Order dates end with Z (UTC)\", function () {",
                  "  orders.forEach(function (o) { pm.expect(o.orderDate).to.match(/Z$/); });",
                  "});"
                ]
              }
            }
          ]
        },
        {
          "name": "15 GET Order by id",
          "request": {
            "method": "GET",
            "header": [],
            "url": {
              "raw": "{{baseUrl}}/api/Orders/{{orderId}}",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Orders",
                "{{orderId}}"
              ]
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 200\", function () { pm.response.to.have.status(200); });",
                  "pm.test(\"Returns my order with its 2 items\", function () {",
                  "  const order = pm.response.json();",
                  "  pm.expect(order.id).to.eql(Number(pm.environment.get(\"orderId\")));",
                  "  pm.expect(order.items.length).to.eql(2);",
                  "});"
                ]
              }
            }
          ]
        },
        {
          "name": "16 GET Orders with NO token (401)",
          "request": {
            "method": "GET",
            "header": [],
            "url": {
              "raw": "{{baseUrl}}/api/Orders",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Orders"
              ]
            },
            "auth": {
              "type": "noauth"
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 401\", function () { pm.response.to.have.status(401); });"
                ]
              }
            }
          ]
        }
      ]
    },
    {
      "name": "2 Failure paths (run after the happy path)",
      "item": [
        {
          "name": "F01 Checkout with an empty cart (400)",
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{baseUrl}}/api/Orders",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Orders"
              ]
            },
            "body": {
              "mode": "raw",
              "raw": "{\n  \"shippingAddress\": \"12 Test Street, Test City\"\n}",
              "options": {
                "raw": {
                  "language": "json"
                }
              }
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 400\", function () { pm.response.to.have.status(400); });"
                ]
              }
            }
          ]
        },
        {
          "name": "F02 Add to cart: quantity above stock (400)",
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{baseUrl}}/api/Cart",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Cart"
              ]
            },
            "body": {
              "mode": "raw",
              "raw": "{\n  \"productId\": {{productId}},\n  \"quantity\": 100000\n}",
              "options": {
                "raw": {
                  "language": "json"
                }
              }
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 400\", function () { pm.response.to.have.status(400); });"
                ]
              }
            }
          ]
        },
        {
          "name": "F03 Add to cart: quantity 0 (400)",
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{baseUrl}}/api/Cart",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Cart"
              ]
            },
            "body": {
              "mode": "raw",
              "raw": "{\n  \"productId\": {{productId}},\n  \"quantity\": 0\n}",
              "options": {
                "raw": {
                  "language": "json"
                }
              }
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 400\", function () { pm.response.to.have.status(400); });"
                ]
              }
            }
          ]
        },
        {
          "name": "F04 Add to cart: missing product (404)",
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{baseUrl}}/api/Cart",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Cart"
              ]
            },
            "body": {
              "mode": "raw",
              "raw": "{\n  \"productId\": 999999,\n  \"quantity\": 1\n}",
              "options": {
                "raw": {
                  "language": "json"
                }
              }
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 404\", function () { pm.response.to.have.status(404); });"
                ]
              }
            }
          ]
        },
        {
          "name": "F05 Cart with NO token (401)",
          "request": {
            "method": "GET",
            "header": [],
            "url": {
              "raw": "{{baseUrl}}/api/Cart",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Cart"
              ]
            },
            "auth": {
              "type": "noauth"
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 401\", function () { pm.response.to.have.status(401); });"
                ]
              }
            }
          ]
        },
        {
          "name": "F06 Cart with a garbage token (401)",
          "request": {
            "method": "GET",
            "header": [
              {
                "key": "Authorization",
                "value": "Bearer abc"
              }
            ],
            "url": {
              "raw": "{{baseUrl}}/api/Cart",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Cart"
              ]
            },
            "auth": {
              "type": "noauth"
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 401\", function () { pm.response.to.have.status(401); });"
                ]
              }
            }
          ]
        },
        {
          "name": "F07 Login with the wrong password (401)",
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{baseUrl}}/api/Auth/login",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Auth",
                "login"
              ]
            },
            "body": {
              "mode": "raw",
              "raw": "{\n  \"email\": \"{{email}}\",\n  \"password\": \"WrongPassword123!\"\n}",
              "options": {
                "raw": {
                  "language": "json"
                }
              }
            },
            "auth": {
              "type": "noauth"
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 401\", function () { pm.response.to.have.status(401); });"
                ]
              }
            }
          ]
        },
        {
          "name": "F08 Register the same email twice (400)",
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{baseUrl}}/api/Auth/register",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Auth",
                "register"
              ]
            },
            "body": {
              "mode": "raw",
              "raw": "{\n  \"fullName\": \"Test Customer\",\n  \"email\": \"{{email}}\",\n  \"password\": \"{{password}}\"\n}",
              "options": {
                "raw": {
                  "language": "json"
                }
              }
            },
            "auth": {
              "type": "noauth"
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 400\", function () { pm.response.to.have.status(400); });"
                ]
              }
            }
          ]
        },
        {
          "name": "F09 Register a SECOND user (saves tokenB)",
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{baseUrl}}/api/Auth/register",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Auth",
                "register"
              ]
            },
            "body": {
              "mode": "raw",
              "raw": "{\n  \"fullName\": \"Second Customer\",\n  \"email\": \"{{emailB}}\",\n  \"password\": \"{{password}}\"\n}",
              "options": {
                "raw": {
                  "language": "json"
                }
              }
            },
            "auth": {
              "type": "noauth"
            }
          },
          "response": [],
          "event": [
            {
              "listen": "prerequest",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.environment.set(\"emailB\", \"second\" + Date.now() + \"@example.com\");"
                ]
              }
            },
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 201\", function () { pm.response.to.have.status(201); });",
                  "pm.environment.set(\"tokenB\", pm.response.json().token);"
                ]
              }
            }
          ]
        },
        {
          "name": "F10 Second user reads MY order (404, not 403)",
          "request": {
            "method": "GET",
            "header": [],
            "url": {
              "raw": "{{baseUrl}}/api/Orders/{{orderId}}",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Orders",
                "{{orderId}}"
              ]
            },
            "auth": {
              "type": "bearer",
              "bearer": [
                {
                  "key": "token",
                  "value": "{{tokenB}}",
                  "type": "string"
                }
              ]
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 404\", function () { pm.response.to.have.status(404); });"
                ]
              }
            }
          ]
        },
        {
          "name": "F11 Second user sees none of my orders (empty list)",
          "request": {
            "method": "GET",
            "header": [],
            "url": {
              "raw": "{{baseUrl}}/api/Orders",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Orders"
              ]
            },
            "auth": {
              "type": "bearer",
              "bearer": [
                {
                  "key": "token",
                  "value": "{{tokenB}}",
                  "type": "string"
                }
              ]
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 200\", function () { pm.response.to.have.status(200); });",
                  "pm.test(\"Second user has no orders\", function () { pm.expect(pm.response.json().length).to.eql(0); });"
                ]
              }
            }
          ]
        },
        {
          "name": "F12 PUT Me with a bad phone (400)",
          "request": {
            "method": "PUT",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{baseUrl}}/api/Auth/me",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Auth",
                "me"
              ]
            },
            "body": {
              "mode": "raw",
              "raw": "{\n  \"fullName\": \"Test Customer\",\n  \"phone\": \"abc\"\n}",
              "options": {
                "raw": {
                  "language": "json"
                }
              }
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 400\", function () { pm.response.to.have.status(400); });"
                ]
              }
            }
          ]
        },
        {
          "name": "F13 PUT Me with NO token (401)",
          "request": {
            "method": "PUT",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{baseUrl}}/api/Auth/me",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Auth",
                "me"
              ]
            },
            "body": {
              "mode": "raw",
              "raw": "{\n  \"fullName\": \"Test Customer\"\n}",
              "options": {
                "raw": {
                  "language": "json"
                }
              }
            },
            "auth": {
              "type": "noauth"
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 401\", function () { pm.response.to.have.status(401); });"
                ]
              }
            }
          ]
        },
        {
          "name": "F14 POST Products with NO token (401)",
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{baseUrl}}/api/Products",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Products"
              ]
            },
            "body": {
              "mode": "raw",
              "raw": "{\n  \"name\": \"Should not be created\",\n  \"price\": 10,\n  \"stock\": 1,\n  \"categoryId\": 1\n}",
              "options": {
                "raw": {
                  "language": "json"
                }
              }
            },
            "auth": {
              "type": "noauth"
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 401\", function () { pm.response.to.have.status(401); });"
                ]
              }
            }
          ]
        },
        {
          "name": "F15 POST Products as a normal customer (403)",
          "request": {
            "method": "POST",
            "header": [
              {
                "key": "Content-Type",
                "value": "application/json"
              }
            ],
            "url": {
              "raw": "{{baseUrl}}/api/Products",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Products"
              ]
            },
            "body": {
              "mode": "raw",
              "raw": "{\n  \"name\": \"Should not be created\",\n  \"price\": 10,\n  \"stock\": 1,\n  \"categoryId\": 1\n}",
              "options": {
                "raw": {
                  "language": "json"
                }
              }
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 403\", function () { pm.response.to.have.status(403); });"
                ]
              }
            }
          ]
        },
        {
          "name": "F16 DELETE Product as a normal customer (403)",
          "request": {
            "method": "DELETE",
            "header": [],
            "url": {
              "raw": "{{baseUrl}}/api/Products/{{productId}}",
              "host": [
                "{{baseUrl}}"
              ],
              "path": [
                "api",
                "Products",
                "{{productId}}"
              ]
            }
          },
          "response": [],
          "event": [
            {
              "listen": "test",
              "script": {
                "type": "text/javascript",
                "exec": [
                  "pm.test(\"Status is 403\", function () { pm.response.to.have.status(403); });"
                ]
              }
            }
          ]
        }
      ]
    }
  ]
}
```

### 15.10 Manual test plan in Swagger, limitations and next steps

**Manual test plan (Swagger, after running the SQL script and the API):**
1. Register or log in, Authorize with the token.
2. `POST /api/Cart` two different products (for example product 1 quantity 2 and product 2 quantity 1).
3. `POST /api/Orders` with `{ "shippingAddress": "12 Test Street, Test City" }` gives **201** with items and a total. `GET /api/Cart` is now empty. `GET /api/Products/{id}` shows the lower stock. In SQL: `SELECT * FROM dbo.Orders; SELECT * FROM dbo.OrderItems; SELECT Id, Name, Stock FROM dbo.Products;`.
4. `GET /api/Orders` lists it. `GET /api/Orders/{id}` shows it. A second user gets **404** for that id and an empty list.
5. `POST /api/Orders` again with an empty cart gives **400**. Without a token gives **401**. With an address shorter than 5 characters gives **400**.

**Known limitations and notes:**
- **Nothing in Section 15 was compiled or run by the assistant.** Expect possible small compile errors (for example a missing `using`) to fix.
- The **SQL script must run first**, otherwise product endpoints fail on the `RowVersion` column. If `IbnSinaDatabase.sql` is re-run, `Products` is recreated **without** `RowVersion`, so run `IbnSinaOrders.sql` again (and drop the dependent tables first, see 15.6).
- A conflict (409) is not retried automatically. The client may simply try again.
- No payment, no order cancellation (which would need to give the stock back), no order status workflow, no admin endpoints to list all orders or change an order status, no pagination on `GET /api/Orders`.
- The order uses the **current** product price at checkout, which may differ from the price the user saw when adding to the cart. This is normal.
- A product deactivated while in a cart blocks that user's checkout until the line is removed (the message says so).
- The order number is random, with a unique column. A collision would surface as a 500 (extremely unlikely).
- The Products and Categories write endpoints are now Admin-only (done 10 Dec 2026), which Orders relied on.

**Next steps (suggested, none started):**
1. The learner builds and tests Orders, imports the Postman files, runs both folders and reports results or errors.
2. Protect product and category POST, PUT and DELETE with `[Authorize(Roles = Roles.Admin)]` (14.12), then update the Postman collection with an admin login for those requests.
3. Put the Postman files in the GitHub repository (for example a `postman/` folder) with a short README (the deck calls the collection an onboarding kit). Never commit real tokens or secrets.
4. Optional **payment bonus** (deck): `POST /api/Orders/{id}/pay`, an `IPaymentService` interface in Application and a `FakePaymentService` in Infrastructure that approves a test card, moving the order from `Pending` to `Paid`. **Never store card numbers.** A real provider would use its hosted checkout and webhooks.
5. Optional: admin endpoints (all orders, change status, cancel with stock restore), pagination, an explanation for the supervisor of why 404 is used instead of 403.
6. The .NET version decision is unchanged (14.13).


---

## 16. Phase 2: the IbnSina Pharma Android app (Flutter plan), design system and plan review

### 16.1 What changed (read this first, it supersedes some earlier assumptions)

After Sessions 9 to 12 the learner wrote, in a separate planning conversation with another assistant, a plan for an **Android app built with Flutter** on top of the existing API (file `PLAN_1_.md`, last updated 8 December 2026) and an HTML **design system** page (`IbnSina_Pharma_design_system_4_.html`, also hosted at https://claude.ai/artifact/PoP7i8gttqKyF1znkKj64S). On 10 December 2026 the learner uploaded both and asked for a thorough review, then said "lets go forward". The assistant reviewed both (16.5), then continued with the **backend changes the plan requires** (Section 17). The Flutter code itself has **not been started**.

**Corrections to earlier sections (the later information wins):**
- **Customers are individuals, not pharmacies.** Earlier sections (3, 7.1, 8.3, 13, 14) talk about "pharmacies buying from providers". That was an assumption. Now: **IbnSina Pharma is the only provider**, there is **no Providers table**, the user's "Name" is the customer's **full name**, and **admins are IbnSina staff** using the same app.
- **Platform and locale:** Android only, portrait phone, **English-only screens**, currency **EGP**, app name **IbnSina Pharma**. Data (names, addresses) may be Arabic. A prescription flow is future work: the **demo catalog is non-prescription only** (no Antibiotics category in the demo, which means the current seed data in `IbnSinaDatabase.sql` with Antibiotics and Amoxicillin/Azithromycin must be replaced by the demo data script, see 17.6 step B1.9).
- **Payment** becomes a fake gateway and **order status vs payment status** are separated (details in the plan below). The current `OrderStatus` constants (Pending, Paid, Shipped, Delivered, Cancelled) will change in Batch 2.
- **The product list endpoint will change shape** (pagination), which breaks the existing Postman collection until it is updated.

**The learner now uses two assistants** (this one and another one) because of usage limits, and also plans to use the **Antigravity agent** to write Flutter code. Text pasted from another assistant must be checked against this file and the real code before relying on it. One such text (steps B1.1 to B1.3, see 17.1) was verified as consistent with the scripts.

### 16.2 Status (10 December 2026)

| Item | Status |
|---|---|
| Flutter plan and design system | Written by the learner and another assistant. **Reviewed by this assistant** (16.5). Building not started. |
| Product and Category write endpoints protected with the Admin role | **Learner reported done** ("the PUT and DELETE endpoints for products are now protected with admin role"; earlier: "I have protected the product and category endpoints"). Placement **confirmed on 13 Dec 2026**: `[Authorize(Roles = Roles.Admin)]` sits directly under `[HttpPost]`, `[HttpPut]` and `[HttpDelete]` in both controllers, as shown in this file. |
| Backend Batch 1 steps B1.1 to B1.8 (SQL columns and constraints, ImageUrl, static files, stock status, safer product update, pagination, phone/address + profile update, UTC dates, cart details) | **Done and built with 0 errors** (learner, 10 to 13 Dec). See Sections 17 and 17.10. |
| B1.9 | Postman part done and green; demo data script postponed by the learner; demo accounts not reported. See 17.11. |
| Flutter project F1 to F5, backend Batches 2 and 3 | Not started. |

### 16.3 The plan, verbatim (`PLAN_1_.md`, last updated 8 December 2026)

Treat this as the **owner's source of truth** for the app. Items marked **(proposed)** inside it are unconfirmed.

`````markdown
# IbnSina Pharma: Flutter App Plan

Last updated: 8 December 2026
Status: planning finished, building not started

This file is the single source of truth for the Android app and for the backend changes it needs. Anything marked **(proposed)** is a suggestion that has not been confirmed. Everything else was decided in the planning conversation.

Design reference page: https://claude.ai/artifact/PoP7i8gttqKyF1znkKj64S

---

## 1. Overview

- **What:** an Android app where individual customers browse and order medicines and health products from IbnSina Pharma, which is the only provider. Admins are IbnSina staff and use the same app.
- **Customers are individuals, not pharmacies.** The "Name" field is the customer's full name.
- **Platform:** Android only, phone in portrait, English only. App name: **IbnSina Pharma**. Currency: **EGP**.
- **Backend:** the existing ASP.NET Core Web API (clean architecture, EF Core, SQL Server, JWT with rotating refresh tokens). The app never touches the database.
- **Demo catalog:** non-prescription items only. There is no Antibiotics category in the demo. A prescription flow is future work.
- **Data can be Arabic** (names, addresses are NVARCHAR). The app screens stay English.
- **Build style:** a mix of hand-typing and Antigravity's agent, with small steps the learner can run and understand.
- **Deadline:** none fixed. Quality over speed.

---

## 2. Decisions log

### Flow
- First launch: 2 onboarding screens, then Login with a **Skip** button that goes to Home as a guest. A "Create account" link is on Login.
- Later launches, logged out: open Home as a guest. A returning logged-in user restores the session.
- Guests browse freely. Tapping **+ / Add to cart** sends them to Login, then the item is added automatically after they return.
- Cart, Orders and Profile tabs show a "Sign in" prompt for guests.
- Customer bottom bar: **Home, Cart (count badge), Orders, Profile.**
- Admins land on a **separate admin home** after login, with a "Switch to shopping" button. The shopping side shows "Back to admin" for admins.

### Home screen (top to bottom)
1. Logo row on the ambient background (scrolls away). Right side: **Sign in** button for guests, avatar for logged-in users.
2. **Search bar** "Search products", **pinned** at the top while scrolling.
3. **Slider:** fixed images bundled in the app, 3 to 4 slides, auto-advance, dots, rounded 28, **not tappable**.
4. **Category buttons:** horizontally scrolling row, soft raised icon + label, with an "All" option.
5. **Product grid, 2 columns.**
- While the user types in search, the slider and category buttons collapse so results fill the screen.
- Search waits about 450 ms after typing stops before calling the API.
- Infinite scroll with 20 items per page.

### Product cards and page
- Card: image tile (gradient placeholder when no image), stock badge, name (2 lines max), price, round gradient **+** button.
- **+ adds 1 to the cart immediately**, shows a short "Added to cart" toast and updates the badge. Tapping the rest of the card opens the product page.
- **Out of stock:** card greyed out, + disabled. **Hidden (inactive) products never appear.**
- Stock labels shown to customers: **In stock / Low / Out of stock.** Low = 1 to 20 units, Out = 0. The server decides the label.
- Product page: **full screen.** Big image, soft round back button, stock badge, category, name, price, description, quantity stepper (max = stock). Total and "Add to cart" fixed at the bottom.

### Cart
- Rows with image tile, name, price, quantity stepper, remove. "Clear cart" link. Total card.
- A product hidden after being added shows greyed out with "No longer available" and a Remove link. **Checkout stays disabled until it is removed.**

### Checkout and orders
- Checkout asks for: delivery address, phone number, payment method.
- Address and phone are **prefilled from the account** and editable. A checkbox "Save as my delivery address" updates the account.
- Payment: **Cash on delivery** or **Card** (radio). Card shows a **fake card screen** (number, expiry, CVV) with local format checks. Card data is never stored or logged.
- Order total = sum of items. No delivery fee or tax for now. Keep the total calculation in one place so a fee can be added later.
- Order is created first, then paid (card). If payment fails the order stays Pending and Unpaid, and the user can retry or cancel.
- **Order status** (separate from payment): Pending, Shipped, Delivered, Cancelled.
- **Payment status:** Unpaid, Paid, Refunded.
  - Card payment success: Paid immediately.
  - Cash order: becomes Paid automatically when an admin marks it Delivered.
  - Cancelled card order that was Paid: Refunded.
- **Customers can cancel while the order is Pending** (until it ships). Cancel restores stock. It needs a confirmation dialog. A second cancel must fail.
- Orders list: newest first, status chip + payment chip, pull to refresh. Order details: items (price snapshot), total, address, phone, payment, status.
- **Order again:** adds all still-available items to the cart and tells the user which were skipped.

### Profile
- Full name, email, phone, address. Edit phone and address. Logout. Admins also see "Switch to admin".
- Register form: full name, email, **phone (optional)**, password (min 8 characters).

### Admin
First version includes:
- **Dashboard:** pending orders, low-stock and out-of-stock counts, total sales (EGP, excluding cancelled), number of customers, last 5 orders, order counts by status.
- **Orders:** list with status filter, details (buyer name, email, phone), change status forward only.
- **Products:** list including hidden ones, search, add and edit (name, description, price, category dropdown, image URL, visible switch), show or hide, stock adjust.
- **Low stock** list (Low and Out).
- **Users:** list, change role (cannot change own role).
- Admin bottom bar **(proposed):** Dashboard, Orders, Products, Users. Low stock reachable from the dashboard.

### Look and feel
- Blue and white, rounded, modern, not AI-looking. No emojis anywhere. Real Material icons only.
- Primary blue **#00518a**, background **#f3f3f3**, fields and cards **#ffffff**. Font **Nunito** (friendly and rounded).
- **Gradients, and only here:**
  - Primary gradient on main buttons, round add buttons and the admin dashboard header: 135 degrees, #00518a to #006aa8.
  - **Ambient strong** (logo colors) on onboarding, login and splash.
  - **Ambient soft** (blues only) behind every other screen, admin included.
  - Product cards stay plain white.
- Radii: 28 large surfaces, 20 buttons, fields and rows, fully round for chips and circles. Inner shapes use outer radius minus padding.
- Soft raised (neumorphic) style only on small round or square elements: back button, icon containers, stepper buttons, category buttons.
- Glass style only on the login card (translucent white, white border, no blur).
- Every scrollable screen has the **bounce** effect at the end. Pull to refresh on products and orders.
- Loading: centered spinner, button spinner, and **grey skeleton cards** on the product grid.
- Touches included: pull to refresh, cart count badge, Order again.

### Demo data
- 6 categories: Pain Relief, Vitamins and Supplements, Medical Supplies, Skin Care, Hair Care, Baby Care (the owner may add more).
- About 25 non-prescription products with real brand names (for example Panadol), generic descriptions, EGP prices, and image files.
- One demo customer account and one demo admin account.
- Product photos of branded packaging belong to the brands: fine for a university demo, not for public use.

---

## 3. Backend changes

Existing routes (see Swagger for exact shapes):
- Auth: `POST /api/Auth/register`, `login`, `refresh`, `logout`, `GET /api/Auth/me`
- Products: `GET /api/Products`, `GET /api/Products/{id}`, `POST`, `PUT /{id}`, `DELETE /{id}` (write endpoints are Admin only)
- Categories: `GET /api/Categories`, `GET /{id}`, `POST`, `PUT /{id}`, `DELETE /{id}` (write endpoints are Admin only)
- Cart: `GET /api/Cart`, `POST /api/Cart`, `PUT /api/Cart/{id}`, `DELETE /api/Cart/{id}`, `DELETE /api/Cart`
- Orders: `POST /api/Orders` (checkout, currently takes only `shippingAddress`), `GET /api/Orders`, `GET /api/Orders/{id}`
- Users (Admin only): `GET /api/Users`, `PUT /api/Users/{id}/role`

Error shapes the app must handle: `{ "message": "..." }` for 400 (ArgumentException) and 409 (InvalidOperationException), ASP.NET validation errors (`errors` dictionary), 401, 403, 404, 500, plus no network and timeouts.

### Batch 1: before any screens
- [ ] **Products:** add `ImageUrl` (NVARCHAR(500), nullable) to the SQL table, entity and all product DTOs.
- [ ] **Image files:** create `wwwroot/images/products/`, add `app.UseStaticFiles();` after `UseHttpsRedirection()`. The database stores the relative path (`/images/products/panadol-500.jpg`). The app prefixes the API address, and uses the value as is if it starts with `http`.
- [ ] **Pagination:** `GET /api/Products?page=1&pageSize=20` returns `{ items, total, page, pageSize }`. Default page size 20, max 50. Keep search and category filter. Update the Postman tests.
- [ ] **Stock status:** product DTOs include `stockStatus` (InStock, Low, OutOfStock). Threshold is one setting, `Inventory:LowStockThreshold = 20`.
- [ ] **UTC dates:** all dates are sent as UTC with a trailing `Z`.
- [ ] **Users:** add nullable `Phone` (NVARCHAR(30)) and `Address` (NVARCHAR(300)). Register accepts an optional phone. `UserDto` includes both. Add `PUT /api/Auth/me` to update full name, phone and address.
- [ ] **Fixes from the code review:**
  - Catch `DbUpdateConcurrencyException` on product update and delete and return 409, not 500.
  - Add database CHECK constraints: `Stock >= 0`, `Quantity > 0`.
  - Do not let `PUT /api/Products/{id}` overwrite stock (moves to the stock endpoint in Batch 3).
- [ ] **Demo data script:** categories, about 25 products, demo customer and admin.

### Batch 2: before checkout and orders screens
- [ ] **Orders table:** add `PaymentMethod` (CashOnDelivery, Card), `PaymentStatus` (Unpaid, Paid, Refunded), `ContactPhone`, and `RowVersion`.
- [ ] **Statuses:** order status becomes Pending, Shipped, Delivered, Cancelled. Remove Paid from the status line. Migrate existing rows.
- [ ] **Checkout:** `POST /api/Orders` accepts `shippingAddress`, `contactPhone` and `paymentMethod`. Cash orders start Pending and Unpaid.
- [ ] **Fake payment:** `POST /api/Orders/{id}/pay` through a fake payment service. One test card approves (4242 4242 4242 4242) and one declines (4000 0000 0000 0002). Never store or log card data. Success sets PaymentStatus to Paid.
- [ ] **Cancel:** `POST /api/Orders/{id}/cancel`. Owner only, only while Pending. In one transaction: set Cancelled, restore stock, and set Refunded if it was a paid card order. `RowVersion` makes a second or racing cancel fail with 409.
- [ ] **Total calculation** lives in one method.
- [ ] Update Postman: new checkout body, pay, cancel, and the double-click and double-cancel tests.

### Batch 3: before the admin screens
- [ ] `GET /api/admin/orders?status=&page=`, `GET /api/admin/orders/{id}` (includes buyer name, email, phone).
- [ ] `PUT /api/admin/orders/{id}/status`, forward only: Pending, Shipped, Delivered. When a cash order becomes Delivered, set PaymentStatus to Paid.
- [ ] `GET /api/admin/products` (includes hidden, search, paged), show or hide, `PUT /api/admin/products/{id}/stock` for stock adjustments.
- [ ] `GET /api/admin/products/low-stock` (stock 20 or less, including 0).
- [ ] `GET /api/admin/summary`: pending orders, low-stock count, out-of-stock count, total sales, customers, last 5 orders, counts by status.
- [ ] Everything under `/api/admin` has `[Authorize(Roles = Roles.Admin)]` on the controller.

---

## 4. Flutter app specification

### Setup
- Create the project: `flutter create --org com.ibnsina --platforms=android ibnsina_app`. Separate Git repo from the backend. One commit per finished step.
- Test on a real phone over USB, on the same Wi-Fi as the PC.
- API address lives in **one file** (`api_config.dart`).
- Phone to PC checklist: API listens on all addresses (`0.0.0.0`), run the **plain `http` profile only** (the HTTPS redirect would send the phone to an untrusted certificate), Windows Firewall allows the port, Android cleartext traffic enabled for development only. The PC's IP can change when the router restarts.
- Hosting is decided at the end. A hosted API uses HTTPS and removes the setup above.

### Packages (nothing else without asking)
`dio`, `flutter_secure_storage`, `shared_preferences`, `provider`, `google_fonts`, `intl`.

### Folder structure
```
lib/
  main.dart
  core/
    config/api_config.dart
    theme/   app_colors.dart, app_text.dart, app_gradients.dart,
             app_radius.dart, app_shadows.dart, app_space.dart, app_theme.dart
    network/ api_client.dart, api_exception.dart, token_storage.dart
    utils/   formatters.dart
  models/      hand-written classes with fromJson
  services/    auth, product, cart, order, admin
  providers/   auth, cart, orders
  screens/     onboarding, auth, home, product, cart, checkout, orders, profile, admin
  widgets/     app_background, gradient_button, soft_surface, stock_badge,
               status_chip, product_card, quantity_selector, skeleton, ...
assets/images/ logo.png, slider/, onboarding/
```

### Networking and auth
- Tokens live in `flutter_secure_storage`. A `dio` interceptor adds `Authorization: Bearer <token>`.
- On a 401 the app refreshes once and retries. Refresh tokens **rotate**, so only **one refresh runs at a time** and other requests wait for it. If refresh fails, clear the session and return to guest Home.
- On app start, restore the session. The role from the login or refresh response decides the route: Admin goes to the admin home, everyone else to Home.
- Logout calls the API and clears storage.
- A single `ApiException` turns every failure into a readable message.
- Known limits: access tokens last 30 minutes and carry the role (a role change needs a new login or refresh). One refresh token per user, so a second device signs the first one out.

### Other rules
- Models are hand-written, no code generation.
- Dates: convert UTC to local, format with `intl`.
- Prices: `EGP 38.00`, two decimals, currency first.
- Portrait only.
- One global scroll behavior gives the bounce effect and always-scrollable lists so pull to refresh works.
- Search is debounced. Lists paginate with infinite scroll.
- Every network screen has loading, empty and error states.

---

## 5. Design tokens (Flutter names)

Full visual reference: the design system page linked at the top. Values must match it.

### AppColors
| Token | Value | Use |
|---|---|---|
| primary | #00518a | actions, titles, selected |
| primaryEnd | #006aa8 | gradient end |
| accent | #0083bf | icons, links (not behind white text) |
| sky | #57c1e9 | light highlights |
| indigo | #4d5fab | secondary accent |
| background | #f3f3f3 | all screens |
| surface | #ffffff | cards, fields |
| text | #1b2733 | main text |
| textSecondary | #5f6b7a | secondary text |
| border | #e3e6ea | fields, dividers |
| badge | #ad3190 | cart count |
| danger | #b3261e | errors, destructive |

Semantic pairs (background / text): success #e3f3ea / #1d5c3a, low #fde6e1 / #8a3a2c, muted #e9ebee / #5f6b7a, pending #e1f3fb / #0b5d86, info (Shipped) #e6e9f6 / #3a4a8f, warn (Unpaid) #fdf1d8 / #7a5a0b, accent (Refunded) #f1e4f0 / #7b3a76.

Logo spectrum (onboarding, login, splash only): #4d5fab, #9b97ca, #9f58a3, #c18dbf, #ad3190, #ca5ba2, #f48474, #57c1e9, #0083bf.

### AppGradients
- `primary`: linear, 135 degrees, #00518a to #006aa8.
- `ambientStrong`: three radial washes on #f3f3f3: sky 40% at top left, #ca5ba2 24% at top right, indigo 28% at bottom right.
- `ambientSoft`: the same positions at lower strength and blues only: sky 22%, indigo 14%, #0083bf 14%.

### AppRadius, AppSpace
- `large` 28, `medium` 20, `full` 999.
- Space: 4, 8, 12, 16, 24, 32 (xs, s, m, l, xl, xxl). Screen edges 16, between cards 12, sections 24.

### AppShadows
- `card`: offset (0, 8), blur 24, color `Color(0x14001E3C)`.
- `soft`: two shadows. Dark offset (6, 6), blur 14, `Color(0x1A001E3C)`. Light offset (-6, -6), blur 14, white.

### AppText (Nunito via google_fonts)
display 28/800, title 22/800, heading 18/700, body 15/400, label 13/700, caption 12/600, bodyStrong 15/700, price 15/800, button 16/700, badge 12/700. Line height 1.25 for names and headings, 1.5 for body. Product names wrap to 2 lines then ellipsis. Prices, chips, badges and buttons stay on one line.

### Contrast rules
White text is safe on #00518a (8.3:1) and #006aa8 (5.8:1). Not on #0083bf (4.2:1) or any pastel. Status colors are always a soft background with dark text.

---

## 6. Roadmap

Order: B1 → F1 → F2 → F3a → B2 → F3b → B3 → F4 → F5. Each step ends with something the learner can run.

| Step | What | Done when |
|---|---|---|
| **B1** | Backend batch 1 | Swagger shows image URL, paged products, stock status, phone/address, `PUT /me`. Postman passes. |
| **F1** | Foundation: project, folders, theme files, API client, token storage, ambient background widget, bounce behavior | The phone shows the real categories from the API. |
| **F2** | Onboarding, login, register, session restore, refresh, logout | First launch shows onboarding once. Login, restart and refresh all work. Guest skip works. |
| **F3a** | Home (logo row, pinned search, slider, category buttons, grid, skeleton), product page, cart with badge | Browse, search, filter, open a product, add to cart as guest and logged in. |
| **B2** | Backend batch 2 | Checkout with payment method, fake pay, cancel, double-checkout test passes. |
| **F3b** | Checkout, fake card screen, orders, order details, cancel, order again, profile with edit | Place cash and card orders, cancel one, order again, edit phone and address. |
| **B3** | Backend batch 3 | Admin endpoints work in Swagger and Postman. |
| **F4** | Admin: dashboard, orders, products, low stock, users, switch buttons | An admin manages the whole catalog and orders from the phone. |
| **F5** | Polish: app icon, splash, README, screenshots, hosting decision, demo script | Clean install on a phone runs the full demo. |

### Test checklist for the demo
1. Guest browses, searches, filters by category, opens a product.
2. Guest taps + and is sent to login, then the item is in the cart.
3. Register with and without a phone. Login. Restart the app and stay logged in.
4. Add, change quantity, remove, clear. Badge matches.
5. A product hidden by the admin shows as unavailable in the cart and blocks checkout.
6. Cash order and card order (approved and declined test cards).
7. Cancel a Pending order: stock comes back. Cancel again: fails cleanly.
8. Click Checkout twice quickly: one order only.
9. Admin: change status Pending, Shipped, Delivered. A cash order becomes Paid.
10. Non-admin cannot reach admin screens or admin endpoints (403).

---

## 7. Rules for the Antigravity agent

1. Follow this plan. Do not redesign or add features. If something is missing or unclear, ask.
2. Use the token names exactly: AppColors, AppText, AppGradients, AppRadius, AppShadows, AppSpace. **No hard-coded colors, radii, shadows or font sizes inside widgets.**
3. Only the packages in section 4. Ask before adding anything else.
4. **No emojis** in the UI or code. Material icons only. No stock illustrations.
5. Gradients only where section 2 allows them. Product cards stay plain.
6. Keep the code simple and readable for a beginner: small widgets, hand-written models, no code generation, no clever abstractions. Add short comments that explain why, not what.
7. Work in small steps. After each step, stop, tell the user what to run, and wait for confirmation.
8. Never store, log or print card data.
9. Do not change backend contracts silently. If the app needs a backend change, write it down for the backend list.
10. Every network screen has loading, empty and error states. Touch targets are at least 48.
11. All text is English. Money is shown as `EGP 38.00`.
12. Guests can browse. Anything that needs an account goes through login and then returns.
13. Admin screens are hidden for non-admins in the app, and the server enforces it too.

---

## 8. Later list

Sorting, multiple saved addresses, change password and forgot password, Arabic and right-to-left, push notifications, delivery fee or VAT, uploading product images from the admin screen, prescription handling (a flag or upload, and a prescription-only category), order status timeline, swipe to remove cart items, dark mode, automated tests, login rate limiting, a global exception handler with custom exception classes, hosting.

---

## 9. Open items

- Home reference image: the layout above was described in words. Adjust if the image differs.
- Slider images (3 or 4, about 1200x600 JPG, under 300 KB each), onboarding images, and the logo PNG. Check that the logo has a transparent background.
- Final category list and exact brand hex codes if they change. Update the design system page and the theme files together.
- Can an admin cancel an order? Not decided.
- Supervisor questions: public catalog and visible prices, delivery fee or tax, the prescription position (demo is non-prescription only), hosting for the demo.
- Cancelling a paid card order shows "refund pending" wording. Confirm the wording.

`````

### 16.4 Design system digest (from `IbnSina_Pharma_design_system_4_.html`, "version 2")

The page is the **visual reference**: token names in code style (`AppColors.primary`, `AppText.title`, `AppGradients.primary`, `AppRadius.large`, `AppShadows.soft`, `AppSpace.m`, `AppButton.*`, `AppSkeleton`) match the planned Flutter theme files. Colors, gradients, type, radii, shadows and spacing values are listed in plan section 5 (not repeated here). Component measurements taken from the page CSS:

- **Icons:** 24 px, 2 px stroke, round caps and joins, `currentColor`. Set: plus, minus, back, search, home, cart, orders (receipt), user, check, pill. In Flutter use Material icons only (plan rule), these are the shapes to imitate.
- **Buttons:** large = full width, **52 high, radius 20**, text 16/700. Primary = primary gradient with white text. Secondary = white, 1.5 px primary border, primary text. Danger = white, 1.5 px `#b3261e` border and text. Disabled = fill `#dfe3e8`, text `#6b7683`. Small = 40 high, label width plus 22 padding each side. Loading = a small 18 px spinner (2.5 px, white at 40% with a solid white arc) before the label. Pressed = scale 0.98. One main action per screen.
- **Icon buttons:** soft round **48** (back button) and **44** (quantity selector), **34** (stepper inside cart rows, visual size only), gradient round add button **40** (disabled `#dfe3e8` with icon `#8a94a0`). The tap area is padded to **48** in code.
- **Inputs:** white, **52 high, radius 20**, 1 px `#e3e6ea` border, 18 px side padding, text 15. Focus = 2 px primary border. Error = 1.5 px `#b3261e` border with a red hint below. Disabled = `#eceef1` with `#8a94a0` text. Placeholder `#6b7683`. Textarea 96 high. Label 13/700 above (4 px left inset), hint 12/600 below. Dropdown has a 20 px chevron on the right. Checkbox 24 (radius 8), radio 24 (round), switch 52x30. Option rows are at least 44 high.
- **Chips and badges:** category pill 36 high, 16 px side padding, 13/700, selected = primary fill with white text. Status badge 26 high, 12/700, full radius, soft semantic background with dark text.
- **Product row / cart row:** white, 1.5 px white border, **radius 20**, padding 10, card shadow. Image tile 64 square (radius 14 in the page), gradient `#e1f3fb` to `#e6e9f6` with a primary icon. Name 15 (line height 1.25), secondary text 13, price 15/800 primary. The row is dimmed to 55% opacity when the product is unavailable.
- **Product card (grid, 2 columns, gap 12, padding 12/16/16):** white, radius 20, padding 8, image **104 high, radius 12** (outer radius minus padding), stock badge pinned at top-left (14, 14), name 15/700 with margins, price and the 40 px round add button on one row.
- **Home screen:** logo row on the ambient background (logo = conic multicolor circle plus "IbnSina Pharma" 18/800 primary) with a small soft-style **Sign in** pill on the right. **Pinned search bar** (white, 48 high, radius 20, search icon) on a `#f3f3f3` strip with a faint shadow. **Slider** 150 high (2:1 images), radius 28, dots below (7 px, active one 20 wide primary). **Category buttons:** horizontal row, each 64 wide: soft raised 52 box (radius 20) with an icon and a 12/700 label (max two lines). Then the product grid.
- **Bottom bar:** white, top corners radius 28, shadow `0 -6 20 rgba(0,30,60,.06)`. Items: 24 icon in a 56x32 pill (selected = `rgba(0,81,138,.10)` and primary color), label 12/700. Cart badge: 18 high pill, `#ad3190`, white 11/800 count.
- **Gradient header (admin dashboard):** primary gradient, bottom corners radius 28, padding 20/16/18, white text (small 14/600 line above, 20/800 name), white search bar below.
- **Product page:** padding 16, big image **230 high, radius 28** with soft round back button top-left (14, 14) and stock badge top-right. Category label 13/700, name as title, price at 22, description body, quantity selector (min 1, max = stock, button greys at the limit). **Fixed bottom bar** (white, top radius 28): a small total label plus a full Add to cart button.
- **Cart screen:** title and item count, rows with a stepper (soft round buttons), a total card (white, radius 28, padding 18, total in 20/700). The plan adds a remove control, a "Clear cart" link, and for a hidden product a greyed row with "No longer available" and a Remove link, with Checkout disabled. **These last three are not drawn in the page.**
- **Empty state:** soft box 72 (radius 28) with an icon, title 18/700, description 14 secondary, small primary button.
- **Dialog:** white, radius 28, padding 22, max width 320, shadow `0 20 50 rgba(0,30,60,.2)`, scrim `rgba(27,39,51,.45)`, title 18, two 46 high buttons (secondary left, danger or primary right). Example: "Cancel this order?".
- **Toast:** `#1b2733` background, white 14/600 text, check icon, radius 20, padding 14/16. Example: "Added to cart".
- **Loading:** centered 32 px spinner (3.5 px, primary arc on `#d6e3ee`). **Skeleton:** product-card-shaped grey blocks (`#e6e9ed`) with a 1.2 s pulse that stops when reduced motion is on, implemented as one small widget with an animation controller (no package).
- **Onboarding (2 screens):** strong ambient background, a large translucent image placeholder (210 high, radius 28, `rgba(255,255,255,.6)` with a white border), title 22/800, text 15 secondary, left-aligned dots, a Next/Get started primary button and a Skip link. **Login:** strong ambient background, logo row, title and text, a **glass card** (`rgba(255,255,255,.7)`, 1.5 px white border, radius 28, padding 18, **no blur**) holding Email, Password and the Sign in button, then "Skip and browse products" and "New here? Create account" links. **Register:** soft ambient, back button, title, Full name, Email, Phone (optional, hint "Used by the courier when your order is delivered."), Password.
- **Backgrounds:** one shared widget with a strong and a soft setting. Ambient washes are fixed behind content and do not scroll. Cards and fields stay solid white on top.
- **Spacing scale:** 4, 8, 12, 16, 24, 32. Screen edges 16, between cards 12, sections 24.
- **Behavior list:** every scrollable screen bounces at the end (one global scroll behavior), pull to refresh on products and orders, cart tab shows the total item count, out-of-stock products stay visible but greyed and cannot be added, hidden products never appear for customers.
- **Typography page rules:** hierarchy Title for screen titles, Heading for sections, Body strong for names, Body for descriptions. Line height 1.25 names and headings, 1.5 body. Nothing below 12. Names wrap two lines then ellipsis. Prices, chips, badges and buttons never wrap.

### 16.5 Review of the plan and the design system (assistant, 10 December 2026)

**Overall verdict:** both are strong and unusually consistent with each other. The token values in the plan match the page. All the contrast claims were recomputed and are correct. The roadmap order (B1, F1, F2, F3a, B2, F3b, B3, F4, F5) is sensible: backend contracts first, then screens that use them. The gaps below are mostly missing backend data and a few edge cases, not design flaws.

#### A. Plan: gaps and risks, with the recommended resolution

1. **The cart response lacks what the cart screen needs.** `CartItemDto` has no image, no stock and no availability flag, but the plan needs image tiles, the stepper maximum, and the greyed "No longer available" row. **DONE in B1.8 (the implemented version differs from the first proposal and is the truth):** cart lines gained `imageUrl`, `stock`, `isAvailable`; the cart gained `itemCount` and a server-decided `canCheckout`; `totalAmount` counts only available lines. There is **no** `stockStatus` on cart lines and **no** `totalQuantity` (see 17.10).
2. **Dates will be wrong on the phone.** EF Core returns `datetime2` values with `Kind = Unspecified`, so `System.Text.Json` writes them **without a trailing Z**, and Dart's `DateTime.parse` then treats them as local time (Egypt would be off by 2 hours). The plan lists "UTC dates with Z", which is the correct fix. **DONE in B1.7:** value converters in `Infrastructure/Data/UtcDateTimeConverters.cs` wired by `ConfigureConventions` in `AppDbContext` (confirmed: `"createdAt": "2026-11-29T08:15:37.4575463Z"`).
3. **Double-tapping Checkout.** Two quick `POST /api/Orders` calls end as one order plus one 409 (both requests change the same product rows and the same cart rows, so the second `SaveChanges` hits a concurrency conflict). The plan's test 8 therefore passes by design, but the 409 message says "Stock changed", which is misleading. **Resolution:** reword it in Batch 2 (for example "Your cart changed while placing the order. Check your orders and try again.") and make the app treat 409 on checkout by refreshing the cart and orders.
4. **Unpaid card orders hold stock indefinitely.** Stock is deducted at order creation (pay-after-create flow). An abandoned unpaid card order keeps stock reserved until paid or cancelled. **Resolution:** add an auto-cancel after N minutes to the later list (it needs a background job), or accept it for the demo.
5. **Demo accounts cannot come from a SQL script** (they need a BCrypt hash). **Resolution:** a **development-only seeder** that runs at start-up in the Development environment and creates a demo customer and a demo admin through `IPasswordHasher` (**B1.9**). Demo passwords are not secrets but should still not be real ones.
6. **"Total sales excluding cancelled"** would count unpaid pending orders as sales. **Decision needed:** define sales as Paid, or Delivered. (Affects Batch 3 summary.)
7. **Stock on create vs update.** The plan stops `PUT /api/Products/{id}` from overwriting stock. A new product still needs an initial stock, so `POST` keeps `stock` and `PUT` does not (implemented in B1.4 with `ProductUpdateDto`). Until the Batch 3 stock endpoint exists, stock can only be changed in SQL.
8. **Pagination.** Use a stable order (Name, then Id) so pages do not repeat or skip rows, clamp `pageSize` to 1..50, return `{ items, total, page, pageSize }`. The existing Postman request `04 GET Products` and any test reading the array directly must change to `body.items`. **B1.5 is DONE; the Postman collection is not updated yet (part of B1.9).**
9. **One refresh token per user.** If the same account logs in on the phone and in Swagger/Postman, the phone is signed out at its next refresh. **Resolution:** use a dedicated demo account for the phone and separate throwaway users for Postman and Swagger.
10. **Admin routes.** Product CRUD stays at `/api/Products` (Admin only). Batch 3 adds `/api/admin/...` for lists that include hidden items, summary, order management. This split is fine but should be documented so the app calls the right one.
11. **Payment endpoint rules** (Batch 2): `POST /api/Orders/{id}/pay` must be idempotent and safe (paying twice gives 409, paying a cancelled order gives 409, only the owner can pay, card data never stored or logged). Cancel must also be race-safe (plan covers this with `RowVersion` on Orders).
12. **Product page from the cart.** A hidden product returns 404 from `GET /api/Products/{id}`. The app must show a friendly "no longer available" instead of an error screen.
13. **Order again** calls `POST /api/Cart` per item. That endpoint rejects hidden products (404) and quantities above stock (400). The app should cap each quantity at the available stock and report skipped items, as the plan says.
14. **Hosting/network:** plain `http` profile on the LAN is fine for development, but make sure `UseHttpsRedirection` does not redirect phone traffic. Static images are served from `wwwroot` over the same address.
15. **Fonts:** `google_fonts` downloads Nunito at runtime on first use. For a reliable offline demo, **bundle the Nunito font files** in the app assets and disable runtime fetching.
16. **Admin cancel and the "refund pending" wording** are still open questions in the plan (section 9).

#### B. Design system: what was verified, and issues

**Contrast, recomputed (WCAG ratios):**

| Pair | Ratio | Result |
|---|---|---|
| `#00518a` on white (and white on `#00518a`) | 8.25 | pass |
| white on `#006aa8` | 5.79 | pass |
| white on `#0083bf` (accent) | 4.20 | **below 4.5, keep accent for icons and progress, never behind white text** |
| accent `#0083bf` on white / on `#f3f3f3` | 4.20 / 3.79 | links must use primary, not accent |
| text `#1b2733` on `#f3f3f3` | 13.67 | pass |
| textSecondary `#5f6b7a` on `#f3f3f3` / white | 4.89 / 5.43 | pass |
| danger `#b3261e` on `#f3f3f3` | 5.89 | pass |
| white on badge `#ad3190` | 5.80 | pass |
| success `#1d5c3a` on `#e3f3ea` | 6.91 | pass |
| low `#8a3a2c` on `#fde6e1` | 6.46 | pass |
| muted `#5f6b7a` on `#e9ebee` | 4.54 | pass, barely |
| pending `#0b5d86` on `#e1f3fb` | 6.30 | pass |
| info `#3a4a8f` on `#e6e9f6` | 6.79 | pass |
| warn `#7a5a0b` on `#fdf1d8` | 5.69 | pass |
| accent/refunded `#7b3a76` on `#f1e4f0` | 6.31 | pass |
| placeholder `#6b7683` on white | 4.62 | pass |
| disabled button text `#6b7683` on `#dfe3e8` | 3.58 | acceptable for disabled controls |
| white on toast `#1b2733` | 15.17 | pass |

**Issues and recommendations:**
1. **The greyed (out-of-stock or hidden) card fails contrast.** At 55% opacity the name is about 3.7:1, the price about 2.9:1 and the "Out of stock" badge about 2.1:1. **Fade only the image tile and the + button, keep the name, price and badge fully opaque.** The same applies to the greyed cart row.
2. **Touch targets are below the plan's 48 rule in the visuals:** pills 36, add button 40, steppers 34 or 44. Keep the visual sizes and wrap each in a 48 by 48 tap area (`SizedBox`/`InkResponse`) in code.
3. **Inner radius rule is broken once:** the row tile uses radius 14 inside a radius 20 row with padding 10 (rule says 10). The product card image follows the rule (20 minus 8 is 12). Pick one value for the tile (10 or 12).
4. **Category pills versus category buttons:** the page shows both (pills under Components, soft icon buttons on Home). The plan uses buttons on Home. Say where pills are used (suggested: admin and orders filters).
5. **Screens missing from the page** that the plan needs: checkout, fake card, order list and detail, profile and edit, success after order, network-error state with retry, snackbar for errors, bottom sheets if used, all admin screens (dashboard, orders, product form, stock adjust, low stock, users) and the admin bottom bar, splash and app icon. Also not drawn: the cart remove control, the "Clear cart" link and the "No longer available" row. **Add them before F3b and F4**, or tell the agent to compose them strictly from existing components.
6. **Flutter translation risks for the ambient background** (the CSS is `radial-gradient(circle at X% Y%, color, transparent N%)`):
   - Centers in Flutter `Alignment` terms (x = 2 * percent / 100 - 1): top-left wash at (12%, 8%) is `Alignment(-0.76, -0.84)`, top-right at (92%, 18%) is `Alignment(0.84, -0.64)`, bottom-right at (70%, 96%) is `Alignment(0.40, 0.92)`.
   - The CSS radius is a **percentage of the distance to the farthest corner** (46%, 42%, 48%), while Flutter's `RadialGradient.radius` is a fraction of the **shortest side**. On a 360 by 800 logical-pixel phone the top-left wash reaches about 368 px, so `radius` is about 1.02. Compute it from the real size (`LayoutBuilder`) instead of hard-coding.
   - Fade to the **same RGB at zero alpha** (not `Colors.transparent`) to avoid grey fringes.
   - No blur anywhere (glass card is translucent white plus a white border only).
7. **Soft raised style:** the light shadow is white on a `#f3f3f3` background and is very subtle by design. Keep it, and do not try to strengthen it.
8. **The page's own dark-mode CSS is only for the page.** The app has no dark mode (later list).
9. **Small copy detail:** the gradient-header sample reads "Welcome / Mariam Hassan / Search medicines", but the text says that header is for the admin dashboard. In the app the admin header should show admin content (pending counts), not a medicine search.

#### C. Decisions the owner or supervisor still has to make
Whether admins may cancel orders; the exact refund wording; the definition of total sales; whether prices and catalog are public (the plan assumes yes, guests browse); delivery fee or tax (none for now, keep the total in one method); the prescription position; where the demo is hosted; final category list and brand hex values (update the page and theme files together).


---

## 17. Backend Batch 1 (images, stock status, pagination, profile, UTC dates, cart details): progress, full current code, remaining steps (B1.1 to B1.8 done, B1.9 next)

Batch 1 is the first backend batch of the Flutter plan (16.3). Goal: the API data the mobile app needs, before any screen is built.

### 17.1 Step log

| Step | What | Delivered by | Status |
|---|---|---|---|
| B1.1 | `IbnSinaBatch1.sql`: `Products.ImageUrl` (NVARCHAR(500) null), `Users.Phone` (NVARCHAR(30) null), `Users.Address` (NVARCHAR(300) null), CHECK constraints `CK_Products_Stock` (`Stock >= 0`), `CK_CartItems_Quantity` and `CK_OrderItems_Quantity` (`Quantity > 0`). Idempotent. | This assistant wrote it, another assistant reviewed it against the real scripts | **Run by the learner.** Check query 1 returned `Products.ImageUrl`, `Users.Address`, `Users.Phone`. Check query 2 returned the three constraints. |
| B1.2 | `ImageUrl` through the layers: `Product.ImageUrl`, both product DTOs, `ProductInputDto`, `ProductService` create/update/mapping. | Another assistant (guided the learner) | Built with 0 errors. `GET /api/Products` shows `"imageUrl": null` for old products. |
| B1.3 | `wwwroot/images/products/` folder, a `test.jpg`, `app.UseStaticFiles();` after `UseHttpsRedirection()`. | Another assistant | Instructions given. **The learner did not report whether `https://localhost:PORT/images/products/test.jpg` displayed.** |
| B1.4 | `StockStatus` (server-computed `InStock`/`Low`/`OutOfStock`), `InventorySettings` + `Inventory:LowStockThreshold` setting, `ProductUpdateDto` (PUT no longer overwrites stock), `ProductRepository.SaveChangesAsync` converts `DbUpdateConcurrencyException` to a 409, `Update`/`Delete` controller actions return 409, image URL validation. | This assistant | **Built with 0 errors, `GET /api/Products` works (learner, 10 Dec).** Remaining B1.4 tests were postponed by the learner. |
| (extra) | Product and Category POST/PUT/DELETE protected with `[Authorize(Roles = Roles.Admin)]`. | The learner, on their own | Reported done. **Placement confirmed 13 Dec 2026:** directly under `[HttpPost]`, `[HttpPut]`, `[HttpDelete]` in both controllers. |
| B1.5 | Pagination of `GET /api/Products`: `PagedResult<T>`, `GetActivePageAsync`, service clamps, stable order. | Other assistant | **Built, 0 errors.** Learner: "pagination is done". Detailed Swagger results not reported. |
| B1.6 | Phone and address on users, phone cleaning/validation, `PUT /api/Auth/me`, `UpdateProfileDto`, `UserDto` gains `Phone`, `Address`. | Other assistant | **Built.** Swagger results not reported. |
| B1.7 | UTC dates with a trailing `Z`: `UtcDateTimeConverters.cs` + `ConfigureConventions`. | Other assistant | **Built, 0 errors. Confirmed** (`createdAt` ends with `Z`). |
| B1.8 | Cart lines with `imageUrl`, `stock`, `isAvailable`; cart with `itemCount`, `canCheckout`, `totalAmount` of available lines only. | Other assistant | **Built, 0 errors.** Test 1 confirmed (new fields visible). Tests 2 and 3 (hidden product, low stock) not run yet. |
| B1.9 | Demo data + demo accounts + Postman update. | Other assistant | **Postman: done, green (learner).** Demo data script: **not run on purpose.** Demo accounts: not reported. See 17.11. |
| (fixes) | Review fixes #5, #3, #1 (minimal versions). | Other assistant, applied by the learner | **Applied, working.** |

### 17.2 What the learner has to do on their machine for Batch 1
1. Run `IbnSinaBatch1.sql` (17.5). Done.
2. Create `wwwroot/images/products/` inside the **IbnSina API project** and put at least one JPG (for example `test.jpg`) there.
3. Add the code in 17.4, build, run. Add `"Inventory": { "LowStockThreshold": 20 }` to `appsettings.json`.

### 17.3 Current solution file tree, and where the current full code of each file lives

```
Domain/
  Constants/   Roles.cs (14.7)  OrderStatus.cs (15.7)  StockStatus.cs (17.4)
  Entities/    Category.cs (7.4)  Product.cs (7.4, 17.4)  User.cs (14.7)  CartItem.cs (14.7)  Order.cs (15.7)  OrderItem.cs (15.7)
Application/
  DTOs/        ProductListItemDto, ProductDetailDto, ProductInputDto, ProductUpdateDto, PagedResult (7.4, 17.4, 17.10)  CategoryDto, CategoryInputDto (7.4)
               RegisterDto, LoginDto, RefreshRequestDto, UpdateRoleDto, UpdateProfileDto, UserDto, AuthResponseDto, AddToCartDto, UpdateCartItemDto, CartItemDto, CartDto (14.7, current in 17.10)
               CheckoutDto, OrderItemDto, OrderDto, OrderSummaryDto (15.7)
  Interfaces/  IProductRepository, ICategoryRepository (7.4)  IUserRepository, IPasswordHasher, ITokenService, ICartRepository (14.7)  IOrderRepository (15.7)
  Services/    ProductService (7.4, 17.4)  CategoryService (7.4)  AuthService, UserService, CartService (14.7)  OrderService (15.7)
  Settings/    InventorySettings.cs (17.4)
Infrastructure/
  Data/          AppDbContext.cs (15.7, 17.10)  UtcDateTimeConverters.cs (17.10)
  Auth/          JwtSettings, BCryptPasswordHasher, JwtTokenService (14.7)
  Repositories/  ProductRepository (7.4, 17.4)  CategoryRepository (7.4)  UserRepository, CartRepository (14.7)  OrderRepository (15.7)
IbnSina/ (API)
  Controllers/   ProductsController, CategoriesController (7.4, 17.4)  AuthController, UsersController, CartController (14.7)  OrdersController (15.7)
  Extensions/    ClaimsPrincipalExtensions.cs (14.7)
  wwwroot/images/products/   test.jpg and future product photos
  Program.cs, appsettings.json (7.4, 14.7, 17.4: all current)   User Secrets: Jwt:Key (14.6)
Database scripts: IbnSinaDatabase.sql (7.6)  IbnSinaUsersAndCart.sql (14.7)  IbnSinaOrders.sql (15.7)  IbnSinaBatch1.sql (17.5)  IbnSinaDemoData.sql (17.11, NOT run yet)
Postman: IbnSina.postman_collection.json (36 requests, 15.9 and 17.11), IbnSina.postman_environment.json (15.9)
```

### 17.4 Full current code of every file new or changed in Batch 1 (B1.1 to B1.4)

**Note (13 Dec 2026):** B1.5 later changed `ProductRepository`, `ProductService.GetAllAsync` and `ProductsController.GetAll`. The blocks below were updated to the current versions. The files changed by B1.6 to B1.8 are in **17.10**.

#### `Domain/Entities/Product.cs (changed: ImageUrl added)`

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

#### `Domain/Constants/StockStatus.cs (new)`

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

#### `Application/Settings/InventorySettings.cs (new, create a Settings folder)`

```csharp
namespace Application.Settings;

public class InventorySettings
{
    public int LowStockThreshold { get; set; } = 20;
}
```

#### `Application/DTOs/ProductListItemDto.cs (changed: ImageUrl and StockStatus at the end)`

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

#### `Application/DTOs/ProductDetailDto.cs (changed: ImageUrl and StockStatus at the end)`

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

#### `Application/DTOs/ProductInputDto.cs (changed: ImageUrl; used by POST)`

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

#### `Application/DTOs/ProductUpdateDto.cs (new; used by PUT, no Stock)`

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

#### `Application/Services/ProductService.cs (changed: full file)`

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

    public ProductService(
        IProductRepository productRepository,
        ICategoryRepository categoryRepository,
        InventorySettings inventory)
    {
        _productRepository = productRepository;
        _categoryRepository = categoryRepository;
        _inventory = inventory;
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
            Name = input.Name,
            Description = input.Description,
            Price = input.Price,
            Stock = input.Stock,
            ImageUrl = CleanImageUrl(input.ImageUrl),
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

        product.Name = input.Name;
        product.Description = input.Description;
        product.Price = input.Price;
        product.ImageUrl = CleanImageUrl(input.ImageUrl);
        product.CategoryId = category.Id;
        product.Category = category;
        // Stock is NOT changed here. It gets its own admin endpoint later.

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

    // Empty text becomes null. Otherwise it must be a path (/images/...) or a web address.
    private static string? CleanImageUrl(string? url)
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

#### `Infrastructure/Repositories/ProductRepository.cs (changed in B1.4: 409 on concurrency conflict; changed in B1.5: paged `GetActivePageAsync`; this is the current full file)`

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

#### `Controllers/ProductsController.cs (changed: Admin-only writes, ProductUpdateDto, 409 handling)`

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
    [Authorize(Roles = Roles.Admin)]   // admin only (reported by the learner, 10 Dec 2026)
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
    [Authorize(Roles = Roles.Admin)]   // admin only (reported by the learner, 10 Dec 2026)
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
    [Authorize(Roles = Roles.Admin)]   // admin only (reported by the learner, 10 Dec 2026)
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

#### `Controllers/CategoriesController.cs (changed: Admin-only writes)`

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
    [Authorize(Roles = Roles.Admin)]   // admin only (reported by the learner, 10 Dec 2026)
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
    [Authorize(Roles = Roles.Admin)]   // admin only (reported by the learner, 10 Dec 2026)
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
    [Authorize(Roles = Roles.Admin)]   // admin only (reported by the learner, 10 Dec 2026)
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

#### `appsettings.json (changed: Inventory section)`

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

#### `Program.cs (changed: Application.Settings using, InventorySettings singleton, UseStaticFiles; this is the full current file)`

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
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidIssuer = jwtSettings.Issuer,
            ValidateAudience = true,
            ValidAudience = jwtSettings.Audience,
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtSettings.Key)),
            ValidateLifetime = true,
            ClockSkew = TimeSpan.Zero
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
    app.UseSwaggerUI();
}
else
{
    app.UseHttpsRedirection();   // only outside Development, so a phone can use the plain http address
}

app.UseStaticFiles();      // serves wwwroot (product images)
app.UseAuthentication();   // who are you?   (reads the token)
app.UseAuthorization();    // what may you do? ([Authorize] checks)
app.MapControllers();

app.Run();
```

*The Admin-only attribute placement in the two controllers was **confirmed on 13 Dec 2026**: `[Authorize(Roles = Roles.Admin)]` sits directly under `[HttpPost]`, `[HttpPut]` and `[HttpDelete]`, as shown.*

**`wwwroot` layout and test:**

```
IbnSina/
  wwwroot/
    images/
      products/
        test.jpg
```

Open `https://localhost:PORT/images/products/test.jpg` in a browser (use the port from the Swagger address). A product's `imageUrl` of `/images/products/test.jpg` then points to a real file. Files outside `wwwroot` are never served.

### 17.5 Database script `IbnSinaBatch1.sql`

```sql
-- IbnSina Pharma, backend batch 1, step B1.1 (database only).
-- SAFE TO RUN MORE THAN ONCE: every change is skipped if it already exists. No data is deleted.
-- Run this BEFORE starting the updated API.

USE IbnSinaPharma;
GO

-- 1) Product image: a relative path such as /images/products/panadol-500.jpg, or a full http(s) address
IF COL_LENGTH(N'dbo.Products', N'ImageUrl') IS NULL
    ALTER TABLE dbo.Products ADD ImageUrl NVARCHAR(500) NULL;
GO

-- 2) Customer contact details (both optional)
IF COL_LENGTH(N'dbo.Users', N'Phone') IS NULL
    ALTER TABLE dbo.Users ADD Phone NVARCHAR(30) NULL;
GO
IF COL_LENGTH(N'dbo.Users', N'Address') IS NULL
    ALTER TABLE dbo.Users ADD Address NVARCHAR(300) NULL;
GO

-- 3) Safety nets: the database itself refuses impossible numbers
--    (if one of these fails, a row already breaks the rule: fix that row, then run the script again)
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_Products_Stock')
    ALTER TABLE dbo.Products ADD CONSTRAINT CK_Products_Stock CHECK (Stock >= 0);
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_CartItems_Quantity')
    ALTER TABLE dbo.CartItems ADD CONSTRAINT CK_CartItems_Quantity CHECK (Quantity > 0);
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_OrderItems_Quantity')
    ALTER TABLE dbo.OrderItems ADD CONSTRAINT CK_OrderItems_Quantity CHECK (Quantity > 0);
GO

-- Check: you should see ImageUrl, Phone, Address and three CK_ constraints
SELECT TABLE_NAME, COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS
WHERE (TABLE_NAME = N'Products' AND COLUMN_NAME = N'ImageUrl')
   OR (TABLE_NAME = N'Users' AND COLUMN_NAME IN (N'Phone', N'Address'));
SELECT name FROM sys.check_constraints WHERE name LIKE N'CK[_]%';
GO
```

### 17.6 Design choices and alternatives (Batch 1)

| Choice | Why | Alternative |
|---|---|---|
| `ImageUrl` stores a **relative path** (or a full http(s) address) | The phone builds the full address from the API address, so moving the server changes nothing in the database. | Store full URLs (breaks when the host changes). Store image bytes in SQL (slow, big). |
| Photos are **files in `wwwroot`** served by `UseStaticFiles` | One folder and one line. Simple for a demo. | Cloud/object storage or a CDN (more setup, better for production). |
| `stockStatus` is **computed on the server** with one rule (`<= 0` OutOfStock, `<= threshold` Low) and a configurable threshold (default 20) | One source of truth. The app only displays it. Threshold changeable without code. | Compute in the app (duplicated rules, can drift). Store the status in the database (can go stale). |
| `InventorySettings` as a plain class registered as a **singleton** | Application has no configuration package. Plain constructor injection is enough. | `IOptions<T>` (needs the Options package in Application). |
| `PUT /api/Products/{id}` uses `ProductUpdateDto` **without stock** | A stale edit form can no longer overwrite live stock. Stock will have its own audited endpoint (Batch 3). | One shared DTO (simpler, unsafe). |
| `POST` keeps `stock` | A new product needs an initial stock. | Create with zero stock and adjust afterwards. |
| `CleanImageUrl`: blank becomes null, must start with `/`, `http://` or `https://` | Catches typos such as `foo.jpg`. | No validation. |
| Concurrency conflict on product update/delete becomes **409** | `RowVersion` already detects it. A clean 409 is better than a generic 500. | Let it surface as 500. Last-write-wins (no token). |
| **CHECK constraints** in SQL | The database refuses negative stock and non-positive quantities even if a code path forgets. | Rely on application validation only. |
| Phone and Address columns added now, code later (B1.6) | One SQL script for all Batch 1 schema changes. Nullable columns do not break the running API. | Add columns when needed. |
| **Pagination clamps** (`page >= 1`, `pageSize` 1..50) and orders by **Name then Id** (B1.5) | Nobody can request a million rows. The tie-breaker keeps pages stable for infinite scroll. | Reject out-of-range values with 400. Order by Id only. |
| **`total` is counted before slicing** (B1.5) | The app knows when to stop loading (`page * pageSize >= total`). | Return only the page and let the app probe the next one. |
| **Phone is cleaned and validated in `AuthService.CleanPhone`** (B1.6): spaces and dashes removed, 8 to 15 digits, optional leading `+`, else 400 `Enter a valid phone number.` Empty becomes null | One clear rule for register and profile update, stored in a normal form. | Store whatever is typed. Use a phone library. |
| **Email cannot be changed** through `PUT /api/Auth/me` (B1.6) | The email is the login identity. Changing it needs verification. | Allow it with a uniqueness check. |
| **Value converters mark every `DateTime` read from SQL as UTC** (B1.7), registered once through `ConfigureConventions` | JSON then ends with `Z` and Dart's `DateTime.parse(...).toLocal()` is correct. | Convert in every DTO. Store `DateTimeOffset`. |
| **Cart `isAvailable` = product active AND stock above 0** (B1.8) | The app needs no logic to grey a row. | Send raw flags and let the app decide. |
| **Cart `totalAmount` counts available lines only** (B1.8) | Matches the design: a greyed row is not in the total. | Count everything and warn. |
| **`canCheckout` is decided by the server** (B1.8): cart not empty and every line available and `quantity <= stock` | One rule, shared by every client. | Compute in the app. |
| No `StockStatus` on cart lines and no `InventorySettings` in `CartService` (B1.8) | Cart rows only need `stock` and `isAvailable`. Less coupling. | Repeat the product labels on cart lines. |

### 17.7 Tests and results so far
- **Confirmed by the learner:** both SQL check queries returned the expected rows (B1.1). The solution builds with 0 errors after B1.2, B1.4, B1.5, B1.7 and B1.8 (B1.6 "built"). `GET /api/Products` works. Old products show `"imageUrl": null`. B1.5: "pagination is done". **B1.7: `GET /api/Auth/me` returns `"createdAt": "2026-11-29T08:15:37.4575463Z"`.** B1.8 test 1: the cart shows the new fields.
- **Not yet confirmed:** the `wwwroot` image displays in the browser; `stockStatus` values for stock 0, 12 and 400; `PUT /api/Products/1` without stock keeps the old stock; image URL validation (400 for `foo.jpg`); the Orders and Postman runs from Section 15. **Suggested tests recorded in 17.10** for B1.5 (pages, `pageSize=1000` returns 50, `page=99` empty items with the right `total`), B1.6 (phone cleaning, 400 for `abc`, clearing with `""`, 401 without a token) and B1.8 (hidden product, low stock).

### 17.8 Remaining Batch 1 steps (specs and design sketches, none implemented)

**B1.5 to B1.8: DONE (13 Dec 2026).** Their final design, results and the full current code are in **17.10**. The original sketches were replaced. B1.8 deliberately differs from the first spec (no `stockStatus`, no `totalQuantity`, no `InventorySettings` in `CartService`; it adds `itemCount`, `canCheckout`, `isAvailable`).

**B1.9 Demo data, demo accounts and the Postman update. (Delivered 14 Dec 2026 by the other assistant, see 17.11. Postman part done and green; demo data script postponed by the learner. The spec below is kept for reference.)**
- Replace the current seed data with the **plan's demo catalog**: about 25 real-brand **non-prescription** products in the 6 plan categories (no Antibiotics), realistic EGP prices, stock values that include one Low and one OutOfStock item, and product photos in `wwwroot/images/products/`. (The current database still has 7 categories including Antibiotics and 18 sample products.)
- **Demo accounts:** two ways, both acceptable. (a) **Optional** development-only seeder (runs only when `app.Environment.IsDevelopment()`, creates a demo customer and a demo admin through `IPasswordHasher` if missing). (b) Register the accounts through the API and promote the admin with SQL (`UPDATE dbo.Users SET Role = N'Admin' WHERE Email = N'...'`). Document the demo credentials in the README (not secrets, but never real passwords). Use a **dedicated** demo account for the phone (one refresh token per user).
- Update the Postman collection: `04 GET Products` and tests `05`, `06` read `body.items`; the cart tests may check `isAvailable`, `canCheckout`, `itemCount`; optionally add `PUT /api/Auth/me`. Keep it green.

**After Batch 1:** Flutter F1 and F2 (project, theme, shared widgets, onboarding, login/register, home and product page), F3a (cart), then backend Batch 2 (checkout contact fields, order status vs payment status, fake payment, cancel with stock restore, order-again support) and Batch 3 (admin: dashboard summary, order management, product stock adjust, users, low stock), then F3b, F4, F5 (see the plan in 16.3 for the full detail, contracts and acceptance tests).

### 17.9 Open questions for the learner and owner
1. Did `https://localhost:PORT/images/products/test.jpg` show the image?
2. Results of the remaining B1.4 tests (17.7).
3. ~~Which exact attribute lines did you add to the product and category controllers?~~ **Answered 13 Dec 2026:** `[Authorize(Roles = Roles.Admin)]` directly under `[HttpPost]`, `[HttpPut]` and `[HttpDelete]` in both controllers, as the file shows.
4. Owner decisions listed in 16.5 C (sales definition, admin cancel, prescription position, hosting).


### 17.10 Batch 1 update (13 December 2026): B1.5 to B1.8 are DONE

**Provenance:** these four steps were written by the **other assistant** (file `BATCH1_UPDATE_B1_5-B1_8.md`, uploaded 13 Dec 2026) and built by the learner. They are recorded here **as written**. Do not regenerate or redo them. Suggested commit message used by the learner: `Add pagination, profile update, UTC dates, cart details`.

**Results reported by the learner**

| Step | Result |
|---|---|
| B1.5 Pagination | Built with 0 errors. Learner said "pagination is done". Detailed Swagger results not reported. Postman collection not updated yet. |
| B1.6 Phone, address, `PUT /api/Auth/me` | Built. Learner moved on. Swagger results not reported. |
| B1.7 UTC dates | Built with 0 errors. **Confirmed:** `GET /api/Auth/me` returns `"createdAt": "2026-11-29T08:15:37.4575463Z"`. |
| B1.8 Cart extras | Built with 0 errors. Test 1 confirmed (cart shows the new fields). Tests 2 and 3 (hidden product, low stock) not run yet. |

**Behavior summary (the contract)**
- **B1.5 `GET /api/Products?search=&categoryId=&page=&pageSize=`** returns `{ "items": [...], "total": N, "page": 1, "pageSize": 20 }`. Defaults page 1, pageSize 20. The service clamps `page` to at least 1 and `pageSize` to 1..50. Order is **Name then Id** (stable pages). `total` is counted before slicing. **Breaking for Postman:** requests `04 GET Products`, tests `05` and `06` must read `body.items`.
- **B1.6** Phone is cleaned (spaces and dashes removed) and must be 8 to 15 digits with an optional leading `+`, otherwise 400 `Enter a valid phone number.` Empty becomes null. `PUT /api/Auth/me` takes `fullName` (required), `phone`, `address`; the **email cannot be changed** there on purpose. Register accepts an optional `phone`. `UserDto` is now `(Id, FullName, Email, Role, CreatedAt, Phone, Address)` (new values last).
- **B1.7** EF reads `datetime2` as "unspecified" time, so JSON had no `Z` and Dart would read the value as local time (Egypt is 2 hours ahead). `UtcDateTimeConverter` and `NullableUtcDateTimeConverter` (in the separate file `Infrastructure/Data/UtcDateTimeConverters.cs`) mark every date read from SQL as UTC, wired once by `ConfigureConventions` in `AppDbContext`.
- **B1.8 (replaces the earlier B1.8 spec)**:
  - A cart line is `isAvailable` when its product is **active and has stock above 0**.
  - The cart `totalAmount` counts **only available lines** (the greyed row is not in the total).
  - `itemCount` is the **total quantity of all lines** (cart tab badge).
  - `canCheckout` is true only when the cart is not empty and every line is available and its quantity is not above its stock. **The server decides it.**
  - No `StockStatus` on cart lines and no `InventorySettings` in `CartService`.
  - The cart query already includes hidden products, so they appear as unavailable rows.

**Tests recorded (suggested, mostly not yet reported)**
- B1.5: `pageSize=2` pages 1 and 2 differ and `total` stays the same; `pageSize=1000` returns `pageSize: 50`; `search` and `categoryId` change `total`; `page=99` returns empty `items` with the correct `total`.
- B1.6: register with `"010 1234 5678"` returns `01012345678`; register without phone gives `null`; `"abc"` gives 400; `PUT /api/Auth/me` updates and `GET /api/Auth/me` matches; `"phone": ""` clears it; no token gives 401.
- B1.8: hide a cart product in SQL (`UPDATE dbo.Products SET IsActive = 0 WHERE Id = X`) and check `isAvailable: false`, the total skips the row and `canCheckout: false`; set stock below the cart quantity and check `canCheckout: false` while `isAvailable` stays true. Restore the data afterwards.

**Notes for the Flutter plan (`PLAN.md`) to keep consistent**
- The cart badge uses `itemCount`. The Checkout button's enabled state uses `canCheckout`. The "No longer available" row uses `isAvailable == false`. The stepper maximum is `stock`.
- The products list is paged: stop loading when `page * pageSize >= total`.
- The profile screen and the checkout prefill use `phone` and `address` from `GET /api/Auth/me` and save with `PUT /api/Auth/me`.
- All dates arrive with a `Z`, so `DateTime.parse(...).toLocal()` is correct in Dart.
- (Postman) the collection in 15.9 was out of date until B1.9; the new version is embedded in 15.9 and was run green on 14 Dec.

**Full current code of every file changed or added by B1.5 to B1.8** (full files; the same blocks were also applied in place in 7.4, 14.7 and 15.7)

#### `Application/DTOs/PagedResult.cs (new, B1.5)`

```csharp
namespace Application.DTOs;

public record PagedResult<T>(List<T> Items, int Total, int Page, int PageSize);
```

#### `Application/Interfaces/IProductRepository.cs (changed, B1.5)`

```csharp
using Application.DTOs;
using Domain.Entities;

namespace Application.Interfaces;

public interface IProductRepository
{
    Task<PagedResult<Product>> GetActivePageAsync(string? search, int? categoryId, int page, int pageSize);
    Task<Product?> GetActiveByIdAsync(int id);
    Task AddAsync(Product product);
    Task SaveChangesAsync();
}
```

#### `Infrastructure/Repositories/ProductRepository.cs (changed, B1.5)`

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

#### `Application/Services/ProductService.cs (current full file, `GetAllAsync` changed in B1.5)`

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

    public ProductService(
        IProductRepository productRepository,
        ICategoryRepository categoryRepository,
        InventorySettings inventory)
    {
        _productRepository = productRepository;
        _categoryRepository = categoryRepository;
        _inventory = inventory;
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
            Name = input.Name,
            Description = input.Description,
            Price = input.Price,
            Stock = input.Stock,
            ImageUrl = CleanImageUrl(input.ImageUrl),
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

        product.Name = input.Name;
        product.Description = input.Description;
        product.Price = input.Price;
        product.ImageUrl = CleanImageUrl(input.ImageUrl);
        product.CategoryId = category.Id;
        product.Category = category;
        // Stock is NOT changed here. It gets its own admin endpoint later.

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

    // Empty text becomes null. Otherwise it must be a path (/images/...) or a web address.
    private static string? CleanImageUrl(string? url)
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

#### `Controllers/ProductsController.cs (current full file, `GetAll` changed in B1.5)`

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
    [Authorize(Roles = Roles.Admin)]   // admin only (reported by the learner, 10 Dec 2026)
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
    [Authorize(Roles = Roles.Admin)]   // admin only (reported by the learner, 10 Dec 2026)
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
    [Authorize(Roles = Roles.Admin)]   // admin only (reported by the learner, 10 Dec 2026)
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

#### `Domain/Entities/User.cs (changed, B1.6)`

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

#### `Application/DTOs/RegisterDto.cs (changed, B1.6)`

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

#### `Application/DTOs/UserDto.cs (changed, B1.6)`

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

#### `Application/DTOs/UpdateProfileDto.cs (new, B1.6)`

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

#### `Application/Services/AuthService.cs (current full file, B1.6)`

```csharp
using System.Text.RegularExpressions;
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

    public AuthService(
        IUserRepository userRepository,
        IPasswordHasher passwordHasher,
        ITokenService tokenService)
    {
        _userRepository = userRepository;
        _passwordHasher = passwordHasher;
        _tokenService = tokenService;
    }

    public async Task<AuthResponseDto> RegisterAsync(RegisterDto input)
    {
        string email = input.Email.Trim().ToLowerInvariant();

        if (await _userRepository.EmailExistsAsync(email))
            throw new ArgumentException("An account with this email already exists.");

        User user = new User
        {
            FullName = input.FullName.Trim(),
            Email = email,
            Phone = CleanPhone(input.Phone),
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
        user.Phone = CleanPhone(input.Phone);
        user.Address = string.IsNullOrWhiteSpace(input.Address) ? null : input.Address.Trim();

        await _userRepository.SaveChangesAsync();
        return UserDto.From(user);
    }

    // Empty becomes null. Spaces and dashes are removed. Must be 8 to 15 digits, with an optional leading +.
    private static string? CleanPhone(string? phone)
    {
        if (string.IsNullOrWhiteSpace(phone))
            return null;

        string cleaned = new string(phone.Where(c => char.IsDigit(c) || c == '+').ToArray());

        if (!Regex.IsMatch(cleaned, @"^\+?[0-9]{8,15}$"))
            throw new ArgumentException("Enter a valid phone number.");

        return cleaned;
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

#### `Controllers/AuthController.cs (current full file, `UpdateMe` added in B1.6)`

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

#### `Infrastructure/Data/UtcDateTimeConverters.cs (new, B1.7)`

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

#### `Infrastructure/Data/AppDbContext.cs (current full file, `ConfigureConventions` added in B1.7)`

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

#### `Application/DTOs/CartItemDto.cs (changed, B1.8)`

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

#### `Application/DTOs/CartDto.cs (changed, B1.8)`

```csharp
namespace Application.DTOs;

public record CartDto(List<CartItemDto> Items, decimal TotalAmount, int ItemCount, bool CanCheckout);
```

#### `Application/Services/CartService.cs (current full file, `GetCartAsync` and `ToItemDto` changed in B1.8)`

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

**What is next:** **B1.9**: demo data (6 categories, about 25 non-prescription brand products, **no Antibiotics**), demo accounts, and the Postman update for `body.items` and the new fields. The development-only seeder idea is **optional**: registering the accounts through the API and promoting the admin with SQL also works.


### 17.11 B1.9 (demo data, demo accounts, Postman) and three small review fixes (14 December 2026)

**Provenance and coordination.** B1.9 was written by the **other assistant** and delivered as `IbnSinaDemoData.sql` and an updated `IbnSina.postman_collection.json`, uploaded by the learner on 14 Dec. **This assistant did not write a competing B1.9.** It reviewed both files (below) and recorded them. The other assistant's own order of work: apply the small fixes, run the demo script, create the two demo accounts, import the environment and the collection, run the Collection Runner, report results.

**What the learner did and decided (14 Dec 2026)**
- **Postman:** imported the new collection and ran it. Reported: "everything is good" (individual test results not listed). The learner had not used Postman at all before this.
- **Demo data script: NOT run, on purpose.** The learner is wary of changing a working database ("the current one just works"). The other assistant agreed that this is fine for now: the schema is already up to date (B1.1), and the collection passes against the current data. **The database therefore still holds the old seed data** (7 categories including Antibiotics, 18 active products plus 1 hidden product, plus any test data the learner created), **not** the 25-product demo catalog.
- **Demo accounts** (`demo@ibnsina.com`, `admin@ibnsina.com`): not reported. The Postman collection registers throw-away users by itself.
- **Three small fixes** from the other assistant's review (it numbered them #5, #3, #1; **#2 and #4 were not shown to this assistant**) were applied in their **minimal** form. The code blocks in this file were patched accordingly.

**The three fixes, exactly as applied**
1. **#5, `Program.cs`:** `app.UseHttpsRedirection();` now runs only outside Development, so a phone or emulator can use the plain `http` launch profile and load images (the Flutter plan relies on this).
```csharp
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}
else
{
    app.UseHttpsRedirection();   // only outside Development, so a phone can use the plain http address
}

app.UseStaticFiles();      // serves wwwroot (product images)
```
2. **#3, `ProductRepository.GetActivePageAsync`:** **only the search trim** was applied (`string term = search.Trim();`). The other assistant first proposed a whole new file (long `skip`, early return when the page is past the end, `Include` moved after the count). The learner kept their B1.5 method and added just the trim. **Consequence:** `?page=2147483647` can overflow `(page - 1) * pageSize` and give a 500. Accepted. One-line fix if ever wanted: replace `.Skip((page - 1) * pageSize)` by computing `long skip = (long)(page - 1) * pageSize;` first and returning an empty page when `skip >= total`.
3. **#1, `CartService.UpdateAsync`:** a hidden product can no longer be edited in the cart (400, `X is no longer available. Remove it from your cart.`). Removing the line still works.

**Assistant review of the B1.9 files (this assistant, 14 Dec 2026):**
- **Postman collection:** valid JSON, schema v2.1.0, **36 requests** (20 in folder 1, 16 in folder 2), **38 scripts syntax-checked with Node, 0 errors**. Every `{{variable}}` is either in the environment file or created by a script (`page1Ids` and `productsTotal` are new and auto-created, so the old environment file still works). The scripts were read for logic: the happy path selects two **InStock** products (so the Low and OutOfStock demo rows cannot break it), `itemCount` is 4 after the quantity update, profile phone cleaning `"010-1234-5678"` becomes `01012345678`, the product write tests (401, then 403 as a normal customer) rely on the Admin protection, and paging tests check page 2 differs from page 1 and that `pageSize=1000` is capped to 50.
- **Demo data script:** parsed all 25 rows (5, 5, 4, 4, 3, 4 per category). Delete order respects the foreign keys, categories are looked up by name, apostrophes are escaped, `RowVersion` and `IsActive` take their defaults, the stock check constraint allows 0. Prices are sample prices, all products are non-prescription. **One real issue found:**

**Issue: `DBCC CHECKIDENT (..., RESEED, 0)` on a table that has never held a row makes the next identity 0, not 1.** `Orders` and `OrderItems` are probably in that state in the learner's database (checkout was never reported as tested), so after running the script the first order could get Id 0. Replace step 2 of the script (the five `DBCC CHECKIDENT` lines) with the conditional version, once for each of the five tables (`OrderItems`, `Orders`, `CartItems`, `Products`, `Categories`):

```sql
IF OBJECT_ID(N'dbo.OrderItems', N'U') IS NOT NULL
   AND EXISTS (SELECT 1 FROM sys.identity_columns
               WHERE object_id = OBJECT_ID(N'dbo.OrderItems') AND last_value IS NOT NULL)
    DBCC CHECKIDENT (N'dbo.OrderItems', RESEED, 0) WITH NO_INFOMSGS;
-- repeat for dbo.Orders, dbo.CartItems, dbo.Products, dbo.Categories
```

**Before the learner ever runs the demo script (they are nervous about it):** the script is destructive for products, categories, carts and orders but keeps users. A backup makes it safe to try:

```sql
BACKUP DATABASE IbnSinaPharma TO DISK = N'C:\Temp\IbnSinaPharma_before_demo.bak' WITH INIT;
```
(the folder must exist and be writable by the SQL Server instance; ask for the restore steps if a rollback is needed).

**Optional improvement agreed by both assistants, NOT confirmed applied:** accept Arabic and Persian digits in phone numbers by converting them to Latin digits before validation. Replace `CleanPhone` in `AuthService` and add the helper:

```csharp
private static string? CleanPhone(string? phone)
{
    if (string.IsNullOrWhiteSpace(phone))
        return null;

    // Turn Arabic digits into normal digits, then keep only digits and a +
    string cleaned = new string(phone
        .Select(ToLatinDigit)
        .Where(c => c == '+' || (c >= '0' && c <= '9'))
        .ToArray());

    if (!Regex.IsMatch(cleaned, @"^\+?[0-9]{8,15}$"))
        throw new ArgumentException("Enter a valid phone number.");

    return cleaned;
}

private static char ToLatinDigit(char c)
{
    if (c >= '\u0660' && c <= '\u0669') return (char)('0' + (c - '\u0660'));   // Arabic digits
    if (c >= '\u06F0' && c <= '\u06F9') return (char)('0' + (c - '\u06F0'));   // Persian digits
    return c;
}
```

**The demo catalog (25 products) and the image files to add**

| # | Category | Product | Price (EGP, sample) | Stock | Image file to add in `wwwroot/images/products/` |
|---|---|---|---|---|---|
| 1 | Pain Relief | Panadol 500mg, 24 tablets | 38.00 | 240 | `panadol-500mg.jpg` |
| 2 | Pain Relief | Panadol Extra, 24 tablets | 52.00 | 180 | `panadol-extra.jpg` |
| 3 | Pain Relief | Voltaren Emulgel, 50 g | 115.00 | 90 | `voltaren-emulgel-50g.jpg` |
| 4 | Pain Relief | Deep Heat Rub, 35 g | 62.00 | 70 | `deep-heat-rub-35g.jpg` |
| 5 | Pain Relief | Salonpas Pain Relief Patches, 10 patches | 85.00 | 55 | `salonpas-patches-10.jpg` |
| 6 | Vitamins and Supplements | Centrum Adults, 30 tablets | 215.00 | 18 | `centrum-adults-30.jpg` |
| 7 | Vitamins and Supplements | Redoxon Double Action, 15 effervescent tablets | 98.00 | 120 | `redoxon-double-action-15.jpg` |
| 8 | Vitamins and Supplements | Berocca Performance, 15 effervescent tablets | 130.00 | 95 | `berocca-performance-15.jpg` |
| 9 | Vitamins and Supplements | Pharmaton Vitality, 30 capsules | 245.00 | 60 | `pharmaton-vitality-30.jpg` |
| 10 | Vitamins and Supplements | Seven Seas Cod Liver Oil, 60 capsules | 140.00 | 85 | `seven-seas-cod-liver-oil-60.jpg` |
| 11 | Medical Supplies | Omron M2 Blood Pressure Monitor | 1450.00 | 14 | `omron-m2-bp-monitor.jpg` |
| 12 | Medical Supplies | Accu-Chek Instant Glucose Meter | 650.00 | 32 | `accu-chek-instant-meter.jpg` |
| 13 | Medical Supplies | Hansaplast Universal Plasters, 20 strips | 28.00 | 300 | `hansaplast-universal-20.jpg` |
| 14 | Medical Supplies | Dettol Antiseptic Liquid, 500 ml | 78.00 | 150 | `dettol-antiseptic-500ml.jpg` |
| 15 | Skin Care | Nivea Soft Cream, 200 ml | 79.00 | 130 | `nivea-soft-cream-200ml.jpg` |
| 16 | Skin Care | Nivea Sun Protect SPF 50, 200 ml | 295.00 | 45 | `nivea-sun-spf50-200ml.jpg` |
| 17 | Skin Care | Vaseline Original Petroleum Jelly, 100 ml | 42.00 | 210 | `vaseline-original-100ml.jpg` |
| 18 | Skin Care | Cetaphil Gentle Skin Cleanser, 250 ml | 235.00 | 66 | `cetaphil-gentle-cleanser-250ml.jpg` |
| 19 | Hair Care | Head & Shoulders Classic Clean, 400 ml | 105.00 | 110 | `head-and-shoulders-classic-400ml.jpg` |
| 20 | Hair Care | Pantene Pro-V Repair & Protect Conditioner, 350 ml | 98.00 | 75 | `pantene-repair-conditioner-350ml.jpg` |
| 21 | Hair Care | Sunsilk Hair Fall Solution Shampoo, 400 ml | 72.00 | 140 | `sunsilk-hairfall-shampoo-400ml.jpg` |
| 22 | Baby Care | Johnson's Baby Shampoo, 300 ml | 95.00 | 0 | `johnsons-baby-shampoo-300ml.jpg` |
| 23 | Baby Care | Pampers Premium Care Diapers Size 3, 50 pieces | 420.00 | 40 | `pampers-premium-care-size3-50.jpg` |
| 24 | Baby Care | Bepanthen Nappy Rash Ointment, 30 g | 110.00 | 88 | `bepanthen-nappy-rash-30g.jpg` |
| 25 | Baby Care | Pampers Sensitive Baby Wipes, 56 wipes | 65.00 | 160 | `pampers-sensitive-wipes-56.jpg` |

Centrum (18) and Omron M2 (14) show **Low**, Johnson's Baby Shampoo (0) shows **OutOfStock**. The photos do not exist yet: the app should show its placeholder tile when an image fails to load. Photos go into `IbnSina/wwwroot/images/products/` (about 600 by 600, under 100 KB). The six categories get Ids 1 to 6 in this order: Pain Relief, Vitamins and Supplements, Medical Supplies, Skin Care, Hair Care, Baby Care (**no Antibiotics**).

**Demo accounts (when the learner wants them):** register `demo@ibnsina.com` (the phone account) and `admin@ibnsina.com` with `POST /api/Auth/register`, then promote the admin with `UPDATE dbo.Users SET Role = N'Admin' WHERE Email = N'admin@ibnsina.com';` and log in again (the role is inside the token). Keep the phone account separate from the ones used in Swagger and Postman (one refresh token per user).

**The current Postman collection (36 requests)**
- Folder 1, happy path (run in order): 01 Register (new user each run); 02 Login (saves token); 03 Me (who am I); 03b PUT Me (update profile); 04 GET Products (page 1, saves 2 product ids); 04b GET Products ?page=1&pageSize=2; 04c GET Products ?page=2&pageSize=2; 04d GET Products ?pageSize=1000 (limited to 50); 05 GET Products ?search=Paracetamol; 06 GET Products ?categoryId=1; 07 POST Cart (item A, quantity 2); 08 POST Cart (item B, quantity 1); 09 PUT Cart (item A quantity to 3); 10 GET Cart (2 lines, new fields); 11 POST Orders (checkout); 12 GET Cart (now empty); 13 GET Product A (stock went down by 3); 14 GET Orders (my orders); 15 GET Order by id; 16 GET Orders with NO token (401).
- Folder 2, failure paths (run after folder 1): F01 Checkout with an empty cart (400); F02 Add to cart: quantity above stock (400); F03 Add to cart: quantity 0 (400); F04 Add to cart: missing product (404); F05 Cart with NO token (401); F06 Cart with a garbage token (401); F07 Login with the wrong password (401); F08 Register the same email twice (400); F09 Register a SECOND user (saves tokenB); F10 Second user reads MY order (404, not 403); F11 Second user sees none of my orders (empty list); F12 PUT Me with a bad phone (400); F13 PUT Me with NO token (401); F14 POST Products with NO token (401); F15 POST Products as a normal customer (403); F16 DELETE Product as a normal customer (403).
- New compared with the 27-request version: paging checks (04b to 04d), profile update (03b) and its failures (F12, F13), product writes without a token or as a normal customer (F14 to F16, 401 and 403), checks for the new product and cart fields and for dates ending with `Z`. The test user is "Test Customer" and registers with a phone number. The full JSON is embedded in 15.9.
- Import both files (collection and environment), select **Ibn Sina Local**, set `baseUrl` to the running API, run the folders in order. SSL verification may need to be off for the local https certificate (development only). **Reported by the learner: all good.**

**Full script `IbnSinaDemoData.sql` (as written by the other assistant, NOT yet run by the learner; apply the reseed fix above before running)**

```sql
-- IbnSina Pharma, backend batch 1, step B1.9a: demo catalog.
--
-- WARNING: this REPLACES the whole catalog. It deletes ALL products, categories,
-- carts and orders (your test data). Your user accounts are NOT touched.
-- You can run it again any time to reset the demo catalog.
--
-- Run it in the IbnSinaPharma database, after B1.1 (ImageUrl column exists).
-- Prices are SAMPLE prices for the demo, not real shop prices.
-- All products are non-prescription items.

USE IbnSinaPharma;
GO

SET NOCOUNT ON;

-- 1) Remove the old test data (children first, because of the foreign keys)
IF OBJECT_ID(N'dbo.OrderItems', N'U') IS NOT NULL DELETE FROM dbo.OrderItems;
IF OBJECT_ID(N'dbo.Orders',     N'U') IS NOT NULL DELETE FROM dbo.Orders;
DELETE FROM dbo.CartItems;
DELETE FROM dbo.Products;
DELETE FROM dbo.Categories;

-- 2) Start the numbering again from 1
IF OBJECT_ID(N'dbo.OrderItems', N'U') IS NOT NULL DBCC CHECKIDENT (N'dbo.OrderItems', RESEED, 0) WITH NO_INFOMSGS;
IF OBJECT_ID(N'dbo.Orders',     N'U') IS NOT NULL DBCC CHECKIDENT (N'dbo.Orders',     RESEED, 0) WITH NO_INFOMSGS;
DBCC CHECKIDENT (N'dbo.CartItems',  RESEED, 0) WITH NO_INFOMSGS;
DBCC CHECKIDENT (N'dbo.Products',   RESEED, 0) WITH NO_INFOMSGS;
DBCC CHECKIDENT (N'dbo.Categories', RESEED, 0) WITH NO_INFOMSGS;

-- 3) Categories (they get Ids 1 to 6 in this order)
INSERT INTO dbo.Categories (Name, Description) VALUES
    (N'Pain Relief',              N'Analgesics and anti-inflammatory products'),
    (N'Vitamins and Supplements', N'Vitamins, minerals and nutritional supplements'),
    (N'Medical Supplies',         N'Devices and consumables used in pharmacies and clinics'),
    (N'Skin Care',                N'Creams, lotions and sun protection'),
    (N'Hair Care',                N'Shampoos and conditioners'),
    (N'Baby Care',                N'Products for babies and infants');

-- 4) Products. The category is looked up by name, so the Ids above do not matter here.
--    ImageUrl is the file name to use inside wwwroot/images/products/ (the photo can be added later).
--    Stock: Centrum (18) and Omron (14) show "Low", Johnson's (0) shows "Out of stock".
INSERT INTO dbo.Products (CategoryId, Name, Description, Price, Stock, ImageUrl)
SELECT c.Id, v.Name, v.Description, v.Price, v.Stock, v.ImageUrl
FROM (VALUES
    -- Pain Relief
    (N'Pain Relief', N'Panadol 500mg, 24 tablets',
        N'Paracetamol tablets for headache, fever and mild pain. Follow the directions on the pack.',
        38.00, 240, N'/images/products/panadol-500mg.jpg'),
    (N'Pain Relief', N'Panadol Extra, 24 tablets',
        N'Paracetamol with caffeine tablets for headache and mild to moderate pain. Follow the directions on the pack.',
        52.00, 180, N'/images/products/panadol-extra.jpg'),
    (N'Pain Relief', N'Voltaren Emulgel, 50 g',
        N'Pain relief gel for muscles and joints. For use on the skin. Follow the directions on the pack.',
        115.00, 90, N'/images/products/voltaren-emulgel-50g.jpg'),
    (N'Pain Relief', N'Deep Heat Rub, 35 g',
        N'Warming rub for sore muscles. For use on the skin only.',
        62.00, 70, N'/images/products/deep-heat-rub-35g.jpg'),
    (N'Pain Relief', N'Salonpas Pain Relief Patches, 10 patches',
        N'Adhesive patches for muscle and joint aches.',
        85.00, 55, N'/images/products/salonpas-patches-10.jpg'),

    -- Vitamins and Supplements
    (N'Vitamins and Supplements', N'Centrum Adults, 30 tablets',
        N'Daily multivitamin and mineral tablets for adults.',
        215.00, 18, N'/images/products/centrum-adults-30.jpg'),
    (N'Vitamins and Supplements', N'Redoxon Double Action, 15 effervescent tablets',
        N'Vitamin C and zinc effervescent tablets.',
        98.00, 120, N'/images/products/redoxon-double-action-15.jpg'),
    (N'Vitamins and Supplements', N'Berocca Performance, 15 effervescent tablets',
        N'B vitamins, vitamin C and minerals in an effervescent tablet.',
        130.00, 95, N'/images/products/berocca-performance-15.jpg'),
    (N'Vitamins and Supplements', N'Pharmaton Vitality, 30 capsules',
        N'Multivitamin and mineral capsules with ginseng extract.',
        245.00, 60, N'/images/products/pharmaton-vitality-30.jpg'),
    (N'Vitamins and Supplements', N'Seven Seas Cod Liver Oil, 60 capsules',
        N'Cod liver oil capsules, a source of omega-3 and vitamins A and D.',
        140.00, 85, N'/images/products/seven-seas-cod-liver-oil-60.jpg'),

    -- Medical Supplies
    (N'Medical Supplies', N'Omron M2 Blood Pressure Monitor',
        N'Automatic upper-arm blood pressure monitor for home use.',
        1450.00, 14, N'/images/products/omron-m2-bp-monitor.jpg'),
    (N'Medical Supplies', N'Accu-Chek Instant Glucose Meter',
        N'Blood glucose meter for home monitoring. Test strips are sold separately.',
        650.00, 32, N'/images/products/accu-chek-instant-meter.jpg'),
    (N'Medical Supplies', N'Hansaplast Universal Plasters, 20 strips',
        N'Adhesive plasters for small cuts and grazes.',
        28.00, 300, N'/images/products/hansaplast-universal-20.jpg'),
    (N'Medical Supplies', N'Dettol Antiseptic Liquid, 500 ml',
        N'Antiseptic liquid for first aid and household cleaning. Dilute as directed on the pack.',
        78.00, 150, N'/images/products/dettol-antiseptic-500ml.jpg'),

    -- Skin Care
    (N'Skin Care', N'Nivea Soft Cream, 200 ml',
        N'Light moisturising cream for face, hands and body.',
        79.00, 130, N'/images/products/nivea-soft-cream-200ml.jpg'),
    (N'Skin Care', N'Nivea Sun Protect SPF 50, 200 ml',
        N'Water-resistant sun lotion with SPF 50.',
        295.00, 45, N'/images/products/nivea-sun-spf50-200ml.jpg'),
    (N'Skin Care', N'Vaseline Original Petroleum Jelly, 100 ml',
        N'Petroleum jelly for dry skin and lips.',
        42.00, 210, N'/images/products/vaseline-original-100ml.jpg'),
    (N'Skin Care', N'Cetaphil Gentle Skin Cleanser, 250 ml',
        N'Gentle, fragrance-free cleanser for face and body.',
        235.00, 66, N'/images/products/cetaphil-gentle-cleanser-250ml.jpg'),

    -- Hair Care
    (N'Hair Care', N'Head & Shoulders Classic Clean, 400 ml',
        N'Anti-dandruff shampoo for everyday use.',
        105.00, 110, N'/images/products/head-and-shoulders-classic-400ml.jpg'),
    (N'Hair Care', N'Pantene Pro-V Repair & Protect Conditioner, 350 ml',
        N'Conditioner for damaged hair.',
        98.00, 75, N'/images/products/pantene-repair-conditioner-350ml.jpg'),
    (N'Hair Care', N'Sunsilk Hair Fall Solution Shampoo, 400 ml',
        N'Shampoo for hair that tends to fall.',
        72.00, 140, N'/images/products/sunsilk-hairfall-shampoo-400ml.jpg'),

    -- Baby Care
    (N'Baby Care', N'Johnson''s Baby Shampoo, 300 ml',
        N'Gentle tear-free shampoo for babies.',
        95.00, 0, N'/images/products/johnsons-baby-shampoo-300ml.jpg'),
    (N'Baby Care', N'Pampers Premium Care Diapers Size 3, 50 pieces',
        N'Soft diapers for babies, size 3.',
        420.00, 40, N'/images/products/pampers-premium-care-size3-50.jpg'),
    (N'Baby Care', N'Bepanthen Nappy Rash Ointment, 30 g',
        N'Ointment for the prevention and care of nappy rash.',
        110.00, 88, N'/images/products/bepanthen-nappy-rash-30g.jpg'),
    (N'Baby Care', N'Pampers Sensitive Baby Wipes, 56 wipes',
        N'Gentle wipes for a baby''s delicate skin.',
        65.00, 160, N'/images/products/pampers-sensitive-wipes-56.jpg')
) AS v (Category, Name, Description, Price, Stock, ImageUrl)
JOIN dbo.Categories c ON c.Name = v.Category;
GO

-- Check: 6 categories, 25 products, and the three special stock levels
SELECT c.Name AS Category, COUNT(p.Id) AS Products
FROM dbo.Categories c LEFT JOIN dbo.Products p ON p.CategoryId = c.Id
GROUP BY c.Name ORDER BY MIN(c.Id);

SELECT Id, Name, Stock,
       CASE WHEN Stock <= 0 THEN 'OutOfStock' WHEN Stock <= 20 THEN 'Low' ELSE 'InStock' END AS ExpectedStatus
FROM dbo.Products WHERE Stock <= 20 ORDER BY Stock;
GO
```

**Design notes and limitations (B1.9)**
- The script **replaces the whole catalog** and wipes carts and orders. Users stay. It can be re-run to reset the demo.
- Prices are samples. Descriptions avoid medical claims (follow the directions on the pack).
- Until the script is run, the app would show the old 18-product seed (one page only, because the page size is 20), no Low/OutOfStock demo rows other than what the learner edits in SQL, and an Antibiotics category. **For Flutter F2 and later screenshots, run the script (with the backup and the reseed fix).** While developing, a small page size constant in the app (for example 6) lets infinite scroll be tested even with 18 products.
- The hidden-product cart check and the browser check of an image URL remain manual.

**What is next:** the learner decides when to run the demo data, then **Flutter F1** (project, theme from the design system, shared widgets). Batch 2 (checkout contact fields, order and payment statuses, fake payment, cancel with stock restore) comes after F3a (cart screen), see the plan in 16.3.


*End of PROJECT_CONTEXT.md*
