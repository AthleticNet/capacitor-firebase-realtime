package net.athletic.firebase.realtime;

import android.util.Log;
import com.getcapacitor.JSObject;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;
import com.google.firebase.FirebaseNetworkException;
import com.google.firebase.auth.FirebaseAuth;
import com.google.firebase.auth.FirebaseAuthException;
import com.google.firebase.auth.FirebaseUser;
import com.google.firebase.database.DatabaseError;
import com.google.firebase.database.FirebaseDatabase;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

@CapacitorPlugin(name = "CapacitorFirebaseRealtime")
public class CapacitorFirebaseRealtimePlugin extends Plugin {

    private static final String TAG = "AnetFirebaseRealtime";

    // setPersistenceEnabled must run once per process, before the database is first used,
    // so the database is kept across plugin instances (the plugin reloads with the activity).
    private static FirebaseDatabase fireDb = null;
    private FirebaseAuth fireAuth;

    @Override
    public void load() {
        super.load();
        if (fireDb == null) {
            fireDb = FirebaseDatabase.getInstance();
            fireDb.setPersistenceEnabled(true);
        }
        fireAuth = FirebaseAuth.getInstance();
    }

    @PluginMethod
    public void initialize(PluginCall call) {
        int signedInUserId = call.getInt("signedInUserId", 0);
        int fireUserId = getFirebaseUserId();

        if (fireUserId > 0 && fireUserId != signedInUserId) {
            Log.d(TAG, "Firebase user does not match, signing out");
            fireAuth.signOut();
        }

        JSObject ret = new JSObject();
        ret.put("signedIn", fireUserId > 0 && fireUserId == signedInUserId);
        call.resolve(ret);
    }

    @PluginMethod
    public void signInWithCustomToken(PluginCall call) {
        String token = call.getString("token");
        if (token == null || token.isEmpty()) {
            call.reject("Must provide a token", ErrorCode.INVALID_ARGUMENT);
            return;
        }

        fireAuth.signInWithCustomToken(token).addOnCompleteListener((task) -> {
            if (task.isSuccessful()) {
                call.resolve();
            } else {
                Log.w(TAG, "signInWithCustomToken failed", task.getException());
                call.reject("signInWithCustomToken failed", authErrorCode(task.getException()), task.getException());
            }
        });
    }

    @PluginMethod
    public void signOut(PluginCall call) {
        fireAuth.signOut();
        call.resolve();
    }

    @PluginMethod
    public void updateChildren(PluginCall call) {
        String path = call.getString("path");
        JSObject data = call.getObject("data");
        if (path == null) {
            call.reject("Must provide a path", ErrorCode.INVALID_ARGUMENT);
            return;
        }
        if (data == null) {
            call.reject("Must provide a data object", ErrorCode.INVALID_ARGUMENT);
            return;
        }

        Map<String, Object> update;
        try {
            update = toMap(data);
        } catch (JSONException e) {
            call.reject("Invalid data object", ErrorCode.INVALID_ARGUMENT, e);
            return;
        }

        fireDb.getReference(path).updateChildren(update, (databaseError, ref) -> {
            if (databaseError == null) {
                call.resolve();
            } else {
                Log.w(TAG, "updateChildren failed: " + databaseError.getMessage());
                call.reject(
                    "updateChildren failed: " + databaseError.getMessage(),
                    databaseErrorCode(databaseError),
                    databaseError.toException()
                );
            }
        });
    }

    /** The `code` values in `FirebaseRealtimeErrorCode` (src/definitions.ts). */
    private static final class ErrorCode {

        static final String INVALID_ARGUMENT = "INVALID_ARGUMENT";
        static final String PERMISSION_DENIED = "PERMISSION_DENIED";
        static final String UNAVAILABLE = "UNAVAILABLE";
        static final String WRITE_CANCELED = "WRITE_CANCELED";
        static final String NETWORK_ERROR = "NETWORK_ERROR";
        static final String INVALID_TOKEN = "INVALID_TOKEN";
        static final String UNKNOWN = "UNKNOWN";
    }

    private static String databaseErrorCode(DatabaseError error) {
        switch (error.getCode()) {
            case DatabaseError.PERMISSION_DENIED:
                return ErrorCode.PERMISSION_DENIED;
            case DatabaseError.UNAVAILABLE:
                return ErrorCode.UNAVAILABLE;
            case DatabaseError.WRITE_CANCELED:
                return ErrorCode.WRITE_CANCELED;
            case DatabaseError.NETWORK_ERROR:
            case DatabaseError.DISCONNECTED:
                return ErrorCode.NETWORK_ERROR;
            default:
                return ErrorCode.UNKNOWN;
        }
    }

    private static String authErrorCode(Exception error) {
        if (error instanceof FirebaseNetworkException) {
            return ErrorCode.NETWORK_ERROR;
        }
        if (error instanceof FirebaseAuthException) {
            String code = ((FirebaseAuthException) error).getErrorCode();
            if ("ERROR_INVALID_CUSTOM_TOKEN".equals(code) || "ERROR_CUSTOM_TOKEN_MISMATCH".equals(code)) {
                return ErrorCode.INVALID_TOKEN;
            }
        }
        return ErrorCode.UNKNOWN;
    }

    private int getFirebaseUserId() {
        FirebaseUser user = fireAuth.getCurrentUser();
        if (user == null) {
            return 0;
        }
        try {
            return Integer.parseInt(user.getUid());
        } catch (NumberFormatException e) {
            return 0;
        }
    }

    private static Map<String, Object> toMap(JSONObject json) throws JSONException {
        Map<String, Object> map = new HashMap<>();
        Iterator<String> keys = json.keys();
        while (keys.hasNext()) {
            String key = keys.next();
            map.put(key, toValue(json.get(key)));
        }
        return map;
    }

    private static Object toValue(Object value) throws JSONException {
        if (value == JSONObject.NULL) {
            return null; // a null value deletes the child
        }
        if (value instanceof JSONObject) {
            return toMap((JSONObject) value);
        }
        if (value instanceof JSONArray) {
            JSONArray array = (JSONArray) value;
            List<Object> list = new ArrayList<>(array.length());
            for (int i = 0; i < array.length(); i++) {
                list.add(toValue(array.get(i)));
            }
            return list;
        }
        return value;
    }
}
