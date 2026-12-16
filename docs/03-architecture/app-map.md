# App map

Every screen and how you get from one to another, built from `lib/router.dart` and the navigation calls in the screens. The 14-day plan is a placeholder until it's merged. Two maps keep it readable; the routes and files are in the table below them.

## Map 1: First launch and account

```mermaid
flowchart TD
    start([App opens]) --> chosen{Welcome choice made?}
    chosen -->|no| welcome["Welcome"]
    chosen -->|yes| home(["Home tab"])
    welcome -->|Get started| language["Language"]
    language --> questions["Questions"]
    questions --> tutorial["Tutorial"]
    tutorial -->|last page| cloud["Account offer"]
    cloud -->|"Not now, continue as guest"| home
    cloud -->|Create account| signup["Create account"]
    welcome -->|Log in| login["Log in"]
    signup <-->|"switch"| login
    signup -->|code sent| verify["Check your email"]
    login -->|extra check| verify
    login -->|Forgot password| forgot["Forgot password"]
    forgot --> reset["New password"]
    verify -->|done| home
    login -->|logged in| home
    reset -->|password changed| home
```

## Map 2: The tabs and what they open

```mermaid
flowchart TB
    subgraph homeTab ["Home tab"]
        direction LR
        home["Home"] -->|focus profile| timer["Timer"]
        timer -->|Custom| custom["Custom time"]
        notif([Timer notification]) -.->|tap| timer
        home -->|routine card| routine["Routine"]
        routine -->|start a step| flow["Routine steps"]
        home -->|14-day plan card| plan["14-day plan<br>coming soon"]
    end

    subgraph progressTab ["Progress tab"]
        direction LR
        progress["Progress<br>one page, no sub-screens"]
    end

    subgraph settingsTab ["Settings tab"]
        direction LR
        settings["Settings"] -->|Focus profiles| profiles["Focus profiles"]
        profiles --> detail["Profile detail"]
        detail --> blocked["Blocked apps"]
        detail --> always["Always-available apps"]
        settings -->|Routines| routineSettings["Routines"]
        routineSettings --> editor["Routine editor<br>morning or evening"]
    end

    subgraph profileTab ["Profile tab"]
        direction LR
        profile["Profile"] -->|Manual| manual["Manual"]
        profile -->|"Create account or Log in<br>(guests only)"| accountScreens(["Account screens<br>see map 1"])
        profile -->|"Log out or<br>Delete account"| welcome(["Welcome"])
        profile -->|Clear data| backHome(["Home, empty"])
    end

    homeTab ~~~ progressTab ~~~ settingsTab ~~~ profileTab
```

## Screens, routes and files

All files are in `lib/screens/`.

| Screen                | Route                                              | File                                           |
| --------------------- | -------------------------------------------------- | ---------------------------------------------- |
| Welcome               | `/welcome`                                         | `onboarding/welcome_screen.dart`               |
| Language              | `/onboarding/language`                             | `onboarding/language_screen.dart`              |
| Questions             | `/onboarding/questions`                            | `onboarding/questions_screen.dart`             |
| Tutorial              | `/onboarding/tutorial`                             | `onboarding/tutorial_screen.dart`              |
| Account offer         | `/onboarding/cloud`                                | `onboarding/cloud_save_screen.dart`            |
| Create account        | `/sign-up`                                         | `auth/create_account_screen.dart`              |
| Check your email      | `/verify`                                          | `auth/verify_email_screen.dart`                |
| Log in                | `/log-in`                                          | `auth/log_in_screen.dart`                      |
| Forgot password       | `/forgot-password`                                 | `auth/forgot_password_screen.dart`             |
| New password          | `/reset-password`                                  | `auth/reset_password_screen.dart`              |
| Home (tab)            | `/`                                                | `home/home_screen.dart`                        |
| Progress (tab)        | `/progress`                                        | `progress/routine_history_screen.dart`         |
| Settings (tab)        | `/settings`                                        | `settings/settings_screen.dart`                |
| Profile (tab)         | `/profile`                                         | `profile/profile_screen.dart`                  |
| Timer                 | `/countdown`                                       | `focus/countdown_timer_screen.dart`            |
| Custom time           | `/custom-time`                                     | `focus/custom_time_screen.dart`                |
| Focus profiles        | `/settings/focus-profiles`                         | `focus/focus_profiles_screen.dart`             |
| Profile detail        | `/settings/focus-profiles/detail`                  | `focus/focus_profile_detail_screen.dart`       |
| Blocked apps          | `/settings/focus-profiles/detail/blocked-apps`     | `focus/edit_blocked_apps_screen.dart`          |
| Always-available apps | `/settings/focus-profiles/detail/always-available` | `focus/edit_always_available_apps_screen.dart` |
| Routine               | `/routine?period=morning` or `evening`             | `routines/routine_screen.dart`                 |
| Routine steps         | no route, opened by the routine screen             | `routines/routine_flow_screen.dart`            |
| Routines              | `/settings/routines`                               | `settings/routine_settings_screen.dart`        |
| Routine editor        | `/settings/routines/morning` or `evening`          | `routines/routine_editor_screen.dart`          |
| Manual                | `/manual`                                          | `onboarding/tutorial_screen.dart` (as manual)  |
| 14-day plan           | `/programme/intake`                                | `settings/placeholder_screen.dart`             |

## How to read it

- **The Welcome check:** until the user has chosen create account, log in or continue as guest, every screen redirects to Welcome. This is checked on the phone, so it works offline.
- **Bottom navigation:** Home, Progress, Settings and Profile are tabs; each keeps its own back history. Everything else opens full screen on top.
- **A running session or routine:** Home opens the running timer straight away, and tapping the timer notification does the same. The routine card says "Continue" and opens the running step.
- **Not drawn, to keep it readable:** dialogs (permission explanations, "No apps chosen", confirmations, the restore offer after login) and error messages. They're in `use-cases.md` under "Other paths".

## Screenshots

- [ ] One screenshot per screen of the final app, in `images/` next to this file, linked here
