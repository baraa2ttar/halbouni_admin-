---
name: Halbouni Admin Build
overview: Build the Halbouni Book Store Admin Dashboard from its current scaffold (~15% complete) to a fully functional Flutter Web app with Clean Architecture, Cubit state management, and Supabase backend — delivered in 7 phases.
todos:
  - id: phase-1-supabase-auth
    content: "Phase 1: Supabase RLS policies, admin role, DI wiring, Auth feature, route guards"
    status: completed
  - id: phase-2-categories
    content: "Phase 2: Categories domain/data/presentation — full CRUD with DataTable"
    status: completed
  - id: phase-3-books
    content: "Phase 3: Books domain/data/presentation — list, add, edit, delete, inline price, search"
    status: completed
  - id: phase-4-orders
    content: "Phase 4: Orders domain/data/presentation — filters, status updates, CSV export"
    status: completed
  - id: phase-5-dashboard
    content: "Phase 5: Dashboard stats, fl_chart revenue chart, recent orders table"
    status: completed
  - id: phase-6-polish
    content: "Phase 6: Shared widgets, ShellRoute refactor, tests, web QA"
    status: completed
isProject: false
---

# Halbouni Admin — Full Build Plan (Phased)

## Current State

**Done (Phase 0):** UI shell, routing, design system, Supabase init.

| Area | Status |
|------|--------|
| [main.dart](lib/main.dart) | App bootstrap, theme, ScreenUtil, Supabase init |
| [app_router.dart](lib/core/routing/app_router.dart) | 7 routes wired, no auth guards |
| [admin_shell.dart](lib/core/widgets/admin_shell.dart) + [admin_sidebar.dart](lib/core/widgets/admin_sidebar.dart) | Responsive admin layout |
| Feature views | Presentation-only placeholders |
| Domain/Data/Cubits | Not started |
| [setup_service_locator.dart](lib/core/services/setup_service_locator.dart) | Empty stub |

Full spec lives in [docs/ADMIN_DASHBOARD_PROMPT.md](docs/ADMIN_DASHBOARD_PROMPT.md).

```mermaid
flowchart TB
  subgraph done [Phase 0 - Done]
  UI[UI Shell + Routing]
  Theme[Design System]
  SupaInit[Supabase Init]
  end

  subgraph phase1 [Phase 1]
  RLS[Supabase RLS + Admin Role]
  DI[GetIt Service Locator]
  Auth[Auth Feature]
  Guards[Route Guards]
  end

  subgraph phase2 [Phase 2]
  Cats[Categories CRUD]
  end

  subgraph phase3 [Phase 3]
  Books[Books CRUD]
  end

  subgraph phase4 [Phase 4]
  Orders[Orders Management]
  end

  subgraph phase5 [Phase 5]
  Dash[Dashboard Stats + Charts]
  end

  subgraph phase6 [Phase 6]
  Polish[Polish + Tests]
  end

  done --> phase1 --> phase2 --> phase3 --> phase4 --> phase5 --> phase6
```

---

## Architecture (applies to every feature)

Each feature follows the same 3-layer pattern defined in the spec:

```
features/<feature>/
  domain/     entities, abstract repos, use cases  (pure Dart)
  data/       models (fromJson/toJson), repo impls  (Supabase)
  presentation/  Cubit + sealed states, views, widgets
```

**Conventions to follow throughout:**
- Repos return `Either<Failure, T>` via `dartz`
- Cubits use sealed states: `Initial`, `Loading`, `Loaded`, `Failure`
- DI: `registerLazySingleton` for repos, `registerFactory` for cubits
- Supabase queries use snake_case mapping in models

---

## Phase 1 — Foundation: Supabase Policies, DI, and Auth

**Goal:** Secure the app so only admin users can access any route beyond login.

### 1a. Supabase backend setup (manual, in Supabase dashboard)

Run SQL from [docs/ADMIN_DASHBOARD_PROMPT.md](docs/ADMIN_DASHBOARD_PROMPT.md) (lines 686–730):
- Create `orders` and `order_items` tables
- Enable RLS on all admin-managed tables
- Add admin policies: `auth.jwt() ->> 'role' = 'admin'`
- Create at least one admin user with `role: admin` in JWT metadata

### 1b. Wire dependency injection

Populate [setup_service_locator.dart](lib/core/services/setup_service_locator.dart):
- Register `SupabaseClient` singleton
- Register all repos (auth, books, categories, orders, dashboard)
- Register all cubits as factories

### 1c. Auth feature (full clean-arch stack)

**New files:**
```
features/auth/
  domain/entities/admin_user_entity.dart
  domain/repos/auth_repo.dart
  domain/use_cases/sign_in_use_case.dart, sign_out_use_case.dart
  data/repos/auth_repo_impl.dart
  presentation/manager/auth_cubit/auth_cubit.dart + auth_state.dart
```

**Auth flow:**
1. `signInWithPassword(email, password)` via Supabase Auth
2. Read JWT claim `role` — if not `admin`, sign out and emit failure
3. On success, navigate to `/dashboard`

**Update [auth_login_view.dart](lib/features/auth/presentation/views/auth_login_view.dart):**
- Wrap with `BlocProvider<AuthCubit>`
- Wire `TextEditingController`s for email/password
- Show loading spinner on `AuthLoading`, error snackbar on `AuthFailure`
- Replace hardcoded `context.go()` bypass

### 1d. Route guards

Update [app_router.dart](lib/core/routing/app_router.dart):
- Add `redirect` callback checking `Supabase.instance.client.auth.currentSession`
- Unauthenticated users → `/login`
- Authenticated users on `/login` → `/dashboard`
- Wire logout in [admin_sidebar.dart](lib/core/widgets/admin_sidebar.dart) to call `AuthCubit.signOut()` + `context.go(kLogin)`

**Deliverable:** Login works, non-admins rejected, protected routes enforced.

---

## Phase 2 — Categories Management

**Goal:** CRUD for categories (required before books can assign categories).

**New files:**
```
features/categories/
  domain/entities/category_entity.dart
  domain/repos/categories_repo.dart
  domain/use_cases/  fetch, add, update, delete
  data/models/category_model.dart
  data/repos/categories_repo_impl.dart
  presentation/manager/categories_cubit/
  presentation/widgets/categories_data_table.dart
```

**Supabase table:** `categories` (id, name)

**UI in [categories_view.dart](lib/features/categories/presentation/views/categories_view.dart):**
- `data_table_2` DataTable: Name column + Edit/Delete actions
- "Add Category" button → dialog with text input
- Inline edit or modal for rename
- Delete confirmation dialog; block delete if category has linked products (check via Supabase count query)

**Deliverable:** Full category CRUD from admin UI.

---

## Phase 3 — Books Management (largest feature)

**Goal:** Full book catalog CRUD with search, inline price edit, and image support.

**New files:**
```
features/books/
  domain/entities/book_entity.dart
  domain/repos/books_repo.dart
  domain/use_cases/  fetch, fetchById, add, update, delete, updatePrice
  data/models/book_model.dart
  data/repos/books_repo_impl.dart
  presentation/manager/books_cubit/admin_books_cubit.dart
  presentation/widgets/books_data_table.dart, book_form.dart
```

**Supabase tables:** `products`, `book_details`, `categories` (JOIN via `.select('*, categories(name), book_details(*)')`)

### Books List ([books_list_view.dart](lib/features/books/presentation/views/books_list_view.dart))
- `data_table_2` with columns: Cover (`cached_network_image`), Name, Category, Price, Rating, Actions
- Search bar filtering by name (client-side or Supabase `ilike`)
- Inline price edit: tap cell → `TextField` → save on Enter/blur via `UpdatePriceUseCase`
- Edit button → `/books/edit/:id`; Delete → confirmation dialog

### Add Book ([add_book_view.dart](lib/features/books/presentation/views/add_book_view.dart))
- Shared `BookForm` widget with fields: Name, Description, Price, Category dropdown (from CategoriesCubit), Is Featured toggle, Author, ISBN, Publisher, Page Count, Image URL
- Optional: `file_picker` for local image → upload to Supabase Storage → set `image_url`
- Submit → insert into `products` + `book_details`

### Edit Book ([edit_book_view.dart](lib/features/books/presentation/views/edit_book_view.dart))
- Load book by `bookId` on init
- Pre-fill `BookForm`, submit only changed fields

**Deliverable:** Complete book catalog management.

---

## Phase 4 — Orders / Payments

**Goal:** View, filter, update status, and export orders.

**New files:**
```
features/orders/
  domain/entities/order_entity.dart, order_item_entity.dart
  domain/repos/orders_repo.dart
  domain/use_cases/  fetch, updateStatus, exportCsv
  data/models/order_model.dart
  data/repos/orders_repo_impl.dart
  presentation/manager/orders_cubit/
  presentation/widgets/orders_data_table.dart, status_badge.dart
```

**Supabase tables:** `orders`, `order_items`

**UI in [orders_view.dart](lib/features/orders/presentation/views/orders_view.dart):**
- DataTable: Order ID (truncated), User ID, Total, Status badge, Date, Actions
- Status filter dropdown: pending / paid / cancelled / refunded
- Date range picker filter (`intl` for formatting)
- Click status badge → dropdown to change status
- "Export CSV" button → `csv` package → browser download via `dart:html` or `universal_html`

**Deliverable:** Order tracking and status management with CSV export.

---

## Phase 5 — Dashboard (Overview)

**Goal:** Aggregate stats, revenue chart, and recent orders — depends on books + orders being live.

**New files:**
```
features/dashboard/
  domain/entities/dashboard_stats.dart, revenue_data_point.dart
  domain/repos/dashboard_repo.dart
  domain/use_cases/fetch_dashboard_stats_use_case.dart
  data/repos/dashboard_repo_impl.dart
  presentation/manager/dashboard_cubit/
  presentation/widgets/stat_card.dart, revenue_chart.dart, recent_orders_table.dart
```

**Replace placeholders in [dashboard_view.dart](lib/features/dashboard/presentation/views/dashboard_view.dart):**

| Stat Card | Query |
|-----------|-------|
| Total Books | `COUNT(*)` on `products` |
| Total Orders | `COUNT(*)` on `orders` |
| Total Revenue | `SUM(total)` on `orders` where `status = 'paid'` |
| Pending Orders | `COUNT(*)` where `status = 'pending'` |

- **Revenue chart:** `fl_chart` bar chart — last 7 days paid revenue (group by date)
- **Recent orders:** Last 5 orders in a compact table widget

**Deliverable:** Live dashboard with real data.

---

## Phase 6 — Polish, Shared Widgets, and Testing

**Goal:** Production-ready quality.

### Shared widgets to extract
- `LoadingOverlay` / `ErrorView` / `EmptyState` in [core/widgets/](lib/core/widgets/)
- `ConfirmDialog` for delete actions
- `SearchBar` reusable widget

### Router improvements
- Consider `ShellRoute` wrapping all admin pages in `AdminShell` (removes per-view wrapping)
- Deep-link support for edit routes

### Error handling
- Global snackbar listener via `BlocListener` pattern
- Network error retry buttons on failure states

### Testing
- Fix [widget_test.dart](test/widget_test.dart) — mock Supabase init
- Unit tests for models (`fromJson`/`toJson`)
- Unit tests for use cases (mock repos)
- Widget tests for login form validation

### Web-specific
- Verify responsive layout at 1440px, 1024px, 600px breakpoints
- CSV download works in Chrome/Firefox
- `file_picker` image upload works on web

**Deliverable:** Stable, tested admin app ready for deployment.

---

## Phase Summary

| Phase | Focus | Depends On | Est. New Files |
|-------|-------|------------|----------------|
| **0** (done) | UI shell, routing, theme | — | 24 existing |
| **1** | Supabase RLS, DI, Auth, guards | Phase 0 | ~10 |
| **2** | Categories CRUD | Phase 1 | ~12 |
| **3** | Books CRUD (largest) | Phase 2 | ~18 |
| **4** | Orders + CSV export | Phase 1 | ~15 |
| **5** | Dashboard stats + charts | Phases 3 + 4 | ~12 |
| **6** | Polish + tests | All above | ~8 |

**Total estimated:** ~75 Dart files when complete (vs 24 today).

---

## Recommended Build Order Within Each Phase

For every feature, build bottom-up:

1. **Entity** → 2. **Abstract repo** → 3. **Model + repo impl** → 4. **Use cases** → 5. **Register in GetIt** → 6. **Cubit + states** → 7. **Wire view** → 8. **Feature widgets**

Phases 3 (Books) and 4 (Orders) can be parallelized after Phase 2 if working with multiple developers. Phase 5 (Dashboard) must come last since it aggregates data from books and orders.
