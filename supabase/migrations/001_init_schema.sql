-- supabase/migrations/001_init_schema.sql

-- 1. Photographers (1-to-1 with auth.users)
create table public.photographers (
  id uuid primary key references auth.users(id) on delete cascade,
  handle text unique not null check (handle ~ '^[a-z0-9_-]{3,30}$'),
  display_name text not null,
  bio text,
  stripe_account_id text,
  stripe_onboarding_complete boolean not null default false,
  created_at timestamptz not null default now()
);

-- 2. Public Photo Metadata (safe for storefront queries)
create table public.photos (
  id uuid primary key default gen_random_uuid(),
  photographer_id uuid not null references public.photographers(id) on delete cascade,
  title text not null,
  slug text not null,
  preview_url text not null,         -- Watermarked WebP on public R2 CDN
  aspect_ratio text not null,        -- e.g., '2:3', '4:5', '1:1'
  width_px int not null,
  height_px int not null,
  is_published boolean not null default false,
  created_at timestamptz not null default now(),
  unique (photographer_id, slug)
);

-- 3. Private Master File Keys (locked down so buyers cannot access unwatermarked files)
create table public.photo_masters (
  photo_id uuid primary key references public.photos(id) on delete cascade,
  photographer_id uuid not null references public.photographers(id) on delete cascade,
  r2_object_key text not null,       -- Private R2 bucket key
  file_size_bytes bigint not null
);

-- 4. Print Sizes & Pricing
create table public.print_variants (
  id uuid primary key default gen_random_uuid(),
  photo_id uuid not null references public.photos(id) on delete cascade,
  size_label text not null,          -- e.g., '12x18 in'
  fulfillment_sku text not null,     -- Prodigi/Gelato SKU
  base_cost_cents int not null check (base_cost_cents > 0),
  retail_price_cents int not null check (retail_price_cents >= base_cost_cents),
  is_active boolean not null default true
);

-- 5. Orders (written only by your Go backend via service_role after Stripe payment)
create table public.orders (
  id uuid primary key default gen_random_uuid(),
  stripe_session_id text unique not null,
  buyer_email text not null,
  status text not null default 'paid', -- paid | submitted_to_lab | shipped | failed
  fulfillment_order_id text,
  total_cents int not null,
  created_at timestamptz not null default now()
);

create table public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  variant_id uuid not null references public.print_variants(id),
  photographer_id uuid not null references public.photographers(id),
  quantity int not null check (quantity > 0),
  unit_price_cents int not null,
  photographer_payout_cents int not null
);

-- Indexes for fast storefront lookups
create index idx_photos_published on public.photos(is_published, created_at desc);
create index idx_photos_photographer on public.photos(photographer_id);
create index idx_variants_photo on public.print_variants(photo_id);