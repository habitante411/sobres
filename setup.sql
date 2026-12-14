-- Sobres de casa · preparación de la base de datos en Supabase
-- Pega todo este archivo en SQL Editor > New query y pulsa Run. Solo hace falta una vez.

-- 1. Tabla única de datos (sobres, gastos y personas)
create table if not exists public.docs (
  path text primary key,
  coll text not null,
  data jsonb not null,
  updated_at timestamptz not null default now()
);
create index if not exists docs_coll_idx on public.docs (coll);
alter table public.docs enable row level security;
-- Permiso de la API sobre la tabla (las reglas de abajo deciden qué puede hacer cada cuenta)
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.docs to authenticated;

-- 2. Quién es quién: solo estas dos cuentas pueden entrar
create or replace function public.sobres_rol() returns text
language sql stable as $$
  select case auth.jwt() ->> 'email'
    when 'admin@example.com' then 'admin'
    when 'familia@example.com' then 'familia'
    else null end
$$;

-- 3. Permisos: todos leen y apuntan gastos; solo el administrador toca los sobres
drop policy if exists "sobres leer" on public.docs;
drop policy if exists "sobres crear" on public.docs;
drop policy if exists "sobres editar" on public.docs;
drop policy if exists "sobres borrar" on public.docs;
create policy "sobres leer" on public.docs for select to authenticated
  using (public.sobres_rol() is not null);
create policy "sobres crear" on public.docs for insert to authenticated
  with check (public.sobres_rol() = 'admin' or (public.sobres_rol() = 'familia' and coll <> 'envelopes'));
create policy "sobres editar" on public.docs for update to authenticated
  using (public.sobres_rol() = 'admin' or (public.sobres_rol() = 'familia' and coll <> 'envelopes'))
  with check (public.sobres_rol() = 'admin' or (public.sobres_rol() = 'familia' and coll <> 'envelopes'));
create policy "sobres borrar" on public.docs for delete to authenticated
  using (public.sobres_rol() = 'admin' or (public.sobres_rol() = 'familia' and coll <> 'envelopes'));

-- 4. Cambios en directo entre móviles
do $$ begin
  alter publication supabase_realtime add table public.docs;
exception when duplicate_object then null; end $$;

-- 5. Carpeta privada para las fotos de los tickets
insert into storage.buckets (id, name, public) values ('tickets', 'tickets', false)
  on conflict (id) do nothing;
drop policy if exists "tickets leer" on storage.objects;
drop policy if exists "tickets subir" on storage.objects;
drop policy if exists "tickets borrar" on storage.objects;
create policy "tickets leer" on storage.objects for select to authenticated
  using (bucket_id = 'tickets' and public.sobres_rol() is not null);
create policy "tickets subir" on storage.objects for insert to authenticated
  with check (bucket_id = 'tickets' and public.sobres_rol() is not null);
create policy "tickets borrar" on storage.objects for delete to authenticated
  using (bucket_id = 'tickets' and public.sobres_rol() is not null);

-- 6. Sobres iniciales (importes en céntimos; se editan desde la app)
insert into public.docs (path, coll, data) values
 ('envelopes/supermercado','envelopes','{"name":"Supermercado","color":0,"budgets":{"2026-12":60000},"from":"2026-12","until":null,"order":1}'),
 ('envelopes/comer-fuera','envelopes','{"name":"Comer fuera","color":1,"budgets":{"2026-12":15000},"from":"2026-12","until":null,"order":2}'),
 ('envelopes/gasolina','envelopes','{"name":"Gasolina","color":3,"budgets":{"2026-12":15000},"from":"2026-12","until":null,"order":3}'),
 ('envelopes/hogar','envelopes','{"name":"Hogar y bricolaje","color":8,"budgets":{"2026-12":10000},"from":"2026-12","until":null,"order":4}'),
 ('envelopes/ropa','envelopes','{"name":"Ropa y calzado","color":4,"budgets":{"2026-12":10000},"from":"2026-12","until":null,"order":5}'),
 ('envelopes/ninos','envelopes','{"name":"Niños y colegio","color":2,"budgets":{"2026-12":12000},"from":"2026-12","until":null,"order":6}'),
 ('envelopes/mascota','envelopes','{"name":"Mascota","color":7,"budgets":{"2026-12":5000},"from":"2026-12","until":null,"order":7}'),
 ('envelopes/farmacia','envelopes','{"name":"Farmacia","color":5,"budgets":{"2026-12":4000},"from":"2026-12","until":null,"order":8}'),
 ('envelopes/ocio','envelopes','{"name":"Ocio y regalos","color":6,"budgets":{"2026-12":12000},"from":"2026-12","until":null,"order":9}'),
 ('envelopes/otros','envelopes','{"name":"Otros e imprevistos","color":9,"budgets":{"2026-12":6000},"from":"2026-12","until":null,"order":10}')
on conflict (path) do nothing;
