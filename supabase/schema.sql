-- Fazenda Financeira: amigos, visitas e ajuda na colheita
-- Sem login: cada jogador recebe um id + segredo aleatório (guardado só no aparelho dele).
-- As tabelas ficam trancadas (RLS ligada e sem policies). Tudo passa pelas funções abaixo.

create table if not exists public.jogadores (
  id            uuid primary key default gen_random_uuid(),
  segredo_hash  text not null,
  nome          text not null check (char_length(nome) between 2 and 20 and nome ~ '^[A-Za-zÀ-ÖØ-öø-ÿ0-9 ._-]+$'),
  codigo        text not null unique,
  nivel         int  not null default 1,
  snapshot      jsonb,
  bonus         int  not null default 0,
  criado        timestamptz not null default now(),
  atualizado    timestamptz not null default now()
);

create table if not exists public.amizades (
  a      uuid not null references public.jogadores(id) on delete cascade,
  b      uuid not null references public.jogadores(id) on delete cascade,
  criado timestamptz not null default now(),
  primary key (a, b),
  check (a <> b)
);

create table if not exists public.ajudas (
  dia      date not null,
  ajudante uuid not null references public.jogadores(id) on delete cascade,
  dono     uuid not null references public.jogadores(id) on delete cascade,
  qtd      int  not null default 0,
  primary key (dia, ajudante, dono)
);

alter table public.jogadores enable row level security;
alter table public.amizades  enable row level security;
alter table public.ajudas    enable row level security;
revoke all on public.jogadores, public.amizades, public.ajudas from anon, authenticated;

-- ---------- auxiliares ----------
create or replace function public._hash(p text) returns text
language sql immutable as $$ select encode(sha256(convert_to(p,'utf8')),'hex') $$;

create or replace function public._ok(p_id uuid, p_segredo text) returns boolean
language sql stable security definer set search_path = public as $$
  select exists(select 1 from jogadores where id = p_id and segredo_hash = _hash(p_segredo))
$$;

-- ---------- registrar ----------
create or replace function public.registrar(p_nome text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare v_seg text := replace(gen_random_uuid()::text || gen_random_uuid()::text, '-', '');
        v_cod text; v_id uuid; i int := 0;
        alfa text := 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
begin
  loop
    v_cod := '';
    for k in 1..6 loop v_cod := v_cod || substr(alfa, 1 + floor(random()*length(alfa))::int, 1); end loop;
    exit when not exists(select 1 from jogadores where codigo = v_cod);
    i := i + 1; if i > 20 then raise exception 'sem codigo livre'; end if;
  end loop;
  insert into jogadores(segredo_hash, nome, codigo) values (_hash(v_seg), p_nome, v_cod) returning id into v_id;
  return jsonb_build_object('id', v_id, 'segredo', v_seg, 'codigo', v_cod);
end $$;

-- ---------- salvar a fazenda (o que os amigos veem) ----------
create or replace function public.salvar_fazenda(p_id uuid, p_segredo text, p_nome text, p_nivel int, p_snapshot jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
begin
  if not _ok(p_id, p_segredo) then return jsonb_build_object('erro','acesso negado'); end if;
  if length(p_snapshot::text) > 400000 then return jsonb_build_object('erro','fazenda grande demais'); end if;
  update jogadores set nome = p_nome, nivel = greatest(1, least(p_nivel, 999)), snapshot = p_snapshot, atualizado = now() where id = p_id;
  return jsonb_build_object('ok', true);
end $$;

-- ---------- recompensas pendentes (amigos que ajudaram ou entraram pelo seu convite) ----------
create or replace function public.sincronizar(p_id uuid, p_segredo text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare v int;
begin
  if not _ok(p_id, p_segredo) then return jsonb_build_object('erro','acesso negado'); end if;
  update jogadores set bonus = 0 where id = p_id returning (select bonus from jogadores where id = p_id) into v;
  return jsonb_build_object('bonus', coalesce(v,0));
end $$;

-- ---------- adicionar amigo pelo código ----------
create or replace function public.adicionar_amigo(p_id uuid, p_segredo text, p_codigo text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare v_amigo jogadores%rowtype; v_n int;
begin
  if not _ok(p_id, p_segredo) then return jsonb_build_object('erro','acesso negado'); end if;
  select * into v_amigo from jogadores where codigo = upper(regexp_replace(p_codigo,'[^A-Za-z0-9]','','g'));
  if not found then return jsonb_build_object('erro','Código não encontrado.'); end if;
  if v_amigo.id = p_id then return jsonb_build_object('erro','Esse é o seu próprio código!'); end if;
  if exists(select 1 from amizades where a = p_id and b = v_amigo.id) then return jsonb_build_object('erro','Esse amigo já está na sua lista.'); end if;
  select count(*) into v_n from amizades where a = p_id;
  if v_n >= 100 then return jsonb_build_object('erro','Limite de 100 amigos.'); end if;
  insert into amizades(a,b) values (p_id, v_amigo.id), (v_amigo.id, p_id) on conflict do nothing;
  update jogadores set bonus = bonus + 100 where id = v_amigo.id;  -- quem convidou ganha 100 moedas
  return jsonb_build_object('ok', true, 'amigo', jsonb_build_object('id', v_amigo.id, 'nome', v_amigo.nome, 'nivel', v_amigo.nivel));
end $$;

-- ---------- listar amigos ----------
create or replace function public.listar_amigos(p_id uuid, p_segredo text) returns jsonb
language plpgsql security definer set search_path = public as $$
begin
  if not _ok(p_id, p_segredo) then return '[]'::jsonb; end if;
  return coalesce((select jsonb_agg(jsonb_build_object('id', j.id, 'nome', j.nome, 'nivel', j.nivel, 'codigo', j.codigo) order by j.nome)
                   from amizades z join jogadores j on j.id = z.b where z.a = p_id), '[]'::jsonb);
end $$;

-- ---------- ver a fazenda de um amigo (só amigos) ----------
create or replace function public.ver_fazenda(p_id uuid, p_segredo text, p_amigo uuid) returns jsonb
language plpgsql security definer set search_path = public as $$
declare j jogadores%rowtype;
begin
  if not _ok(p_id, p_segredo) then return jsonb_build_object('erro','acesso negado'); end if;
  if not exists(select 1 from amizades where a = p_id and b = p_amigo) then return jsonb_build_object('erro','vocês não são amigos'); end if;
  select * into j from jogadores where id = p_amigo;
  return jsonb_build_object('nome', j.nome, 'nivel', j.nivel, 'snapshot', j.snapshot);
end $$;

-- ---------- ajudar a colher (limite diário por amigo; o dono ganha moedas) ----------
create or replace function public.colher_amigo(p_id uuid, p_segredo text, p_amigo uuid, p_qtd int) returns jsonb
language plpgsql security definer set search_path = public as $$
declare v_hoje int; v_lim constant int := 8; v_q int := greatest(1, least(coalesce(p_qtd,1), 8));
begin
  if not _ok(p_id, p_segredo) then return jsonb_build_object('erro','acesso negado'); end if;
  if not exists(select 1 from amizades where a = p_id and b = p_amigo) then return jsonb_build_object('erro','vocês não são amigos'); end if;
  insert into ajudas(dia, ajudante, dono, qtd) values (current_date, p_id, p_amigo, 0) on conflict do nothing;
  select qtd into v_hoje from ajudas where dia = current_date and ajudante = p_id and dono = p_amigo for update;
  if v_hoje + v_q > v_lim then return jsonb_build_object('ok', false, 'restante', greatest(0, v_lim - v_hoje)); end if;
  update ajudas set qtd = qtd + v_q where dia = current_date and ajudante = p_id and dono = p_amigo;
  update jogadores set bonus = bonus + 3 * v_q where id = p_amigo;  -- o dono ganha 3 moedas por ajuda
  return jsonb_build_object('ok', true, 'restante', v_lim - v_hoje - v_q);
end $$;

-- só estas funções ficam acessíveis ao jogo (chave anon)
revoke all on function public._hash(text), public._ok(uuid,text) from public, anon, authenticated;
revoke all on function public.registrar(text), public.salvar_fazenda(uuid,text,text,int,jsonb), public.sincronizar(uuid,text),
  public.adicionar_amigo(uuid,text,text), public.listar_amigos(uuid,text), public.ver_fazenda(uuid,text,uuid),
  public.colher_amigo(uuid,text,uuid,int) from public;
grant execute on function public.registrar(text), public.salvar_fazenda(uuid,text,text,int,jsonb), public.sincronizar(uuid,text),
  public.adicionar_amigo(uuid,text,text), public.listar_amigos(uuid,text), public.ver_fazenda(uuid,text,uuid),
  public.colher_amigo(uuid,text,uuid,int) to anon, authenticated;
