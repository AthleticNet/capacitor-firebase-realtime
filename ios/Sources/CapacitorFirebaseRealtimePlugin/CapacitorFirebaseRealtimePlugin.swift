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
            call.reject("Error signing out: \(error.localizedDescription)", nil, error)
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
            call.reject("Must provide a token")
            return
        }
        Auth.auth().signIn(withCustomToken: token) { _, error in
            if let error = error {
                call.reject("signInWithCustomToken failed: \(error.localizedDescription)", nil, error)
            } else {
                call.resolve()
            }
        }
    }

    @objc func updateChildren(_ call: CAPPluginCall) {
        guard let path = call.getString("path") else {
            call.reject("Must provide a path")
            return
        }
        guard let data = call.getAny("data") as? [AnyHashable: Any] else {
            call.reject("Must provide a data object")
            return
        }
        let target = path.isEmpty ? ref! : ref.child(path)
        target.updateChildValues(data) { error, _ in
            if let error = error {
                call.reject("updateChildren failed: \(error.localizedDescription)", nil, error)
            } else {
                call.resolve()
            }
        }
    }
}
