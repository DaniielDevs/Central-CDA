-- V SOFT: banco completo (pode rodar mais de uma vez sem perder dados)

create table if not exists cda_dados (
  empresa_id text not null,
  chave text not null,
  dados jsonb not null,
  atualizado timestamptz default now(),
  primary key (empresa_id, chave)
);
-- versão de cada chave: impede que um usuário apague o que outro acabou de salvar
alter table cda_dados add column if not exists versao bigint not null default 1;

-- quem pode ver cada empresa (um usuário pode estar em mais de uma)
create table if not exists cda_membros (
  user_id uuid not null references auth.users(id) on delete cascade,
  empresa_id text not null,
  criado timestamptz default now(),
  primary key (user_id, empresa_id)
);

-- segurança: só usuário logado e só os dados das empresas dele
alter table cda_dados enable row level security;
alter table cda_membros enable row level security;
drop policy if exists "prototipo_cda" on cda_dados;
drop policy if exists "membros_da_empresa" on cda_dados;
create policy "membros_da_empresa" on cda_dados for all to authenticated
  using (empresa_id in (select m.empresa_id from cda_membros m where m.user_id = auth.uid()))
  with check (empresa_id in (select m.empresa_id from cda_membros m where m.user_id = auth.uid()));
drop policy if exists "ve_o_proprio_vinculo" on cda_membros;
create policy "ve_o_proprio_vinculo" on cda_membros for select to authenticated
  using (user_id = auth.uid());
revoke all on table public.cda_dados from anon;
revoke all on table public.cda_membros from anon;
grant usage on schema public to authenticated;
grant select, insert, update, delete on table public.cda_dados to authenticated;
grant select on table public.cda_membros to authenticated;

-- salvar com conferência de versão: devolve a nova versão, ou null se alguém salvou antes
create or replace function cda_salvar(p_empresa text, p_chave text, p_dados jsonb, p_versao bigint)
returns bigint language plpgsql security invoker set search_path = public as $$
declare v bigint;
begin
  insert into cda_dados (empresa_id, chave, dados, versao, atualizado)
  values (p_empresa, p_chave, p_dados, 1, now())
  on conflict (empresa_id, chave) do update
    set dados = excluded.dados, versao = cda_dados.versao + 1, atualizado = now()
    where cda_dados.versao = p_versao
  returning versao into v;
  return v;
end $$;
revoke all on function cda_salvar(text, text, jsonb, bigint) from public, anon;
grant execute on function cda_salvar(text, text, jsonb, bigint) to authenticated;

-- revisões do leitor: projetos que o V SOFT leu com erro, com as correções feitas na tela
create table if not exists cda_revisoes (
  id uuid primary key default gen_random_uuid(),
  empresa_id text not null,
  criado timestamptz default now(),
  usuario text,
  arquivo text,
  obs text,
  status text not null default 'Aguardando',
  dados jsonb,
  arquivos jsonb
);
alter table cda_revisoes enable row level security;
drop policy if exists "revisoes_da_empresa" on cda_revisoes;
create policy "revisoes_da_empresa" on cda_revisoes for all to authenticated
  using (empresa_id in (select m.empresa_id from cda_membros m where m.user_id = auth.uid()))
  with check (empresa_id in (select m.empresa_id from cda_membros m where m.user_id = auth.uid()));
revoke all on table public.cda_revisoes from anon;
grant select, insert, update, delete on table public.cda_revisoes to authenticated;

-- PDFs dos projetos guardados no Storage, numa pasta por empresa (empresa_id/...)
insert into storage.buckets (id, name, public) values ('projetos', 'projetos', false) on conflict (id) do nothing;
drop policy if exists "projetos_ler" on storage.objects;
create policy "projetos_ler" on storage.objects for select to authenticated
  using (bucket_id = 'projetos' and (storage.foldername(name))[1] in (select m.empresa_id from public.cda_membros m where m.user_id = auth.uid()));
drop policy if exists "projetos_gravar" on storage.objects;
create policy "projetos_gravar" on storage.objects for insert to authenticated
  with check (bucket_id = 'projetos' and (storage.foldername(name))[1] in (select m.empresa_id from public.cda_membros m where m.user_id = auth.uid()));
drop policy if exists "projetos_atualizar" on storage.objects;
create policy "projetos_atualizar" on storage.objects for update to authenticated
  using (bucket_id = 'projetos' and (storage.foldername(name))[1] in (select m.empresa_id from public.cda_membros m where m.user_id = auth.uid()));
drop policy if exists "projetos_apagar" on storage.objects;
create policy "projetos_apagar" on storage.objects for delete to authenticated
  using (bucket_id = 'projetos' and (storage.foldername(name))[1] in (select m.empresa_id from public.cda_membros m where m.user_id = auth.uid()));