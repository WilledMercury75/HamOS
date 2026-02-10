# A.HamOS Threat Model

## Scope

This threat model covers A.HamOS as a desktop operating system built on Ubuntu LTS. It addresses threats to user privacy, system integrity, and data confidentiality. It does not cover physical theft, supply-chain attacks on hardware, or nation-state-level adversaries as primary targets—though mitigations may partially apply.

---

## Trust Boundaries

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         TRUST BOUNDARIES                                 │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  [TRUSTED]                                                               │
│  ┌─────────────────────────────────────────────────────────────────┐    │
│  │  Base OS (Ubuntu LTS, kernel, systemd)                           │    │
│  │  Security stack (AppArmor, nftables, firejail)                   │    │
│  │  Desktop Engine (Plasma/GNOME)                                   │    │
│  │  System configuration & theme engine                             │    │
│  └─────────────────────────────────────────────────────────────────┘    │
│                              │                                           │
│  [SEMI-TRUSTED]                                                          │
│  ┌─────────────────────────────────────────────────────────────────┐    │
│  │  Flatpak applications (sandboxed by Flatpak)                     │    │
│  │  Native Linux apps (AppArmor profiles where applicable)          │    │
│  └─────────────────────────────────────────────────────────────────┘    │
│                              │                                           │
│  [UNTRUSTED]                                                             │
│  ┌─────────────────────────────────────────────────────────────────┐    │
│  │  Windows executables (Wine/Proton)                               │    │
│  │  Third-party binaries without verified provenance                │    │
│  │  Web browsers (default firejail)                                 │    │
│  │  Network-facing applications                                     │    │
│  └─────────────────────────────────────────────────────────────────┘    │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## Threat Actors

| Actor | Motivation | Capability | Relevance |
|-------|------------|------------|-----------|
| **Malware authors** | Financial gain, data theft | Medium | High—primary target for sandboxing |
| **Advertisers / trackers** | Data collection | Low–Medium | High—blocked via no telemetry, Tor mode |
| **Compromised software** | Lateral movement, persistence | Medium | High—containment via firejail, AppArmor |
| **Network attackers** | Eavesdropping, MITM | Medium | Medium—firewall, Tor mitigates |
| **Curious third parties** | OS behavior analysis | Low | Low—transparent design, no silent traffic |

---

## Assets

| Asset | Sensitivity | Location |
|-------|-------------|----------|
| User files (documents, media) | High | Home directory |
| Credentials, keys | Critical | ~/.ssh, keyrings, browser data |
| Network traffic / identity | High | All outbound connections |
| System configuration | Medium | /etc, user config dirs |
| Persistent identity (MAC, etc.) | Medium | Network interfaces |

---

## Threat Scenarios & Mitigations

### T1: Malicious Windows Executable Escapes Sandbox

**Scenario**: A Wine/Proton-run Windows app attempts to access host filesystem, spawn processes, or access raw network.

**Mitigations**:
- firejail with restricted filesystem and network namespace
- No raw sockets; no kernel drivers
- Dispatcher logs security-relevant behavior
- AppArmor profile for Wine/Proton process

**Residual Risk**: Medium—Wine has had escape bugs; defense in depth reduces impact.

---

### T2: Application Phones Home Without User Consent

**Scenario**: Installed app sends telemetry, tracking, or analytics without explicit user action.

**Mitigations**:
- No system telemetry
- nftables rules to block known telemetry endpoints (where feasible)
- Tor-enforced mode forces all traffic through Tor
- Fail-closed: unknown outbound traffic is logged and, where possible, blocked

**Residual Risk**: Low for system; Medium for third-party apps—user awareness required.

---

### T3: Browser Compromise Leads to Host Access

**Scenario**: Browser exploit used to read files, access other apps, or persist malware.

**Mitigations**:
- firejail for browsers (restricted home, no X11 shared memory where possible)
- Separate network namespace
- No elevated privileges

**Residual Risk**: Medium—browser escapes are rare but possible; sandbox limits blast radius.

---

### T4: Network Eavesdropping (MITM, ISP Observation)

**Scenario**: Attacker intercepts unencrypted or weakly protected traffic.

**Mitigations**:
- Tor-enforced mode: traffic exits via Tor exit nodes
- MAC randomization reduces link-layer correlation
- Encouragement of HTTPS; no downgrade of TLS by default

**Residual Risk**: Low in Tor mode; Medium in normal mode (standard network risk).

---

### T5: Theme or Configuration Injection

**Scenario**: Malicious theme or config modifies security settings, networking rules, or sandboxing.

**Mitigations**:
- Themes may *never* change security settings, networking rules, or sandboxing
- Theme application is scriptable and reversible
- Configuration stored in versioned, auditable locations

**Residual Risk**: Low—explicit design rule.

---

### T6: Privilege Escalation via Kernel or systemd

**Scenario**: Local or remote exploit in kernel or systemd leads to root.

**Mitigations**:
- Kernel hardening flags
- systemd hardening (PrivateTmp, NoNewPrivileges, etc.)
- AppArmor restricting system services
- Ubuntu LTS security updates

**Residual Risk**: Low–Medium—depends on upstream; A.HamOS applies hardening on top.

---

## Out-of-Scope (Acknowledged)

- Physical access attacks (e.g., cold boot, evil maid)
- Supply chain compromise of Ubuntu or upstream packages
- Social engineering (user installs malicious .deb, etc.)
- Targeted nation-state or APT-level attacks (mitigations help but are not guaranteed)

---

## Security Assumptions

1. Ubuntu LTS base receives timely security updates.
2. User does not disable security features without understanding risk.
3. Flatpak/Snap runtimes are maintained and patched.
4. Wine/Proton stack is kept current for known CVEs.
5. Tor network is sufficiently trustworthy for anonymity use case.

---

## Document Maintenance

This threat model must be revisited:
- Before each major release
- When new subsystems are added (e.g., Tor mode, Legacy Support)
- When significant vulnerabilities affect the stack

---

*Document version: 1.0 | Phase 1 | A.HamOS Threat Model*
