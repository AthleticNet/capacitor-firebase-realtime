# capacitor-firebase-realtime

Capacitor Firebase Realtime plugin

## Install

```bash
npm install @athletic/capacitor-firebase-realtime
npx cap sync
```

## iOS

Both Swift Package Manager and CocoaPods are supported.

- **Swift Package Manager** (default for Capacitor 6+ apps): `npx cap sync ios` adds the
  `AthleticCapacitorFirebaseRealtime` package to your app's `CapApp-SPM` package automatically.
  Depends on `firebase-ios-sdk` 11.6 through 13.x.
- **CocoaPods**: `npx cap sync ios` adds the `AthleticCapacitorFirebaseRealtime` pod to your
  Podfile. It depends on the `FirebaseAuth` and `FirebaseDatabase` pods and is built as a static
  framework.

Your app must include its own `GoogleService-Info.plist`; the plugin calls
`FirebaseApp.configure()` on load if no default Firebase app exists yet.

## API

<docgen-index>

* [`signOut()`](#signout)
* [`initialize(...)`](#initialize)
* [`signInWithCustomToken(...)`](#signinwithcustomtoken)
* [`updateChildren(...)`](#updatechildren)
* [Interfaces](#interfaces)
* [Type Aliases](#type-aliases)

</docgen-index>

<docgen-api>
<!--Update the source file JSDoc comments and rerun docgen to update the docs below-->

### signOut()

```typescript
signOut() => Promise<void>
```

Sign the native Firebase Auth user out.

Rejects with `code` `UNKNOWN` in the rare case Firebase cannot sign out.

--------------------


### initialize(...)

```typescript
initialize(options: InitializeOptions) => Promise<InitializeResult>
```

Check the native Firebase Auth session against the signed-in Athletic.net user.

If Firebase is signed in as a different user, it is signed out first.
When `signedIn` is `false`, call `signInWithCustomToken`.

| Param         | Type                                                            |
| ------------- | --------------------------------------------------------------- |
| **`options`** | <code><a href="#initializeoptions">InitializeOptions</a></code> |

**Returns:** <code>Promise&lt;<a href="#initializeresult">InitializeResult</a>&gt;</code>

--------------------


### signInWithCustomToken(...)

```typescript
signInWithCustomToken(options: SignInWithCustomTokenOptions) => Promise<void>
```

Sign in to Firebase Auth with a custom token minted by the server.
Replaces any Firebase user that is already signed in.

Rejects with a `code` of `INVALID_ARGUMENT` (no token), `INVALID_TOKEN`,
`NETWORK_ERROR` or `UNKNOWN`.

| Param         | Type                                                                                  |
| ------------- | ------------------------------------------------------------------------------------- |
| **`options`** | <code><a href="#signinwithcustomtokenoptions">SignInWithCustomTokenOptions</a></code> |

--------------------


### updateChildren(...)

```typescript
updateChildren(options: UpdateChildrenOptions) => Promise<void>
```

Update several children at `path` in one atomic write.

Resolves once the Realtime Database has committed the write, and rejects
if it fails (for example, when security rules deny it). A key can be a
deeper relative path, and a `null` value deletes that child.

Rejects with a `code` of `INVALID_ARGUMENT` (no path or data),
`PERMISSION_DENIED`, `UNAVAILABLE`, `WRITE_CANCELED`, `NETWORK_ERROR`
(Android only) or `UNKNOWN`. While offline, the write is queued and the
promise settles once it reaches the server.

| Param         | Type                                                                    |
| ------------- | ----------------------------------------------------------------------- |
| **`options`** | <code><a href="#updatechildrenoptions">UpdateChildrenOptions</a></code> |

--------------------


### Interfaces


#### InitializeResult

| Prop           | Type                 | Description                                                         |
| -------------- | -------------------- | ------------------------------------------------------------------- |
| **`signedIn`** | <code>boolean</code> | `true` when Firebase Auth is already signed in as `signedInUserId`. |


#### InitializeOptions

| Prop                 | Type                | Description                                                                        |
| -------------------- | ------------------- | ---------------------------------------------------------------------------------- |
| **`signedInUserId`** | <code>number</code> | The signed-in Athletic.net user ID. The Firebase Auth UID is expected to match it. |


#### SignInWithCustomTokenOptions

| Prop        | Type                | Description                     |
| ----------- | ------------------- | ------------------------------- |
| **`token`** | <code>string</code> | The Firebase custom auth token. |


#### UpdateChildrenOptions

| Prop       | Type                                                             | Description                                                                                                                                                                                                                                 |
| ---------- | ---------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **`path`** | <code>string</code>                                              | The database path to update, from the root, such as `/prod/user/123`.                                                                                                                                                                       |
| **`data`** | <code><a href="#record">Record</a>&lt;string, unknown&gt;</code> | The children to set under `path`, keyed by relative path. The data crosses the native bridge as JSON: keys whose value is `undefined` are dropped (the Firebase JS SDK throws on them instead), and a `Date` arrives as an ISO 8601 string. |


### Type Aliases


#### Record

Construct a type with a set of properties K of type T

<code>{ [P in K]: T; }</code>

</docgen-api>
