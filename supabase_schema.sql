-- RutaControl: esquema inicial para Supabase (PostgreSQL)
-- Ejecutar en SQL Editor de un proyecto NUEVO.
create extension if not exists pgcrypto;

create table if not exists public.empresas (
 id uuid primary key default gen_random_uuid(),
 nombre text not null,
 creado_en timestamptz not null default now()
);
create table if not exists public.perfiles (
 id uuid primary key references auth.users(id) on delete cascade,
 empresa_id uuid not null references public.empresas(id) on delete cascade,
 nombre text not null,
 rol text not null check (rol in ('admin','supervisor','repartidor')),
 creado_en timestamptz not null default now()
);
create table if not exists public.transportistas (
 id uuid primary key default gen_random_uuid(),
 empresa_id uuid not null references public.empresas(id) on delete cascade,
 nombre text not null,
 telefono text,
 documento text,
 email text,
 estado text not null default 'Activo',
 creado_en timestamptz not null default now()
);
create table if not exists public.vehiculos (
 id uuid primary key default gen_random_uuid(),
 empresa_id uuid not null references public.empresas(id) on delete cascade,
 transportista_id uuid references public.transportistas(id) on delete set null,
 matricula text not null,
 tipo text,
 marca text,
 modelo text,
 capacidad_kg numeric(10,2),
 creado_en timestamptz not null default now(),
 unique(empresa_id, matricula)
);
create table if not exists public.servicios (
 id uuid primary key default gen_random_uuid(),
 empresa_id uuid not null references public.empresas(id) on delete cascade,
 codigo text not null,
 fecha date not null default current_date,
 cliente text,
 origen text,
 destino text,
 transportista_id uuid references public.transportistas(id) on delete set null,
 estado text not null default 'Asignado' check (estado in ('Asignado','En curso','Entregado','Incidencia','Cancelado')),
 tarifa numeric(12,2) not null default 0,
 creado_en timestamptz not null default now(),
 unique(empresa_id,codigo)
);
create table if not exists public.paquetes (
 id uuid primary key default gen_random_uuid(),
 empresa_id uuid not null references public.empresas(id) on delete cascade,
 servicio_id uuid references public.servicios(id) on delete set null,
 codigo text not null,
 destinatario text,
 direccion text,
 estado text not null default 'Pendiente',
 evidencia_url text,
 entregado_en timestamptz,
 creado_en timestamptz not null default now(),
 unique(empresa_id,codigo)
);
create table if not exists public.liquidaciones (
 id uuid primary key default gen_random_uuid(),
 empresa_id uuid not null references public.empresas(id) on delete cascade,
 transportista_id uuid references public.transportistas(id) on delete set null,
 periodo text not null,
 importe numeric(12,2) not null default 0,
 estado text not null default 'Pendiente' check (estado in ('Pendiente','Pagada')),
 pagado_en timestamptz,
 creado_en timestamptz not null default now()
);

-- Aislamiento por empresa: cada usuario solo ve/gestiona filas de su empresa.
create or replace function public.mi_empresa_id()
returns uuid language sql stable security definer set search_path=public
as $$ select empresa_id from public.perfiles where id=auth.uid() $$;

alter table public.empresas enable row level security;
alter table public.perfiles enable row level security;
alter table public.transportistas enable row level security;
alter table public.vehiculos enable row level security;
alter table public.servicios enable row level security;
alter table public.paquetes enable row level security;
alter table public.liquidaciones enable row level security;

create policy "empresa propia" on public.empresas for select using (id=public.mi_empresa_id());
create policy "perfil propio leer" on public.perfiles for select using (id=auth.uid() or empresa_id=public.mi_empresa_id());
create policy "transportistas empresa" on public.transportistas for all using (empresa_id=public.mi_empresa_id()) with check (empresa_id=public.mi_empresa_id());
create policy "vehiculos empresa" on public.vehiculos for all using (empresa_id=public.mi_empresa_id()) with check (empresa_id=public.mi_empresa_id());
create policy "servicios empresa" on public.servicios for all using (empresa_id=public.mi_empresa_id()) with check (empresa_id=public.mi_empresa_id());
create policy "paquetes empresa" on public.paquetes for all using (empresa_id=public.mi_empresa_id()) with check (empresa_id=public.mi_empresa_id());
create policy "liquidaciones empresa" on public.liquidaciones for all using (empresa_id=public.mi_empresa_id()) with check (empresa_id=public.mi_empresa_id());

-- IMPORTANTE:
-- El alta inicial de empresa y administrador debe hacerse mediante un flujo seguro
-- (Edge Function/service role o SQL ejecutado por el propietario). Nunca exponer
-- la clave service_role en la app Android/web.
