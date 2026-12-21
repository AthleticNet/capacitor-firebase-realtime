import Foundation
import Capacitor
import FirebaseAuth
import FirebaseCore
import FirebaseDatabase

/**
 * Please read the Capacitor iOS Plugin Development Guide
 * here: https://capacitorjs.com/docs/plugins/ios
 */
@objc(CapacitorFirebaseRealtimePlugin)
public class CapacitorFirebaseRealtimePlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "CapacitorFirebaseRealtimePlugin"
    public let jsName = "CapacitorFirebaseRealtime"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "signOut", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "initialize", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "signInWithCustomToken", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "updateChildren", returnType: CAPPluginReturnPromise)
    ]
    private var ref: DatabaseReference!
    private static var databaseConfigured = false

    override public func load() {
        if FirebaseApp.app() == nil {
            FirebaseApp.configure()
        }
        let database = Database.database()
        if !Self.databaseConfigured {
            // Keep queued writes on disk while offline, as on Android. Firebase throws if this
            // is set after the database is first used, so set it only once per process.
            database.isPersistenceEnabled = true
            Self.databaseConfigured = true
        }
        ref = database.reference()
    }

    @objc func signOut(_ call: CAPPluginCall) {
        do {
            try Auth.auth().signOut()
            call.resolve()
        } catch {
            call.reject("Error signing out: \(error.localizedDescription)", ErrorCode.unknown, error)
        }
    }

    @objc func initialize(_ call: CAPPluginCall) {
        let signedInUserId = call.getInt("signedInUserId") ?? 0
        let firebaseUserId = Auth.auth().currentUser.flatMap { Int($0.uid) } ?? 0
        if firebaseUserId > 0 && firebaseUserId != signedInUserId {
            CAPLog.print("CapacitorFirebaseRealtime: Firebase user does not match, signing out")
            try? Auth.auth().signOut()
        }
        call.resolve(["signedIn": firebaseUserId > 0 && firebaseUserId == signedInUserId])
    }

    @objc func signInWithCustomToken(_ call: CAPPluginCall) {
        guard let token = call.getString("token"), !token.isEmpty else {
            call.reject("Must provide a token", ErrorCode.invalidArgument)
            return
        }
        Auth.auth().signIn(withCustomToken: token) { _, error in
            if let error = error {
                call.reject("signInWithCustomToken failed: \(error.localizedDescription)", Self.authErrorCode(error), error)
            } else {
                call.resolve()
            }
        }
    }

    @objc func updateChildren(_ call: CAPPluginCall) {
        guard let path = call.getString("path") else {
            call.reject("Must provide a path", ErrorCode.invalidArgument)
            return
        }
        guard let data = call.getAny("data") as? [AnyHashable: Any] else {
            call.reject("Must provide a data object", ErrorCode.invalidArgument)
            return
        }
        let target = path.isEmpty ? ref! : ref.child(path)
        target.updateChildValues(data) { error, _ in
            if let error = error {
                call.reject("updateChildren failed: \(error.localizedDescription)", Self.databaseErrorCode(error), error)
            } else {
                call.resolve()
            }
        }
    }

    /// The `code` values in `FirebaseRealtimeErrorCode` (src/definitions.ts).
    private enum ErrorCode {
        static let invalidArgument = "INVALID_ARGUMENT"
        static let permissionDenied = "PERMISSION_DENIED"
        static let unavailable = "UNAVAILABLE"
        static let writeCanceled = "WRITE_CANCELED"
        static let networkError = "NETWORK_ERROR"
        static let invalidToken = "INVALID_TOKEN"
        static let unknown = "UNKNOWN"
    }

    /// Realtime Database errors use the "com.firebase" domain with these codes only;
    /// any other server status arrives as code 9999 (FUtilities errorForStatus).
    private static func databaseErrorCode(_ error: Error) -> String {
        let nsError = error as NSError
        guard nsError.domain == "com.firebase" else { return ErrorCode.unknown }
        switch nsError.code {
        case 1: return ErrorCode.permissionDenied
        case 2: return ErrorCode.unavailable
        case 3: return ErrorCode.writeCanceled
        default: return ErrorCode.unknown
        }
    }

    private static func authErrorCode(_ error: Error) -> String {
        let nsError = error as NSError
        guard nsError.domain == "FIRAuthErrorDomain" else { return ErrorCode.unknown }
        switch AuthErrorCode(rawValue: nsError.code) {
        case .invalidCustomToken, .customTokenMismatch: return ErrorCode.invalidToken
        case .networkError: return ErrorCode.networkError
        default: return ErrorCode.unknown
        }
    }
}
