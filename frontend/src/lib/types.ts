// frontend/src/lib/types.ts
export type Database = {
  public: {
    Tables: {
      photographers: {
        Row: {
          id: string;
          handle: string;
          display_name: string;
          bio: string | null;
          stripe_account_id: string | null;
          stripe_onboarding_complete: boolean;
          created_at: string;
        };
        Insert: {
          id: string;
          handle: string;
          display_name: string;
          bio?: string | null;
          stripe_account_id?: string | null;
          stripe_onboarding_complete?: boolean;
          created_at?: string;
        };
        Update: {
          id?: string;
          handle?: string;
          display_name?: string;
          bio?: string | null;
          stripe_account_id?: string | null;
          stripe_onboarding_complete?: boolean;
          created_at?: string;
        };
        Relationships: [];
      };
      photos: {
        Row: {
          id: string;
          photographer_id: string;
          title: string;
          slug: string;
          preview_url: string;
          aspect_ratio: string;
          width_px: number;
          height_px: number;
          is_published: boolean;
          created_at: string;
        };
        Insert: {
          id?: string;
          photographer_id: string;
          title: string;
          slug: string;
          preview_url: string;
          aspect_ratio: string;
          width_px: number;
          height_px: number;
          is_published?: boolean;
          created_at?: string;
        };
        Update: {
          id?: string;
          photographer_id?: string;
          title?: string;
          slug?: string;
          preview_url?: string;
          aspect_ratio?: string;
          width_px?: number;
          height_px?: number;
          is_published?: boolean;
          created_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: "photos_photographer_id_fkey";
            columns: ["photographer_id"];
            isOneToOne: false;
            referencedRelation: "photographers";
            referencedColumns: ["id"];
          },
        ];
      };
    };
    Views: Record<string, never>;
    Functions: Record<string, never>;
    Enums: Record<string, never>;
    CompositeTypes: Record<string, never>;
  };
};

export interface PresignResponse {
  upload_url: string;
  object_key: string;
}

export interface PrintVariantInput {
  size_label: string;
  fulfillment_sku: string;
  base_cost_cents: number;
  retail_price_cents: number;
}

export interface CreatePhotoRequest {
  object_key: string;
  title: string;
  variants: PrintVariantInput[];
}
