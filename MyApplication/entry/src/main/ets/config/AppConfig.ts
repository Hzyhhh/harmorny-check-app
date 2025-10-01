import { SupabaseService } from '../services/SupabaseService';

export class AppConfig {
  static initialize(): void {
    const supabaseUrl = AppConfig.resolveEnv('SUPABASE_URL');
    const supabaseKey = AppConfig.resolveEnv('SUPABASE_SERVICE_ROLE_KEY');
    const projectId = AppConfig.resolveEnv('SUPABASE_PROJECT_ID');

    if (supabaseUrl && supabaseKey && projectId) {
      SupabaseService.getInstance().init({
        url: supabaseUrl,
        apiKey: supabaseKey,
        projectId: projectId
      });
    } else {
      console.warn('[AppConfig] Supabase environment variables missing, running in mock mode');
    }
  }

  private static resolveEnv(key: string): string {
    const value = globalThis?.process?.env?.[key];
    return value ?? '';
  }
}
