import { WebPlugin } from '@capacitor/core';

import type { CapacitorFirebaseRealtimePlugin, InitializeResult } from './definitions';

/**
 * On the web, use the Firebase JS SDK directly; this plugin is native-only.
 */
export class CapacitorFirebaseRealtimeWeb extends WebPlugin implements CapacitorFirebaseRealtimePlugin {
  async signOut(): Promise<void> {
    return;
  }

  async initialize(): Promise<InitializeResult> {
    return { signedIn: false };
  }

  async signInWithCustomToken(): Promise<void> {
    return;
  }

  async updateChildren(): Promise<void> {
    throw this.unimplemented('updateChildren is not implemented on web. Use the Firebase JS SDK.');
  }
}
