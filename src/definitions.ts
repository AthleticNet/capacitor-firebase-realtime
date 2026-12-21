export interface CapacitorFirebaseRealtimePlugin {
  /**
   * Sign the native Firebase Auth user out.
   *
   * Rejects with `code` `UNKNOWN` in the rare case Firebase cannot sign out.
   */
  signOut(): Promise<void>;

  /**
   * Check the native Firebase Auth session against the signed-in Athletic.net user.
   *
   * If Firebase is signed in as a different user, it is signed out first.
   * When `signedIn` is `false`, call `signInWithCustomToken`.
   */
  initialize(options: InitializeOptions): Promise<InitializeResult>;

  /**
   * Sign in to Firebase Auth with a custom token minted by the server.
   * Replaces any Firebase user that is already signed in.
   *
   * Rejects with a `code` of `INVALID_ARGUMENT` (no token), `INVALID_TOKEN`,
   * `NETWORK_ERROR` or `UNKNOWN`.
   */
  signInWithCustomToken(options: SignInWithCustomTokenOptions): Promise<void>;

  /**
   * Update several children at `path` in one atomic write.
   *
   * Resolves once the Realtime Database has committed the write, and rejects
   * if it fails (for example, when security rules deny it). A key can be a
   * deeper relative path, and a `null` value deletes that child.
   *
   * Rejects with a `code` of `INVALID_ARGUMENT` (no path or data),
   * `PERMISSION_DENIED`, `UNAVAILABLE`, `WRITE_CANCELED`, `NETWORK_ERROR`
   * (Android only) or `UNKNOWN`. While offline, the write is queued and the
   * promise settles once it reaches the server.
   */
  updateChildren(options: UpdateChildrenOptions): Promise<void>;
}

export interface InitializeOptions {
  /**
   * The signed-in Athletic.net user ID. The Firebase Auth UID is expected to match it.
   */
  signedInUserId: number;
}

export interface InitializeResult {
  /**
   * `true` when Firebase Auth is already signed in as `signedInUserId`.
   */
  signedIn: boolean;
}

export interface SignInWithCustomTokenOptions {
  /**
   * The Firebase custom auth token.
   */
  token: string;
}

export interface UpdateChildrenOptions {
  /**
   * The database path to update, from the root, such as `/prod/user/123`.
   */
  path: string;
  /**
   * The children to set under `path`, keyed by relative path.
   *
   * The data crosses the native bridge as JSON: keys whose value is
   * `undefined` are dropped (the Firebase JS SDK throws on them instead),
   * and a `Date` arrives as an ISO 8601 string.
   */
  data: Record<string, unknown>;
}

/**
 * The `code` on an error this plugin rejects with. Read it from the caught
 * error: `if (e.code === 'PERMISSION_DENIED') { ... }`.
 *
 * - `INVALID_ARGUMENT`: a required option was missing or invalid.
 * - `PERMISSION_DENIED`: Realtime Database security rules denied the write.
 * - `UNAVAILABLE`: the Realtime Database service is unavailable.
 * - `WRITE_CANCELED`: the write was canceled, for example by signing out.
 * - `NETWORK_ERROR`: a network problem; usually worth retrying.
 * - `INVALID_TOKEN`: the custom token is invalid, expired, or for another Firebase project.
 * - `UNKNOWN`: any other Firebase error; see the message.
 */
export type FirebaseRealtimeErrorCode =
  | 'INVALID_ARGUMENT'
  | 'PERMISSION_DENIED'
  | 'UNAVAILABLE'
  | 'WRITE_CANCELED'
  | 'NETWORK_ERROR'
  | 'INVALID_TOKEN'
  | 'UNKNOWN';
