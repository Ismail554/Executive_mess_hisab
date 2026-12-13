# Architecture Guide — Executive Mess Hisab (V4)

## 1. Architectural Principles

Executive Mess Hisab follows **Clean Architecture** with a **Feature-First** folder layout:

```text
UI (Pages & Widgets) → Riverpod Notifier (State) → Repository (Domain/Data) → Firestore Reads / CallableGateway (Core)
```

### Non-Negotiable Rules
1. **Strict Read/Write Split**: Clients authenticate with Firebase Auth and read scoped Firestore projections (`memberViews/{uid}`, `sharedBazarViews`, `mealOrders`, `billAllocations`, `financialSummary/current`). **All authoritative mutations** go through 2nd-gen Callable Cloud Functions (`CallableGateway`) with UUID v4 `idempotencyKey`s. Clients never write directly to journals, balances, approvals, or audit collections.
2. **Integer `poisha` Money**: Every monetary amount is stored, transmitted, and formatted as integer `poisha` (`int`), formatted with South-Asian digit grouping via `BdtMoneyFormatter`. Never use `double` for money.
3. **Meal vs. Housing Fund Isolation**: Meal and housing funds are strictly separate (`FundType.meal` vs. `FundType.housing`), with zero automatic cross-fund offsets.
4. **200-Line Discipline**: New non-generated Dart files stay under 200 lines; split large screens into focused sub-widgets.
5. **Centralized Tokens & Localization**: Colors (`AppColors`), dimensions (`AppDimensions`), motion (`AppMotion`), routes (`AppRoutes`), Firestore paths (`FirestorePaths`), callable names (`CallableFunctions`), and bilingual `en`/`bn` strings (`assets/translations/`) are centralized.
6. **Every Screen Handles All 5 States**: Loading (shimmer), Empty (`Result.empty`), Error (`Result.error` via `ErrorMapper`, never raw exceptions), Offline banner, and Success.

---

## 2. Folder Layout

```text
lib/
  main.dart                 # Minimal entry calling bootstrap(Environment.dev)
  app/
    app.dart                # ExecutiveMessHisabApp (ScreenUtilPlus + cached ThemeData + GoRouter)
    bootstrap.dart          # Env loading, Firebase init, SharedPreferences, error hooks
    config/                 # Environment enum & AppConfig
    router/                 # AppRoutes & GoRouter StatefulShellRoute (Home, Meals, Wallet, Bills, More)
    theme/                  # AppColors, AppDimensions, AppMotion, AppTheme
  core/
    constants/              # AppConstants, AppAssets, StorageKeys
    domain/                 # Canonical V4 enums (CycleStatus, FundType, SubmissionType, etc.)
    errors/                 # Sealed Failure, sealed AppException, ErrorMapper
    extensions/             # BuildContext extensions
    firebase/               # FirestorePaths, CallableFunctions, CallableGateway, EmulatorConfig
    formatting/             # BanglaNumerals, BdtMoneyFormatter, DhakaDateFormatter
    providers/              # Core Riverpod keepAlive providers
    services/               # IConnectivityService / ConnectivityService
    state/                  # ViewStatus enum
    storage/                # ILocalStorageService / LocalStorageService
    utils/                  # Sealed Result<T>, Validators, SnackbarService, AppLogger
    widgets/                # AppButton, AppCard, AppTextField, AppShimmer, AppEmptyState, AppErrorState, AppOfflineBanner, FundBadge
  features/
    splash/                 # Branded entry screen
    shell/                  # 5-tab Member NavigationBar shell
    auth/                   # MessMembership (separated operational vs resident flags) & LoginPage
    home/                   # MemberHomeSnapshot (posted vs estimated available balance, housing due)
    meals/                  # MealOrder (integer-scaled weights) & scheduleMeal callable
    wallet/                 # WalletSubmission, BazarAdvance, SharedBazarItem
    bills/                  # MemberBill (housing/utility service periods)
    more/                   # Preferences, household links, role-adaptive Manager link
    manager/                # CycleFinancialSummary (C, D, P, D - C gap, cash discrepancy) & alerts
    household/              # Notices, Duty Roster, Disputes
```

---

## 3. Common Commands

```bash
# Generate Freezed, JsonSerializable, and Riverpod code
dart run build_runner build --delete-conflicting-outputs

# Static analysis (must report zero issues)
flutter analyze

# Run unit & widget tests
flutter test
```
