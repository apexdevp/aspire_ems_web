# Company Registration — Flutter Web

Single-page company / institution onboarding screen that hits
`POST /api/v1/companies/register` on your existing .NET API.

## What's in this drop

| File | Purpose |
|---|---|
| `lib/features/company/presentation/pages/company_register_page.dart` | The screen — multi-section form, responsive (horizontal stepper on web, vertical on mobile). |
| `lib/models/user_model.dart` (`RegisterRequest`) | **Replaced** with one that matches `RegisterCompanyRequestDto` exactly (camelCase, all 23 fields). |
| `lib/blocs/auth/auth_bloc.dart` | **Patched** `_onRegisterCompany` to read the API envelope `{ success, data: { companyCode, … } }` instead of the old flat snake_case shape. |
| `lib/main.dart` | `/register` route now points to `CompanyRegisterPage`. |
| `lib/screens/auth/login_screen.dart` | Minimal stub (the existing main.dart imported a non-existent file). |
| `lib/screens/auth/forgot_password_screen.dart` | Same — minimal stub wiring to existing AuthBloc events. |
| `lib/screens/dashboard/dashboard_screen.dart` | Minimal stub with quick links to every feature page. |
| `web/index.html`, `web/manifest.json` | Flutter Web platform scaffold. |

## Run as Flutter Web

```bash
cd flutter_app

# One-time: ensure web is enabled on your machine
flutter config --enable-web

# One-time: add web platform if it wasn't already
flutter create --platforms=web .   # creates favicons + icons under web/

flutter pub get
flutter run -d chrome             # open in browser
```

Then visit `http://localhost:<port>/#/register`.

> The `lib/config/app_config.dart` `baseUrl` defaults to
> `http://localhost:5001/api/v1`. Browsers can hit that directly when the
> .NET API is running on the same machine — no `10.0.2.2` rewrite needed
> (that's only for Android emulators).

## CORS heads-up

When testing from Flutter Web, the browser will send a preflight
`OPTIONS` request. Make sure the .NET API allows your dev origin
(default Flutter Web port is random — check the terminal output):

```csharp
// Program.cs
builder.Services.AddCors(o => o.AddPolicy("AspireERP_CORS", p =>
  p.WithOrigins(
    "http://localhost:8080", "http://localhost:3000",
    "http://localhost:5500", "http://localhost:60000",   // Flutter Web
    "http://localhost:60001", "http://localhost:60002")
   .AllowAnyMethod().AllowAnyHeader()));
```

To pin Flutter Web to a known port:

```bash
flutter run -d chrome --web-port 60000
```

## Flow

1. Open `/register` (or use the "Register your institution" button on
   the login stub).
2. Walk through 5 sections: Institution → Contact → Address & tax →
   Admin account → Review.
3. Hit **Register** — the form POSTs to `/api/v1/companies/register`.
4. On success, a credentials card shows the assigned `companyCode`
   plus a "Go to sign in" button.
5. Sign in with the admin email + password you just chose.

## Field map

The form maps directly to `RegisterCompanyRequestDto`:

| Form field | DTO property | Notes |
|---|---|---|
| Institution name | `companyName` | required, 2-150 chars |
| Legal name | `legalName` | optional |
| Tenant type | `tenantType` | SAAS / WHITE_LABEL / ENTERPRISE |
| Subdomain | `domain` | required, lowercase + digits + hyphen |
| Custom domain | `customDomain` | optional |
| Contact person/email/mobile | `contactPerson` / `contactEmail` / `contactMobile` | all required |
| Address line / city / state / country / postal code | `addressLine` / `city` / … | all optional |
| GST / PAN | `gstNumber` / `panNumber` | client-side regex validates format |
| Admin username | `adminUsername` | required, min 3 |
| Admin email / first name / last name / mobile | `adminEmail` / `adminFirstName` / `adminLastName` / `adminMobile` | email + first name required |
| Password / Confirm | `password` | min 8 chars, client confirms match |
