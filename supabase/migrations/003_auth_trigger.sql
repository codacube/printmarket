-- supabase/migrations/003_auth_trigger.sql

create or replace function public.handle_new_photographer()
returns trigger
language plpgsql
security definer set search_path = ''
as $$
begin
  insert into public.photographers (id, handle, display_name)
  values (
    new.id,
    'user_' || substr(replace(new.id::text, '-', ''), 1, 10),
    coalesce(new.raw_user_meta_data->>'display_name', split_part(new.email, '@', 1))
  );
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_photographer();