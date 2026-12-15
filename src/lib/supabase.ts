import { createClient } from '@supabase/supabase-js';

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL;
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY;

if (!supabaseUrl || !supabaseAnonKey) {
  throw new Error('Missing VITE_SUPABASE_URL or VITE_SUPABASE_ANON_KEY environment variables');
}

export const supabase = createClient(supabaseUrl, supabaseAnonKey, {
  auth: {
    persistSession: true,
    autoRefreshToken: true,
  },
});

export type Database = {
  public: {
    Tables: {
      stations: {
        Row: {
          id: string;
          name_en: string;
          name_bn: string;
          code: string;
          district: string;
          lat: number;
          lng: number;
          created_at: string;
          updated_at: string;
        };
        Insert: {
          id?: string;
          name_en: string;
          name_bn: string;
          code: string;
          district: string;
          lat: number;
          lng: number;
          created_at?: string;
          updated_at?: string;
        };
        Update: {
          id?: string;
          name_en?: string;
          name_bn?: string;
          code?: string;
          district?: string;
          lat?: number;
          lng?: number;
          updated_at?: string;
        };
      };
      trains: {
        Row: {
          id: string;
          train_no: string;
          name_en: string;
          name_bn: string;
          category: string;
          from_station_id: string;
          to_station_id: string;
          departure_time: string;
          arrival_time: string;
          duration: string;
          operating_days: string[];
          status: string;
          delay_minutes: number | null;
          created_at: string;
          updated_at: string;
        };
        Insert: {
          id?: string;
          train_no: string;
          name_en: string;
          name_bn: string;
          category: string;
          from_station_id: string;
          to_station_id: string;
          departure_time: string;
          arrival_time: string;
          duration: string;
          operating_days?: string[];
          status?: string;
          delay_minutes?: number | null;
          created_at?: string;
          updated_at?: string;
        };
        Update: {
          id?: string;
          train_no?: string;
          name_en?: string;
          name_bn?: string;
          category?: string;
          from_station_id?: string;
          to_station_id?: string;
          departure_time?: string;
          arrival_time?: string;
          duration?: string;
          operating_days?: string[];
          status?: string;
          delay_minutes?: number | null;
          updated_at?: string;
        };
      };
      train_stops: {
        Row: {
          id: string;
          train_id: string;
          station_id: string;
          sequence_order: number;
          arrival_time: string | null;
          departure_time: string | null;
          platform: string | null;
          created_at: string;
          updated_at: string;
        };
        Insert: {
          id?: string;
          train_id: string;
          station_id: string;
          sequence_order: number;
          arrival_time?: string | null;
          departure_time?: string | null;
          platform?: string | null;
          created_at?: string;
          updated_at?: string;
        };
        Update: {
          id?: string;
          train_id?: string;
          station_id?: string;
          sequence_order?: number;
          arrival_time?: string | null;
          departure_time?: string | null;
          platform?: string | null;
          updated_at?: string;
        };
      };
      live_positions: {
        Row: {
          id: string;
          train_id: string;
          lat: number;
          lng: number;
          speed_kmh: number | null;
          heading: number | null;
          confidence: string;
          source: string;
          updated_at: string;
          recorded_at: string;
        };
        Insert: {
          id?: string;
          train_id: string;
          lat: number;
          lng: number;
          speed_kmh?: number | null;
          heading?: number | null;
          confidence?: string;
          source?: string;
          updated_at?: string;
          recorded_at?: string;
        };
        Update: {
          id?: string;
          train_id?: string;
          lat?: number;
          lng?: number;
          speed_kmh?: number | null;
          heading?: number | null;
          confidence?: string;
          source?: string;
          updated_at?: string;
          recorded_at?: string;
        };
      };
      saved_journeys: {
        Row: {
          id: string;
          user_id: string;
          train_id: string | null;
          route_key: string | null;
          alert_enabled: boolean;
          created_at: string;
        };
        Insert: {
          id?: string;
          user_id: string;
          train_id?: string | null;
          route_key?: string | null;
          alert_enabled?: boolean;
          created_at?: string;
        };
        Update: {
          id?: string;
          user_id?: string;
          train_id?: string | null;
          route_key?: string | null;
          alert_enabled?: boolean;
          created_at?: string;
        };
      };
      admin_audit_log: {
        Row: {
          id: string;
          admin_id: string;
          action: string;
          table_name: string;
          record_id: string | null;
          old_values: Json | null;
          new_values: Json | null;
          created_at: string;
        };
        Insert: {
          id?: string;
          admin_id: string;
          action: string;
          table_name: string;
          record_id?: string | null;
          old_values?: Json | null;
          new_values?: Json | null;
          created_at?: string;
        };
        Update: {
          id?: string;
          admin_id?: string;
          action?: string;
          table_name?: string;
          record_id?: string | null;
          old_values?: Json | null;
          new_values?: Json | null;
          created_at?: string;
        };
      };
      profiles: {
        Row: {
          id: string;
          full_name: string | null;
          email: string | null;
          phone_number: string | null;
          avatar_url: string | null;
          preferred_language: string;
          preferred_theme: string;
          created_at: string;
          updated_at: string;
        };
        Insert: {
          id: string;
          full_name?: string | null;
          email?: string | null;
          phone_number?: string | null;
          avatar_url?: string | null;
          preferred_language?: string;
          preferred_theme?: string;
          created_at?: string;
          updated_at?: string;
        };
        Update: {
          id?: string;
          full_name?: string | null;
          email?: string | null;
          phone_number?: string | null;
          avatar_url?: string | null;
          preferred_language?: string;
          preferred_theme?: string;
          updated_at?: string;
        };
      };
    };
    Views: {
      trains_with_stops: {
        Row: {
          train_id: string;
          train_no: string;
          name_en: string;
          name_bn: string;
          category: string;
          from_station_en: string;
          to_station_en: string;
          departure_time: string;
          arrival_time: string;
          status: string;
          delay_minutes: number | null;
          next_station_en: string | null;
          eta: string | null;
          speed_kmh: number | null;
          confidence: string | null;
          source: string | null;
        };
      };
    };
    Functions: {
      track_admin_action: {
        Args: {
          p_action: string;
          p_table_name: string;
          p_record_id: string;
          p_old_values: Json;
          p_new_values: Json;
        };
        Returns: void;
      };
    };
    Enums: {
      [_ in never]: never;
    };
    CompositeTypes: {
      [_ in never]: never;
    };
  };
};

type Json = string | number | boolean | null | { [key: string]: Json | undefined } | Json[];

/* ---------- Profile helpers ---------- */
export type Profile = Database['public']['Tables']['profiles']['Row'];

export async function getProfile(userId: string): Promise<Profile | null> {
  const { data, error } = await supabase
    .from('profiles')
    .select('*')
    .eq('id', userId)
    .single();
  if (error) return null;
  return data;
}

export async function upsertProfile(userId: string, updates: Partial<Profile>): Promise<Profile | null> {
  const { data, error } = await supabase
    .from('profiles')
    .upsert({ id: userId, ...updates, updated_at: new Date().toISOString() })
    .select()
    .single();
  if (error) throw error;
  return data;
}

export async function uploadAvatar(userId: string, file: File): Promise<string | null> {
  const fileExt = file.name.split('.').pop();
  const fileName = `${userId}/${crypto.randomUUID()}.${fileExt}`;
  const { error: uploadError } = await supabase.storage
    .from('avatars')
    .upload(fileName, file, { cacheControl: '3600', upsert: false });
  if (uploadError) throw uploadError;

  const { data: urlData } = supabase.storage.from('avatars').getPublicUrl(fileName);
  return urlData.publicUrl ?? null;
}

export { supabase as default };
