-- supabase/migrations/002_rls_policies.sql

-- Enable RLS on ALL tables (denies all access by default)
alter table public.photographers enable row level security;
alter table public.photos enable row level security;
alter table public.photo_masters enable row level security;
alter table public.print_variants enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;

-- PHOTOGRAPHERS
-- Anyone can view public photographer profiles
create policy "Public profiles are viewable by everyone"
  on public.photographers for select
  using (true);

-- Users can only insert/update their own photographer profile
create policy "Photographers can insert own profile"
  on public.photographers for insert
  with check (auth.uid() = id);

create policy "Photographers can update own profile"
  on public.photographers for update
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- PHOTOS
-- Public visitors see published photos; photographers also see their own drafts
create policy "Published photos are viewable by everyone"
  on public.photos for select
  using (is_published = true or auth.uid() = photographer_id);

-- Only the Go backend (via service_role) or verified owner can manage photos
create policy "Photographers can update own photos"
  on public.photos for update
  using (auth.uid() = photographer_id)
  with check (auth.uid() = photographer_id);

create policy "Photographers can delete own photos"
  on public.photos for delete
  using (auth.uid() = photographer_id);

-- PHOTO MASTERS (Strictly private—never readable by public)
create policy "Photographers can view own master metadata"
  on public.photo_masters for select
  using (auth.uid() = photographer_id);

-- PRINT VARIANTS
-- Anyone can view active variants for published photos
create policy "Active variants on published photos are public"
  on public.print_variants for select
  using (
    is_active = true and exists (
      select 1 from public.photos
      where photos.id = print_variants.photo_id
        and (photos.is_published = true or photos.photographer_id = auth.uid())
    )
  );

create policy "Photographers can manage variants for own photos"
  on public.print_variants for all
  using (
    exists (
      select 1 from public.photos
      where photos.id = print_variants.photo_id
        and photos.photographer_id = auth.uid()
    )
  );

-- ORDERS & ORDER ITEMS
-- No public access to orders. Photographers can only read their own sold items.
create policy "Photographers can view their own sales"
  on public.order_items for select
  using (auth.uid() = photographer_id);