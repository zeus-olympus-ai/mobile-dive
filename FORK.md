# Zeus Dive — fork notes

Fork of [PallavAg/mobile-dive](https://github.com/PallavAg/mobile-dive)
(MIT, see LICENSE and NOTICE — retained unchanged). Goal: the same
on-device control machinery with Muse as the brain instead of ChatGPT
Skydive, built and signed at $0 (free Personal Team + sideloading).

## M1 changes (branch `zeusdive-m1`)

- **Removed the OpenAI/Skydive backend:** `iOS/App/PhoneSession.swift`,
  `PilotAction.swift`, `BrowserLogin.swift`, `GlideAccount.swift`, and the
  WebRTC audio device `SoloAudio.h` / `SoloAudio.m`. The WebRTC framework
  dependency and its download step go with them.
- **Added `iOS/App/SessionStub.swift`:** a compile-compatible stub with the
  exact API surface the rest of the app uses (`GlideError`, `GlideAccount`,
  `PhoneSession`, a frame-counting `SoloAudio`). It makes no network calls
  and holds no credentials; `PhoneSession.connect` always throws and
  `alive` is always false, so no session — and no input path — can start
  in this build. The real Muse session layer replaces it at M4.
  `GlideError` is carried over verbatim from upstream (generic plumbing).
- **`iOS/project-free.yml`:** the free NO_TUNNEL variant — app target only
  (no packet-tunnel extension; a Personal Team cannot sign that
  entitlement), no entitlements file, no WebRTC, own bundle ID
  `io.github.maxhalbrecht.zeusdive`, display name "Zeus Dive".
  Upstream `iOS/project.yml` remains as the FULL_TUNNEL variant.
- **`Tools/prepare-free.sh`:** upstream prepare flow minus the WebRTC
  download/symlink, staging `project-free.yml` instead.
- **`.github/workflows/build-free.yml`:** secret scan (gitleaks), newest
  Xcode selection with toolchain logging, Rust 1.95.0 + iOS target,
  XcodeGen, unsigned Release build, IPA packaging, artifact upload.

Everything below the brain seam — self-pairing, tunnel client, Rust
driver and HID input, capture, foreground/freshness safety layer — is
upstream code, untouched.
