# A.HamOS Architecture Overview

## Purpose

This document defines the system architecture for A.HamOS (Alexander Hamilton OS)—a security-first, compatibility-driven desktop operating system built on Ubuntu LTS. All architectural decisions are documented, defensible, and oriented toward the project's core pillars: security enforcement, compatibility without trust, and unified identity.

---

## Textual Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────────────────────┐
│                              USER SPACE (Sandboxed)                                   │
├─────────────────────────────────────────────────────────────────────────────────────┤
│                                                                                       │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────┐ │
│  │   Hamilton       │  │   macOS-Inspired │  │  Windows-Inspired │  │ Ubuntu-Insp. │ │
│  │   (Default)      │  │   Theme          │  │   Theme          │  │   Theme      │ │
│  │   Theme          │  │                  │  │                  │  │              │ │
│  └────────┬─────────┘  └────────┬─────────┘  └────────┬─────────┘  └──────┬───────┘ │
│           │                     │                     │                    │         │
│           └─────────────────────┴─────────────────────┴────────────────────┘         │
│                                        │                                              │
│                           ┌────────────▼────────────┐                                 │
│                           │   A.HamOS Design Layer  │                                 │
│                           │   (Typography, Colors,  │                                 │
│                           │   Spacing, Animations)  │                                 │
│                           └────────────┬────────────┘                                 │
│                                        │                                              │
│  ┌─────────────────────────────────────▼──────────────────────────────────────────┐  │
│  │                    Desktop Engine (KDE Plasma or GNOME)                         │  │
│  │                    Single supported DE. No fragmentation.                       │  │
│  └─────────────────────────────────────┬──────────────────────────────────────────┘  │
│                                        │                                              │
│  ┌─────────────────────┐  ┌────────────▼────────────┐  ┌──────────────────────────┐  │
│  │   Flatpak Apps      │  │   Legacy Support Layer  │  │   Native Linux Apps      │  │
│  │   (Preferred)       │  │   (Wine/Proton/DXVK)    │  │                          │  │
│  └──────────┬──────────┘  └────────────┬────────────┘  └────────────┬─────────────┘  │
│             │                          │                            │                │
│             │              ┌───────────▼───────────┐                 │                │
│             │              │   firejail Sandbox    │                 │                │
│             │              │   Network Namespace   │                 │                │
│             │              │   Restricted FS       │                 │                │
│             │              └───────────┬───────────┘                 │                │
│             │                          │                            │                │
└─────────────┼──────────────────────────┼────────────────────────────┼────────────────┘
              │                          │                            │
┌─────────────▼──────────────────────────▼────────────────────────────▼────────────────┐
│                           SECURITY ENFORCEMENT LAYER                                  │
├──────────────────────────────────────────────────────────────────────────────────────┤
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────────────────┐  │
│  │   AppArmor   │  │   firejail   │  │  nftables    │  │  systemd hardening       │  │
│  │  (enforcing) │  │   profiles   │  │  firewall    │  │  MAC randomization       │  │
│  └──────────────┘  └──────────────┘  └──────────────┘  └──────────────────────────┘  │
└──────────────────────────────────────────────────────────────────────────────────────┘
              │
┌─────────────▼─────────────────────────────────────────────────────────────────────────┐
│                           TOR & NETWORKING LAYER                                       │
├──────────────────────────────────────────────────────────────────────────────────────┤
│  Normal Mode: Hardened firewall, no telemetry, no silent outbound traffic             │
│  Tor-Enforced Mode: Transparent Tor routing, DNS leak prevention, clock skew mgmt     │
│  No application may bypass Tor in Tor mode.                                           │
└──────────────────────────────────────────────────────────────────────────────────────┘
              │
┌─────────────▼─────────────────────────────────────────────────────────────────────────┐
│                           LINUX KERNEL                                                 │
│  Ubuntu LTS base. Hardening flags. No unpatched known vulnerabilities.                │
└──────────────────────────────────────────────────────────────────────────────────────┘
```

---

## Architectural Principles

| Principle | Implementation |
|-----------|----------------|
| **Single DE** | One desktop engine (KDE Plasma preferred). No remix fragmentation. |
| **Layered Theming** | Design layer always present; themes interpret, never replace identity. |
| **Fail-Closed** | Security defaults deny; allow only with explicit justification. |
| **Isolation** | Windows apps and untrusted binaries run in firejail. |
| **No Trust by Default** | Compatibility layers are guests; unsafe behavior is blocked. |

---

## Component Summary

| Component | Responsibility |
|-----------|----------------|
| **Base System** | Ubuntu LTS 24.04; custom ISO, GRUB branding, os-release |
| **Desktop Engine** | KDE Plasma or GNOME—single supported choice |
| **Theming** | Hamilton (default), macOS-inspired, Windows-inspired, Ubuntu-inspired |
| **Package Model** | Flatpak preferred; Snaps only with justification |
| **Security** | AppArmor, firejail, nftables, systemd hardening |
| **Legacy Support** | Wine/Proton stack, sandboxed, dispatcher-selected |
| **Networking** | Normal or Tor-enforced; explicit UI indicator |

---

## Tradeoffs (Explicit)

- **Single DE**: Less flexibility; stronger consistency and maintainability.
- **Firejail for browsers**: Some breakage possible; acceptable for security posture.
- **Tor-enforced mode**: Latency and compatibility tradeoffs; user choice.
- **Flatpak preference**: Slight overhead; isolation and reproducibility win.

---

## Phase Dependencies

```
Phase 1 (Current) ──► Phase 2 ──► Phase 3 ──► Phase 4 ──► Phase 5 ──► Phase 6
   Architecture         ISO         Security    Windows      Tor         Theming
   Threat Model       Branding     Baseline   Compatibility  Network     Implementation
   Identity           Installer
   Theming Design
```

---

*Document version: 1.0 | Phase 1 | A.HamOS Architecture*
