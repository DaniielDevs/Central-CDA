-- V SOFT - parte nova: revisões do leitor + PDFs guardados na nuvem
-- Cole TUDO no SQL Editor do Supabase (projeto Controle de CDA) e clique em Run.
-- Pode rodar mais de uma vez sem perder dados.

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