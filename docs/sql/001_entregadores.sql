-- 001_entregadores.sql
-- Tabelas do Ivalid Entrega. NAO APLICADO: revisar antes de rodar no Supabase.
-- Segue as convenções do banco: PK <entidade>_id uuid, nomes em português,
-- criado_em/atualizado_em, CHECKs de tamanho, RLS fechada com política só
-- para o papel api_ivalid (a API é o único caminho de acesso).

begin;

-- 2. Entregadores -------------------------------------------------------------
-- Uma pessoa = um cadastro (CPF único). Os dois papéis convivem:
--   supermercado_id preenchido  -> entregador do mercado
--   parceiro_status = APROVADO  -> pode receber corridas Ivalid
-- auth_user_id fica nulo até a ativação (código + definição da senha).
create table public.entregadores (
  entregador_id           uuid primary key default gen_random_uuid(),
  auth_user_id            uuid unique references auth.users (id) on delete set null,
  supermercado_id         uuid references public.supermercados (supermercado_id) on delete restrict,
  parceiro_status         text not null default 'NENHUM'
    check (parceiro_status in ('NENHUM', 'EM_ANALISE', 'APROVADO', 'RECUSADO')),
  situacao                text not null default 'AGUARDANDO_ATIVACAO'
    check (situacao in ('AGUARDANDO_ATIVACAO', 'ATIVO', 'BLOQUEADO', 'INATIVO')),
  nome_completo           text not null
    check (length(btrim(nome_completo)) > 0 and char_length(nome_completo) <= 200),
  cpf                     text not null unique check (cpf ~ '^[0-9]{11}$'),
  email                   extensions.citext not null unique
    check (char_length(email::text) <= 254
           and email::text ~* '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$'),
  telefone                text check (telefone is null or char_length(telefone) <= 30),
  nascimento              date not null,
  cnh_numero              text not null unique check (cnh_numero ~ '^[0-9]{11}$'),
  cnh_categoria           text check (cnh_categoria is null or cnh_categoria in ('A', 'B', 'AB', 'C', 'D', 'E', 'AC', 'AD', 'AE')),
  cnh_primeira_habilitacao date,
  cnh_validade            date,
  ear                     boolean not null default false,
  curso_motofrete         boolean not null default false,
  criado_em               timestamptz not null default now(),
  atualizado_em           timestamptz not null default now(),
  -- precisa ser de algum mercado ou ao menos candidato a parceiro
  constraint entregadores_vinculo_ck
    check (supermercado_id is not null or parceiro_status <> 'NENHUM')
);
create index entregadores_supermercado_idx on public.entregadores (supermercado_id);
create index entregadores_parceiro_idx on public.entregadores (parceiro_status)
  where parceiro_status = 'EM_ANALISE';

-- 3. Carga horária no mercado ------------------------------------------------
-- Dentro desta janela o entregador NÃO recebe corrida Ivalid (só do mercado).
-- dia_semana: 0 = domingo ... 6 = sábado. Fuso: America/Sao_Paulo (a API
-- converte). Turno que cruza a meia-noite vira duas linhas.
create table public.entregador_jornadas (
  jornada_id    uuid primary key default gen_random_uuid(),
  entregador_id uuid not null references public.entregadores (entregador_id) on delete cascade,
  dia_semana    smallint not null check (dia_semana between 0 and 6),
  hora_inicio   time not null,
  hora_fim      time not null,
  constraint entregador_jornadas_horas_ck check (hora_fim > hora_inicio),
  unique (entregador_id, dia_semana, hora_inicio)
);

-- 4. Veículos -----------------------------------------------------------------
create table public.entregador_veiculos (
  veiculo_id    uuid primary key default gen_random_uuid(),
  entregador_id uuid not null references public.entregadores (entregador_id) on delete cascade,
  tipo          text not null check (tipo in ('MOTO', 'CARRO', 'BICICLETA')),
  placa         text check (placa is null or placa ~ '^[A-Z]{3}[0-9][A-Z0-9][0-9]{2}$'),
  cilindrada    smallint check (cilindrada is null or cilindrada > 0),
  ano           smallint check (ano is null or ano between 1980 and 2100),
  ativo         boolean not null default true,
  criado_em     timestamptz not null default now()
);
create unique index entregador_veiculos_placa_uq on public.entregador_veiculos (placa)
  where placa is not null and ativo;
create index entregador_veiculos_entregador_idx on public.entregador_veiculos (entregador_id);

-- 5. Códigos de ativação -------------------------------------------------------
-- Um código só, usado pelos dois caminhos (origem MERCADO ou IVALID).
-- Guardado como hash, uso único, expira, bloqueia após 3 erros.
create table public.entregador_ativacoes (
  ativacao_id    uuid primary key default gen_random_uuid(),
  entregador_id  uuid not null references public.entregadores (entregador_id) on delete cascade,
  origem         text not null check (origem in ('MERCADO', 'IVALID')),
  codigo_hash    text not null check (char_length(codigo_hash) <= 500),
  expira_em      timestamptz not null,
  usado_em       timestamptz,
  revogado_em    timestamptz,
  tentativas     smallint not null default 0 check (tentativas >= 0),
  bloqueado_ate  timestamptz,
  criado_em      timestamptz not null default now()
);
-- no máximo um código vigente por entregador (gerar outro revoga o anterior)
create unique index entregador_ativacoes_vigente_uq on public.entregador_ativacoes (entregador_id)
  where usado_em is null and revogado_em is null;

-- 6. Documentos (arquivos ficam no Storage privado; aqui só o caminho) --------
create table public.entregador_documentos (
  documento_id  uuid primary key default gen_random_uuid(),
  entregador_id uuid not null references public.entregadores (entregador_id) on delete cascade,
  tipo          text not null check (tipo in ('CNH_FRENTE', 'CNH_VERSO', 'SELFIE', 'VEICULO', 'DOC_VEICULO')),
  storage_path  text not null check (char_length(storage_path) <= 500),
  criado_em     timestamptz not null default now(),
  unique (entregador_id, tipo)
);

-- 7. Histórico de verificações (automática, humana, conferência facial) --------
create table public.entregador_verificacoes (
  verificacao_id uuid primary key default gen_random_uuid(),
  entregador_id  uuid not null references public.entregadores (entregador_id) on delete cascade,
  etapa          text not null check (etapa in ('AUTOMATICA', 'HUMANA', 'FACIAL_RECORRENTE')),
  resultado      text not null check (resultado in ('APROVADO', 'PENDENTE', 'REPROVADO')),
  detalhes       jsonb,
  motivo         text check (motivo is null or char_length(motivo) <= 500),
  revisor_id     uuid,   -- administrador da plataforma ou gestor do mercado (sem FK: dois tipos)
  criado_em      timestamptz not null default now()
);
create index entregador_verificacoes_entregador_idx
  on public.entregador_verificacoes (entregador_id, criado_em desc);

-- 8. Entregas ------------------------------------------------------------------
-- O código de confirmação mora aqui: em pedidos, a constraint
-- pedidos_entrega_sem_codigo_ck proíbe codigo_retirada quando tipo_entrega = ENTREGA.
create table public.entregas (
  entrega_id          uuid primary key default gen_random_uuid(),
  pedido_id           uuid not null unique references public.pedidos (pedido_id) on delete restrict,
  supermercado_id     uuid not null references public.supermercados (supermercado_id) on delete restrict,
  entregador_id       uuid references public.entregadores (entregador_id) on delete restrict,
  -- escolhida pelo supermercado no painel, pedido a pedido
  -- PROPRIA: só os entregadores do mercado; IVALID: oferecida também aos parceiros
  modalidade          text not null check (modalidade in ('PROPRIA', 'IVALID')),
  status              text not null default 'PROCURANDO'
    check (status in ('PROCURANDO', 'ACEITA', 'RETIRADA', 'ENTREGUE', 'CANCELADA')),
  codigo_entrega      text not null check (codigo_entrega ~ '^[0-9]{5}$'),
  codigo_tentativas   smallint not null default 0 check (codigo_tentativas >= 0),
  codigo_bloqueado_ate timestamptz,
  valor_ganho         numeric(10, 2) check (valor_ganho is null or valor_ganho >= 0),
  oferta_expira_em    timestamptz,
  aceita_em           timestamptz,
  retirada_em         timestamptz,
  entregue_em         timestamptz,
  criado_em           timestamptz not null default now(),
  atualizado_em       timestamptz not null default now(),
  constraint entregas_entregador_ck
    check (status in ('PROCURANDO', 'CANCELADA') or entregador_id is not null)
);
create index entregas_entregador_idx on public.entregas (entregador_id, status);
create index entregas_supermercado_idx on public.entregas (supermercado_id, status);
create index entregas_ofertas_idx on public.entregas (criado_em)
  where status = 'PROCURANDO' and modalidade = 'IVALID';
-- um entregador só tem uma entrega em andamento por vez
create unique index entregas_uma_em_andamento_uq on public.entregas (entregador_id)
  where status in ('ACEITA', 'RETIRADA');

-- 9. Presença e posição atual ---------------------------------------------------
-- Uma linha por entregador, atualizada a cada leitura do GPS (5 s em entrega,
-- 30 s online). Offline não grava nada.
create table public.entregador_presenca (
  entregador_id   uuid primary key references public.entregadores (entregador_id) on delete cascade,
  online          boolean not null default false,
  modo_atuacao    text check (modo_atuacao is null or modo_atuacao in ('MERCADO', 'IVALID')),
  latitude        numeric(9, 6) check (latitude between -90 and 90),
  longitude       numeric(9, 6) check (longitude between -180 and 180),
  precisao_metros real check (precisao_metros is null or precisao_metros >= 0),
  atualizado_em   timestamptz not null default now()
);
create index entregador_presenca_online_idx on public.entregador_presenca (modo_atuacao)
  where online;

-- 10. Trajeto da entrega (histórico para o cliente acompanhar) -----------------
-- LGPD: definir retenção (sugestão: apagar 30 dias após a entrega).
create table public.entrega_trajeto (
  trajeto_id    bigint generated always as identity primary key,
  entrega_id    uuid not null references public.entregas (entrega_id) on delete cascade,
  latitude      numeric(9, 6) not null check (latitude between -90 and 90),
  longitude     numeric(9, 6) not null check (longitude between -180 and 180),
  registrado_em timestamptz not null default now()
);
create index entrega_trajeto_entrega_idx on public.entrega_trajeto (entrega_id, registrado_em);

-- 11. atualizado_em automático (função já existente no banco) -------------------
create trigger entregadores_atualizado_em before update on public.entregadores
  for each row execute function public.definir_atualizado_em();
create trigger entregas_atualizado_em before update on public.entregas
  for each row execute function public.definir_atualizado_em();

-- 12. RLS fechada + acesso só da API ---------------------------------------------
do $$
declare t text;
begin
  foreach t in array array[
    'entregadores', 'entregador_jornadas', 'entregador_veiculos',
    'entregador_ativacoes', 'entregador_documentos', 'entregador_verificacoes',
    'entregas', 'entregador_presenca', 'entrega_trajeto'
  ] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('grant select, insert, update, delete on public.%I to api_ivalid', t);
    execute format(
      'create policy %I on public.%I for all to api_ivalid using (true) with check (true)',
      'api_acesso_' || t, t);
  end loop;
end $$;
grant usage, select on sequence public.entrega_trajeto_trajeto_id_seq to api_ivalid;

commit;
