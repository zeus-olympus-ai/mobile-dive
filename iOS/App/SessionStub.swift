// Zeus Dive M1 stub session layer.
//
// Replaces the upstream OpenAI/Skydive backend (PhoneSession.swift,
// PilotAction.swift, BrowserLogin.swift, GlideAccount.swift and the WebRTC
// audio device SoloAudio.h/.m, all removed) with a compile-compatible stub
// exposing exactly the API the rest of the app already uses. No network
// calls, no accounts, no credentials. The real Muse session layer
// (BUILD-SPEC.md section 3) lands at M4 behind this same surface.
//
// GlideError is carried over verbatim from upstream GlideAccount.swift: it
// is generic error plumbing the whole app already throws and catches.

import Foundation
import Observation

struct GlideError: LocalizedError {
    let message: String
    /// The owner's sign-in needs attention, as opposed to the connection.
    var account = false
    init(_ message: String) { self.message = message }
    static func account(_ message: String) -> Self {
        var error = Self(message)
        error.account = true
        return error
    }
    var errorDescription: String? { message }
}

/// Account placeholder. The Muse backend links through the Muse device
/// pairing flow (M4); until then there is no account to connect, and every
/// sign-in attempt fails with an explanation instead of a dead end.
@MainActor @Observable final class GlideAccount {
    private(set) var browserURL: URL?
    var signedIn: Bool { false }
    func restoreIfNeeded() {}
    func browserLogin() async throws {
        throw GlideError.account("This build has no account connection yet. The Muse link arrives in a later build.")
    }
    func logout() throws {}
}

/// Mic-frame sink replacing the WebRTC SoloAudio device. Counts frames the
/// capture layer delivers; samples themselves are discarded until the
/// Muse session layer has somewhere to send them (M5).
final class SoloAudio {
    var enabled = false
    private(set) var inputFrames = 0
    private(set) var deliveredFrames = 0
    private(set) var droppedFrames = 0
    private(set) var hasSignal = false
    private(set) var lastStatus: Int32 = 0
    private var stopped = false
    func pushPCM(_ data: Data) {
        guard enabled, !stopped else { return }
        let frames = data.count / 2
        inputFrames += frames
        deliveredFrames += frames
        hasSignal = true
    }
    func stop() {
        stopped = true
        enabled = false
    }
}

/// Session placeholder. Mirrors the public surface FlightLive drives:
/// callbacks, counters, view/fence/arm lifecycle. `alive` is always false
/// and `connect` always throws, so no session can start in this build and
/// no input path can be reached through it. The machinery below the seam
/// (pairing, tunnel, driver, capture, safety layer) is untouched.
@MainActor final class PhoneSession {
    let input = SoloAudio()
    private(set) var counters = [String:Int]()
    private(set) var errors = 0
    var onTrouble: ((String) -> Void)?
    var onConnected: (() async throws -> Void)?
    var onError: ((FlightFault?) -> Void)?
    var onAnswer: ((String) -> Void)?
    var onStep: ((SessionStep) -> Void)?
    var onFrame: (() -> Void)?
    var perform: ((Gesture) async throws -> Bool)?
    var valid: (() -> Bool)?
    var alive: Bool { false }
    func changeView(_ rev: UInt64, after time: Double) {}
    func fence() {}
    func arm() {}
    func close() { input.stop() }
    func connect(account: GlideAccount, capture: PhoneCapture) async throws {
        throw GlideError("This build cannot start a session yet. The Muse link arrives in a later build.")
    }
}
