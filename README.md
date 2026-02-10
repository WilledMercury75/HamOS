# A.HamOS (Alexander Hamilton OS)

**Security-first, compatibility-driven, multi-paradigm desktop OS.**

A.HamOS is a consumer-grade desktop operating system built on Ubuntu LTS, designed to compete with Windows and macOS on usability, performance, security, and compatibility—while remaining transparent and technically honest.

---

## Identity & Naming

A.HamOS is named after Alexander Hamilton. The rationale is deliberate and documented:

> Hamilton designed foundational infrastructure, not surface-level features. He balanced legacy systems with forward-looking design. He emphasized structure, accountability, and enforcement. He valued clarity over chaos.

This philosophy maps directly to A.HamOS: **strong defaults**, **explicit rules**, **secure foundations**, **compatibility without compromise**.

**→ Full rationale:** [docs/identity/naming-rationale.md](docs/identity/naming-rationale.md)

---

## Vision

- **Run Windows software** without inheriting Windows insecurity  
- **Offer macOS-level polish** without vendor lock-in  
- **Support familiar UX paradigms** (Hamilton, macOS-inspired, Windows-inspired, Ubuntu-inspired) without fragmenting the system  
- **Treat privacy as infrastructure**, not a feature  

---

## Core Pillars

1. **Security Is Enforced** — No silent outbound traffic, no telemetry, mandatory sandboxing, fail-closed behavior  
2. **Compatibility Without Trust** — Windows apps are guests; compatibility layers are isolated  
3. **Familiar UX, Unified Identity** — Multiple paradigms, single architecture, consistent A.HamOS identity  

---

## Documentation

| Document | Path |
|----------|------|
| Architecture overview | [docs/architecture/overview.md](docs/architecture/overview.md) |
| Threat model | [docs/threat-model/threat-model.md](docs/threat-model/threat-model.md) |
| Identity & naming rationale | [docs/identity/naming-rationale.md](docs/identity/naming-rationale.md) |
| Theming framework | [docs/ux-themes/theming-framework.md](docs/ux-themes/theming-framework.md) |

---

## Development Phases

| Phase | Status | Focus |
|-------|--------|-------|
| 1 | **Current** | Architecture, threat model, identity, theming design |
| 2 | Pending | Base ISO, branding, installer defaults |
| 3 | Pending | Security baseline |
| 4 | Pending | Windows compatibility subsystem |
| 5 | Pending | Tor-enforced networking |
| 6 | Pending | Theming implementation |

---

## Repository Structure

```
/docs          Architecture, security, UX, identity, threat model
/scripts       ISO, hardening, themes, compatibility
/config        AppArmor, firejail, nftables, desktop profiles
/assets        Branding, icons, themes
```

---

*A.HamOS — Structured. Accountable. Enforceable.*
