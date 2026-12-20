export interface CapacitorFirebaseRealtimePlugin {
  /**
   * Sign the native Firebase Auth user out.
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
   */
  signInWithCustomToken(options: SignInWithCustomTokenOptions): Promise<void>;

  /**
   * Update several children at `path` in one atomic write.
   *
   * Resolves once the Realtime Database has committed the write, and rejects
   * if it fails (for example, when security rules deny it). A key can be a
   * deeper relative path, and a `null` value deletes that child.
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
   */
  data: Record<string, unknown>;
}
