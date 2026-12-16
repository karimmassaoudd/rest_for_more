# App map

Every screen and how you get from one to another, built from `lib/router.dart` and the navigation calls in the screens. The 14-day plan is a placeholder until it's merged.

## Diagram

```mermaid
flowchart TD
    start([App opens]) --> chosen{Welcome choice made?}
    chosen -->|no| welcome
    chosen -->|yes| home
    notif([Timer notification]) -.->|tap| countdown

    subgraph onboarding [Onboarding]
        welcome["Welcome<br>/welcome"]
        language["Language<br>/onboarding/language"]
        questions["Questions<br>/onboarding/questions"]
        tutorial["Tutorial<br>/onboarding/tutorial"]
        cloud["Account offer<br>/onboarding/cloud"]
    end

    subgraph account [Account]
        signup["Create account<br>/sign-up"]
        verify["Check your email<br>/verify"]
        login["Log in<br>/log-in"]
        forgot["Forgot password<br>/forgot-password"]
        reset["New password<br>/reset-password"]
    end

    subgraph tabs [Bottom navigation]
        home["Home<br>/"]
        progress["Progress<br>/progress"]
        settings["Settings<br>/settings"]
        profile["Profile<br>/profile"]
    end

    subgraph focus [Focus]
        countdown["Timer<br>/countdown"]
        customtime["Custom time<br>/custom-time"]
        profiles["Focus profiles<br>/settings/focus-profiles"]
        detail["Profile detail<br>.../focus-profiles/detail"]
        blocked["Blocked apps<br>.../detail/blocked-apps"]
        always["Always-available apps<br>.../detail/always-available"]
    end

    subgraph routines [Routines]
        routine["Routine<br>/routine?period=morning or evening"]
        flow["Routine steps<br>no route, opened by the routine screen"]
        routinesettings["Routines<br>/settings/routines"]
        editor["Routine editor<br>/settings/routines/morning or evening"]
    end

    plan["14-day plan, coming soon<br>/programme/intake"]
    manual["Manual<br>/manual"]

    welcome -->|Get started| language
    language --> questions
    questions --> tutorial
    tutorial -->|last page| cloud
    welcome -->|Log in| login
    cloud -->|Create account| signup
    cloud -->|Not now, continue as guest| home

    signup -->|code sent| verify
    signup -->|Log in instead| login
    login -->|Create account instead| signup
    login -->|extra check| verify
    login -->|Forgot password| forgot
    forgot --> reset
    verify -->|done| home
    login -->|logged in| home
    reset -->|password changed| home

    home -->|focus profile| countdown
    countdown -->|Custom| customtime
    home -->|routine card| routine
    routine -->|start a step| flow
    home -->|14-day plan card| plan

    settings -->|Focus profiles| profiles
    profiles --> detail
    detail --> blocked
    detail --> always
    settings -->|Routines| routinesettings
    routinesettings --> editor

    profile -->|Create account, guest only| signup
    profile -->|Log in, guest only| login
    profile -->|Manual| manual
    profile -->|Log out or Delete account| welcome
    profile -->|Clear data| home
```

## How to read it

- **The Welcome check:** until the user has chosen create account, log in or continue as guest, every screen redirects to Welcome. This is checked on the phone, so it works offline.
- **Bottom navigation:** Home, Progress, Settings and Profile are tabs; each keeps its own back history. Everything else opens full screen on top.
- **A running session or routine:** Home opens the running timer straight away, and tapping the timer notification does the same. The routine card says "Continue" and opens the running step.
- **Not drawn, to keep it readable:** dialogs (permission explanations, "No apps chosen", confirmations, the restore offer after login) and error messages. They're in `use-cases.md` under "Other paths".

## Screenshots

- [ ] One screenshot per screen of the final app, in `images/` next to this file, linked here
