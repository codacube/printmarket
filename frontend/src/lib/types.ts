// frontend/src/lib/types.ts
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
