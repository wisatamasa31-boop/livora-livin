create extension if not exists pgcrypto;
create table if not exists public.admin_profiles(user_id uuid primary key references auth.users(id) on delete cascade,role text not null check(role in('owner','editor')),active boolean not null default true,created_at timestamptz not null default now());
create table if not exists public.site_content(key text primary key,value text not null default '',updated_at timestamptz not null default now(),updated_by uuid references auth.users(id));
create table if not exists public.products(id uuid primary key default gen_random_uuid(),name text not null,category text not null default 'Living',description text not null default '',price numeric(12,2),dimensions text,image_url text,published boolean not null default false,created_at timestamptz not null default now(),updated_by uuid references auth.users(id));
create table if not exists public.projects(id uuid primary key default gen_random_uuid(),title text not null,image_url text not null,published boolean not null default false,created_at timestamptz not null default now());
create table if not exists public.distribution_points(id uuid primary key default gen_random_uuid(),city text not null,region text not null,address text,latitude double precision,longitude double precision,map_x numeric(5,2),map_y numeric(5,2),published boolean not null default false,created_at timestamptz not null default now());
create table if not exists public.messages(id uuid primary key default gen_random_uuid(),name text not null check(char_length(name) between 1 and 100),email text not null check(char_length(email)<=200),interest text,message text not null check(char_length(message) between 10 and 3000),read boolean not null default false,created_at timestamptz not null default now());
create or replace function public.is_livora_admin() returns boolean language sql stable security invoker set search_path='' as $$ select exists(select 1 from public.admin_profiles p where p.user_id=(select auth.uid()) and p.active and p.role in('owner','editor')) $$;
alter table public.admin_profiles enable row level security;alter table public.site_content enable row level security;alter table public.products enable row level security;alter table public.projects enable row level security;alter table public.distribution_points enable row level security;alter table public.messages enable row level security;
create policy "Read own admin profile" on public.admin_profiles for select to authenticated using(user_id=(select auth.uid()));
-- Owner profile provisioning is intentionally manual via the SQL Editor (see README).
-- This avoids recursive RLS checks on admin_profiles and prevents self-promotion.
create policy "Public read content" on public.site_content for select to anon,authenticated using(true);
create policy "Admins manage content" on public.site_content for all to authenticated using((select public.is_livora_admin())) with check((select public.is_livora_admin()));
create policy "Public read products" on public.products for select to anon,authenticated using(published or (select public.is_livora_admin()));
create policy "Admins manage products" on public.products for all to authenticated using((select public.is_livora_admin())) with check((select public.is_livora_admin()));
create policy "Public read projects" on public.projects for select to anon,authenticated using(published or (select public.is_livora_admin()));
create policy "Admins manage projects" on public.projects for all to authenticated using((select public.is_livora_admin())) with check((select public.is_livora_admin()));
create policy "Public read distribution" on public.distribution_points for select to anon,authenticated using(published or (select public.is_livora_admin()));
create policy "Admins manage distribution" on public.distribution_points for all to authenticated using((select public.is_livora_admin())) with check((select public.is_livora_admin()));
create policy "Visitors send messages" on public.messages for insert to anon,authenticated with check(char_length(name) between 1 and 100 and char_length(email) between 3 and 200 and char_length(message) between 10 and 3000);
create policy "Admins read messages" on public.messages for select to authenticated using((select public.is_livora_admin()));
create policy "Admins update messages" on public.messages for update to authenticated using((select public.is_livora_admin())) with check((select public.is_livora_admin()));
create policy "Admins delete messages" on public.messages for delete to authenticated using((select public.is_livora_admin()));
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('site-media','site-media',true,5242880,array['image/png','image/jpeg','image/webp','image/svg+xml']) on conflict(id) do update set public=true,file_size_limit=5242880,allowed_mime_types=excluded.allowed_mime_types;
create policy "Public read site media" on storage.objects for select to anon,authenticated using(bucket_id='site-media');
create policy "Admins upload site media" on storage.objects for insert to authenticated with check(bucket_id='site-media' and (select public.is_livora_admin()));
create policy "Admins update site media" on storage.objects for update to authenticated using(bucket_id='site-media' and (select public.is_livora_admin())) with check(bucket_id='site-media' and (select public.is_livora_admin()));
create policy "Admins delete site media" on storage.objects for delete to authenticated using(bucket_id='site-media' and (select public.is_livora_admin()));
grant usage on schema public to anon,authenticated;grant select on public.site_content,public.products,public.projects,public.distribution_points to anon,authenticated;grant insert on public.messages to anon,authenticated;grant select,insert,update,delete on public.admin_profiles,public.site_content,public.products,public.projects,public.distribution_points,public.messages to authenticated;grant select,insert,update,delete on storage.objects to authenticated;grant select on storage.objects to anon;
insert into public.site_content(key,value) values('brand_name','LIVORA'),('brand_tagline','FURNITURE SUPPLY'),('hero_eyebrow','THOUGHTFUL SPACES. TIMELESS FURNITURE.'),('hero_title','Make room for better living.'),('hero_statement','Furniture solutions shaped around the way you live, work, gather and grow.'),('intro_copy','Thoughtful design, dependable sourcing and attentive service for spaces that feel considered and work beautifully.'),('about_statement','LIVORA Furniture Supply helps shape welcoming, functional environments through dependable furniture sourcing and thoughtful service.'),('contact_email','hello@livora.com') on conflict(key) do nothing;
-- FIRST ADMIN: create/invite a user in Supabase Auth, copy the user's UUID, then run:
-- insert into public.admin_profiles(user_id,role,active) values('AUTH_USER_UUID_HERE','owner',true);
-- Disable public signups in Supabase Auth settings after creating the owner account.

-- LIVORA seed data (run once)
insert into public.products(name,category,image_url,published) values
('Green Sofa','Living','https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=700&q=75',true),
('Red Sofa','Living','https://images.unsplash.com/photo-1567016432779-094069958ea5?auto=format&fit=crop&w=700&q=75',true),
('Tufted Armchair','Living','https://images.unsplash.com/photo-1567538096630-e0c55bd6374c?auto=format&fit=crop&w=700&q=75',true),
('White Couch','Living','https://images.unsplash.com/photo-1684165610413-2401399e0e59?auto=format&fit=crop&w=700&q=75',true),
('Peach Sofa','Living','https://images.unsplash.com/photo-1768946131549-f03cafef7bc1?auto=format&fit=crop&w=700&q=75',true),
('Accent Chair','Living','https://images.unsplash.com/photo-1586023492125-27b2c045efd7?auto=format&fit=crop&w=700&q=75',true),
('Desk Chair Set','Office','https://images.unsplash.com/photo-1589779256250-a8743f78f4af?auto=format&fit=crop&w=700&q=75',true),
('Task Chair','Office','https://images.unsplash.com/photo-1688578735427-994ecdea3ea4?auto=format&fit=crop&w=700&q=75',true),
('Grey Office Chair','Office','https://images.unsplash.com/photo-1688578735352-9a6f2ac3b70a?auto=format&fit=crop&w=700&q=75',true),
('Rolling Chair','Office','https://images.unsplash.com/photo-1612372606404-0ab33e7187ee?auto=format&fit=crop&w=700&q=75',true),
('Ergonomic Pair','Office','https://images.unsplash.com/photo-1781720077891-4e90c15b972c?auto=format&fit=crop&w=700&q=75',true),
('Conference Chairs','Office','https://images.unsplash.com/photo-1628062699790-7c45262b82b4?auto=format&fit=crop&w=700&q=75',true),
('Green Dining Set','Dining','https://images.unsplash.com/photo-1617806118233-18e1de247200?auto=format&fit=crop&w=700&q=75',true),
('White Dining Set','Dining','https://images.unsplash.com/photo-1602872030490-4a484a7b3ba6?auto=format&fit=crop&w=700&q=75',true),
('Table for Two','Dining','https://images.unsplash.com/photo-1771520719118-9a6fc6e04574?auto=format&fit=crop&w=700&q=75',true),
('Wooden Bar Stool','Dining','https://images.unsplash.com/photo-1503602642458-232111445657?auto=format&fit=crop&w=700&q=75',true),
('Padded Dining Chair','Dining','https://images.unsplash.com/photo-1598300042247-d088f8ab3a91?auto=format&fit=crop&w=700&q=75',true),
('Wooden Chair','Dining','https://images.unsplash.com/photo-1650476524564-f94dc9669067?auto=format&fit=crop&w=700&q=75',true),
('Suite Lounge','Hospitality','https://images.unsplash.com/photo-1583847268964-b28dc8f51f92?auto=format&fit=crop&w=700&q=75',true),
('Guest Room Set','Hospitality','https://images.unsplash.com/photo-1631679706909-1844bbd07221?auto=format&fit=crop&w=700&q=75',true),
('Lobby Armchair','Hospitality','https://images.unsplash.com/photo-1785535573662-417e82193598?auto=format&fit=crop&w=700&q=75',true),
('Round Lounge Chair','Hospitality','https://images.unsplash.com/photo-1759722667456-71e7bfd118b2?auto=format&fit=crop&w=700&q=75',true),
('Wicker Café Chair','Hospitality','https://images.unsplash.com/photo-1758486561455-ebd0d3ba7423?auto=format&fit=crop&w=700&q=75',true),
('Pendant Lamps','Hospitality','https://images.unsplash.com/photo-1540932239986-30128078f3c5?auto=format&fit=crop&w=700&q=75',true);
insert into public.distribution_points(city,region,latitude,longitude,published) values
('Abu Dhabi','United Arab Emirates',24.45,54.38,true),
('Berlin','Germany',52.52,13.4,true),
('Amsterdam','Netherlands',52.37,4.9,true),
('Sydney','Australia',-33.87,151.21,true),
('Jepara','Indonesia',-6.59,110.67,true);
