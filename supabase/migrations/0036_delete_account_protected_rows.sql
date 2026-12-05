-- Allow deleting a user. The protected store and favorites category stay
-- protected while the account exists, and are removed with the account.
-- Run once in the Supabase SQL editor.

create or replace function public.prevent_protected_store_delete()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  fallback uuid;
begin
  if not exists (select 1 from public.accounts where id = old.account_id) then
    return old;
  end if;
  if old.protected then
    raise exception 'default store cannot be deleted';
  end if;
  select store.id
  into fallback
  from public.stores as store
  where store.account_id = old.account_id
    and store.protected = true
  order by store.sort_order
  limit 1;
  if fallback is null then
    raise exception 'default store is missing';
  end if;
  update public.categories
  set store_id = fallback
  where store_id = old.id;
  return old;
end;
$$;

create or replace function public.prevent_protected_recipe_category_delete()
returns trigger
language plpgsql
security invoker
set search_path = public
as $$
begin
  if old.protected and exists (select 1 from public.accounts where id = old.account_id) then
    raise exception 'favorites category cannot be deleted';
  end if;
  return old;
end;
$$;
