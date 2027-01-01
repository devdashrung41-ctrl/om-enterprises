-- OM ENTERPRISES production database foundation
-- Run in Supabase SQL Editor after creating a project.
-- IMPORTANT: Admin is controlled only by app_metadata.role, never user-editable user_metadata.
create extension if not exists pgcrypto;
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text,
 phone text,
 created_at timestamptz not null default now()
);
create table if not exists public.categories (
 id uuid primary key default gen_random_uuid(),
 name text not null unique,
 sort_order int not null default 0,
 active boolean not null default true
);
create table if not exists public.products (
 id uuid primary key default gen_random_uuid(),
 slug text not null unique,
 name text not null,
 category_id uuid references public.categories(id),
 description text not null default '',
 sku text unique,
 make text,
 model text,
 specifications jsonb not null default '{}'::jsonb,
 image_urls text[] not null default '{}',
 price numeric(12,2),
 price_on_request boolean not null default true,
 stock_qty integer not null default 0 check(stock_qty>=0),
 low_stock_threshold integer not null default 5,
 published boolean not null default false,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create table if not exists public.customer_enquiries (
 id uuid primary key default gen_random_uuid(),
 user_id uuid references auth.users(id) on delete set null,
 customer_name text not null,
 email text,
 phone text not null,
 organisation text,
 message text not null default '',
 status text not null default 'new' check(status in ('new','reviewing','quoted','closed')),
 created_at timestamptz not null default now()
);
create table if not exists public.enquiry_items (
 id uuid primary key default gen_random_uuid(),
 enquiry_id uuid not null references public.customer_enquiries(id) on delete cascade,
 product_id uuid references public.products(id) on delete set null,
 product_name text not null,
 quantity integer not null check(quantity between 1 and 100000),
 specifications text
);
create table if not exists public.orders (
 id uuid primary key default gen_random_uuid(),
 order_number text not null unique default ('OM-'||upper(substr(replace(gen_random_uuid()::text,'-',''),1,10))),
 user_id uuid not null references auth.users(id),
 status text not null default 'pending' check(status in ('pending','confirmed','processing','packed','shipped','delivered','cancelled','refunded')),
 payment_status text not null default 'pending' check(payment_status in ('pending','authorized','paid','failed','refunded','cod_pending')),
 payment_method text check(payment_method in ('razorpay','upi','card','netbanking','cod','quote')),
 subtotal numeric(12,2) not null default 0,
 tax_total numeric(12,2) not null default 0,
 shipping_total numeric(12,2) not null default 0,
 grand_total numeric(12,2) not null default 0,
 currency char(3) not null default 'INR',
 shipping_address jsonb not null default '{}'::jsonb,
 customer_note text,
 courier_name text,
 tracking_number text,
 tracking_url text,
 invoice_number text,
 invoice_url text,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create table if not exists public.order_items (
 id uuid primary key default gen_random_uuid(),
 order_id uuid not null references public.orders(id) on delete cascade,
 product_id uuid references public.products(id) on delete set null,
 product_name text not null,
 sku text,
 quantity integer not null check(quantity>0),
 unit_price numeric(12,2) not null,
 tax_rate numeric(5,2) not null default 0,
 line_total numeric(12,2) not null
);
create table if not exists public.inventory_movements (
 id uuid primary key default gen_random_uuid(),
 product_id uuid not null references public.products(id),
 quantity_delta integer not null,
 reason text not null,
 reference text,
 created_by uuid references auth.users(id),
 created_at timestamptz not null default now()
);
create table if not exists public.payment_events (
 id uuid primary key default gen_random_uuid(),
 order_id uuid not null references public.orders(id) on delete cascade,
 provider text not null,
 provider_event_id text unique,
 event_type text not null,
 verified boolean not null default false,
 payload jsonb not null default '{}'::jsonb,
 created_at timestamptz not null default now()
);
create table if not exists public.audit_logs (
 id bigint generated always as identity primary key,
 actor_id uuid references auth.users(id),
 action text not null,
 entity text not null,
 entity_id text,
 details jsonb not null default '{}'::jsonb,
 created_at timestamptz not null default now()
);
create index if not exists products_published_idx on public.products(published,created_at desc);
create index if not exists products_category_idx on public.products(category_id);
create index if not exists enquiries_status_idx on public.customer_enquiries(status,created_at desc);
create index if not exists orders_user_idx on public.orders(user_id,created_at desc);
create index if not exists orders_status_idx on public.orders(status,created_at desc);
create or replace function public.is_om_admin() returns boolean language sql stable security definer set search_path=public as $$
 select coalesce((auth.jwt()->'app_metadata'->>'role')='admin',false);
$$;
alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.customer_enquiries enable row level security;
alter table public.enquiry_items enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.inventory_movements enable row level security;
alter table public.payment_events enable row level security;
alter table public.audit_logs enable row level security;
create policy "profiles read own or admin" on public.profiles for select using(id=auth.uid() or public.is_om_admin());
create policy "profiles update own or admin" on public.profiles for update using(id=auth.uid() or public.is_om_admin()) with check(id=auth.uid() or public.is_om_admin());
create policy "profiles insert own" on public.profiles for insert with check(id=auth.uid());
create policy "public reads active categories" on public.categories for select using(active=true or public.is_om_admin());
create policy "admin manages categories" on public.categories for all using(public.is_om_admin()) with check(public.is_om_admin());
create policy "public reads published products" on public.products for select using(published=true or public.is_om_admin());
create policy "admin manages products" on public.products for all using(public.is_om_admin()) with check(public.is_om_admin());
create policy "customer creates enquiry" on public.customer_enquiries for insert with check(user_id is null or user_id=auth.uid());
create policy "customer reads own enquiry" on public.customer_enquiries for select using(user_id=auth.uid() or public.is_om_admin());
create policy "admin manages enquiries" on public.customer_enquiries for update using(public.is_om_admin()) with check(public.is_om_admin());
create policy "customer reads own enquiry items" on public.enquiry_items for select using(exists(select 1 from public.customer_enquiries e where e.id=enquiry_id and (e.user_id=auth.uid() or public.is_om_admin())));
create policy "enquiry item insert for own enquiry" on public.enquiry_items for insert with check(exists(select 1 from public.customer_enquiries e where e.id=enquiry_id and (e.user_id=auth.uid() or public.is_om_admin())));
create policy "customer reads own orders" on public.orders for select using(user_id=auth.uid() or public.is_om_admin());
create policy "admin manages orders" on public.orders for all using(public.is_om_admin()) with check(public.is_om_admin());
create policy "customer reads own order items" on public.order_items for select using(exists(select 1 from public.orders o where o.id=order_id and (o.user_id=auth.uid() or public.is_om_admin())));
create policy "admin manages order items" on public.order_items for all using(public.is_om_admin()) with check(public.is_om_admin());
create policy "admin manages inventory movements" on public.inventory_movements for all using(public.is_om_admin()) with check(public.is_om_admin());
create policy "admin reads payment events" on public.payment_events for select using(public.is_om_admin());
create policy "admin reads audit logs" on public.audit_logs for select using(public.is_om_admin());
-- Storage bucket: create a public bucket named product-images in Supabase Storage.
-- Policies: public SELECT; admin INSERT/UPDATE/DELETE using public.is_om_admin().
-- Do not expose the service_role key in any website file.
