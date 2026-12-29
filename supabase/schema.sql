create table if not exists public.cart_items (
  user_id uuid not null references auth.users (id) on delete cascade,
  asin text not null,
  title text not null,
  price text,
  photo_url text,
  quantity integer not null check (quantity > 0),
  updated_at timestamptz not null default now(),
  primary key (user_id, asin)
);

alter table public.cart_items enable row level security;

create policy "Users can read their own cart"
  on public.cart_items for select
  to authenticated
  using (auth.uid() = user_id);

create policy "Users can add items to their own cart"
  on public.cart_items for insert
  to authenticated
  with check (auth.uid() = user_id);

create policy "Users can update their own cart"
  on public.cart_items for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "Users can remove items from their own cart"
  on public.cart_items for delete
  to authenticated
  using (auth.uid() = user_id);

grant select, insert, update, delete
  on table public.cart_items
  to authenticated;
