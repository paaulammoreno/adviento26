-- Tabla para las cajitas que añade la gente desde el calendario.
-- Copia todo esto en Supabase > SQL Editor > New query y dale a "Run".

create table if not exists public.cajas (
  id      uuid primary key,
  dia     int  not null check (dia between 1 and 24),
  img     text not null check (length(img) < 900000),      -- la foto (ya reducida)
  pie     text not null default '' check (length(pie) <= 400),
  clave   text not null,                                   -- para que solo quien la sube pueda borrarla
  creado  timestamptz not null default now()
);

alter table public.cajas enable row level security;

-- cualquiera que abra el calendario puede ver y añadir cajas (pero no cambiarlas)
drop policy if exists "ver cajas" on public.cajas;
create policy "ver cajas" on public.cajas for select to anon using (true);
drop policy if exists "añadir cajas" on public.cajas;
create policy "añadir cajas" on public.cajas for insert to anon with check (true);

-- la clave secreta de cada caja no se puede leer desde la web
revoke all on public.cajas from anon;
grant select (id, dia, img, pie, creado) on public.cajas to anon;
grant insert (id, dia, img, pie, clave) on public.cajas to anon;

-- borrar una caja: solo con su clave (la guarda el móvil de quien la subió)
create or replace function public.borrar_caja(caja_id uuid, caja_clave text)
returns void language sql security definer set search_path = public as $$
  delete from public.cajas where id = caja_id and clave = caja_clave;
$$;
revoke all on function public.borrar_caja(uuid, text) from public;
grant execute on function public.borrar_caja(uuid, text) to anon;
