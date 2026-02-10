# A.HamOS Theming Framework Design

## Overview

A.HamOS supports multiple UX paradigms through a theming system that preserves a single underlying architecture. Themes are **interpretations** of familiar paradigms, not clones. All themes share the A.HamOS design language and identity.

---

## Architectural Principle

```
┌─────────────────────────────────────────────────────────────────────────┐
│  Theme Layer (Interpretive)                                              │
│  Hamilton | macOS-Inspired | Windows-Inspired | Ubuntu-Inspired          │
├─────────────────────────────────────────────────────────────────────────┤
│  A.HamOS Design Language (Always Present)                                │
│  Typography · Colors · Spacing · Animations · Identity                   │
├─────────────────────────────────────────────────────────────────────────┤
│  Desktop Engine (KDE Plasma or GNOME)                                    │
│  Single supported DE. No fragmentation.                                  │
└─────────────────────────────────────────────────────────────────────────┘
```

The design language layer is **mandatory**. Themes sit above it and modify layout, panels, launchers, and behavior—never the core aesthetic constants.

---

## A.HamOS Design Language (Global Constants)

All themes must inherit and respect these elements. They define A.HamOS identity.

| Element | Specification | Rationale |
|---------|---------------|-----------|
| **Typography** | Clean, readable sans-serif; structured hierarchy | Consistency across themes; professional appearance |
| **Spacing** | Structured grid; predictable padding/margins | Reduces visual noise; enforces clarity |
| **Color Palette** | Muted, authoritative; no saturated accent overload | Restraint; focus on content |
| **Animations** | Subtle, restrained; no gratuitous motion | Polish without distraction |
| **Visual Noise** | Minimized; no decorative clutter | Hamilton principle: clarity over chaos |

### What Themes May Not Override

- Core typeface recommendations
- Minimum contrast ratios (accessibility)
- Animation duration/behavior limits (motion sensitivity)
- Security-related UI (Tor indicator, permission dialogs)

---

## Theming Profiles

### 1. Hamilton (Default)

**Role**: Canonical A.HamOS look. Reference for all other themes.

| Attribute | Description |
|-----------|-------------|
| **Layout** | Neutral, balanced; standard panel placement |
| **Launcher** | Application menu consistent with DE default |
| **Window Behavior** | Standard DE behavior |
| **Identity** | Explicitly A.HamOS; no imitation of other OSes |

---

### 2. macOS-Inspired Theme

**Role**: Familiarity for macOS users; still clearly A.HamOS.

| Attribute | Description |
|-----------|-------------|
| **Layout** | Global top panel; dock-style launcher at bottom |
| **Launcher** | Dock with app icons; no macOS trademarked assets |
| **Window Behavior** | macOS-like close/minimize/maximize positioning |
| **Identity** | A.HamOS typography, colors, spacing; interpreted, not cloned |

**Constraints**: No Apple logos, SF Pro font, or other trademarked assets.

---

### 3. Windows-Inspired Theme

**Role**: Familiarity for Windows users; still clearly A.HamOS.

| Attribute | Description |
|-----------|-------------|
| **Layout** | Bottom taskbar; start-menu-style launcher |
| **Launcher** | Start menu with app list; tile/category layout |
| **Window Behavior** | Windows-style window management cues |
| **Identity** | A.HamOS icons, spacing, animations; no Windows branding |

**Constraints**: No Windows logos, Segoe UI, or other Microsoft trademarked assets.

---

### 4. Ubuntu-Inspired Theme

**Role**: Familiarity for Ubuntu/GNOME users; still clearly A.HamOS.

| Attribute | Description |
|-----------|-------------|
| **Layout** | GNOME-like workflow; Ubuntu-style layout cues |
| **Launcher** | Activities overview; application grid |
| **Window Behavior** | GNOME defaults where applicable |
| **Identity** | A.HamOS color palette and typography; Ubuntu-inspired layout only |

**Constraints**: No Ubuntu logo or Canonical branding.

---

## Theme Modification Scope

### Themes MAY Modify

| Category | Examples |
|----------|----------|
| **Panels** | Position, size, visibility |
| **Launchers** | Layout, icon set (within A.HamOS design), behavior |
| **Shortcuts** | Keybindings, gestures (where DE supports) |
| **Window Behavior** | Decorations, button placement, title bar style |
| **Icons** | Icon theme (must conform to A.HamOS style guidelines) |
| **Wallpapers** | Default backgrounds (no trademarked imagery) |

### Themes MUST NOT Modify

| Category | Rationale |
|----------|-----------|
| **Security settings** | Security is enforced; not user/theme configurable |
| **Networking rules** | Firewall, Tor mode—infrastructure, not appearance |
| **Sandboxing** | firejail, AppArmor—no theme override |
| **Core design constants** | Typography, color system, spacing—identity preserved |

---

## Theme Implementation Rules

1. **Switchable at runtime**: User can change theme without reboot; session may require restart.
2. **Scriptable**: Theme application via CLI script; reproducible.
3. **Versioned**: Each theme profile has version; changes tracked.
4. **Fully reversible**: Default (Hamilton) can always be restored; no irreversible changes.

---

## File and Script Layout

```
/config/desktop-profiles/
  hamilton/
    layout.conf
    panels.conf
    launcher.conf
  macos-inspired/
    layout.conf
    panels.conf
    launcher.conf
  windows-inspired/
    layout.conf
    panels.conf
    launcher.conf
  ubuntu-inspired/
    layout.conf
    panels.conf
    launcher.conf

/scripts/themes/
  apply-theme.sh      # Applies selected profile
  list-themes.sh      # Lists available themes
  reset-to-hamilton.sh # Restores default
```

---

## Theme Application Flow

```
User selects theme
       │
       ▼
┌──────────────────┐
│ Validate profile │  (Check files exist; no security-altering directives)
└────────┬─────────┘
         │
         ▼
┌──────────────────┐
│ Backup current   │  (Store previous state for revert)
└────────┬─────────┘
         │
         ▼
┌──────────────────┐
│ Apply configs    │  (Panels, launcher, shortcuts)
└────────┬─────────┘
         │
         ▼
┌──────────────────┐
│ Reload DE        │  (Restart plasmashell / GNOME shell as needed)
└────────┬─────────┘
         │
         ▼
┌──────────────────┐
│ Log & confirm    │  (Audit log; user notification)
└──────────────────┘
```

---

## Quality Checklist for New Themes

- [ ] All layout/panel/launcher configs validated
- [ ] No security or networking directives present
- [ ] A.HamOS design language constants respected
- [ ] No trademarked assets (logos, fonts, imagery)
- [ ] Revert path tested
- [ ] Documented in this framework

---

*Document version: 1.0 | Phase 1 | A.HamOS Theming Framework*
