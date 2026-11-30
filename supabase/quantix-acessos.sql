-- QuantixPro: níveis de acesso (administrador, gerente, usuário)
-- Cole TUDO no SQL Editor do Supabase (projeto Controle de CDA) e clique em Run.
-- Pode rodar mais de uma vez sem perder dados. Quem já tinha acesso vira GERENTE da própria empresa.

-- 1) administradores do sistema (veem e mexem em todas as empresas)
create table if not exists cda_admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  criado timestamptz default now()
);
alter table cda_admins enable row level security;
drop policy if exists "admin_ve_a_si" on cda_admins;
create policy "admin_ve_a_si" on cda_admins for select to authenticated using (user_id = auth.uid());
revoke all on table public.cda_admins from anon;
grant select on table public.cda_admins to authenticated;

-- 2) papel e liberações de cada pessoa na empresa
alter table cda_membros add column if not exists papel text;
update cda_membros set papel = 'gerente' where papel is null;           -- ninguém perde acesso
alter table cda_membros alter column papel set default 'usuario';
alter table cda_membros alter column papel set not null;
alter table cda_membros drop constraint if exists cda_membros_papel_ok;
alter table cda_membros add constraint cda_membros_papel_ok check (papel in ('gerente','usuario'));
alter table cda_membros add column if not exists abas text[] not null default '{}';     -- guias liberadas
alter table cda_membros add column if not exists poderes text[] not null default '{}';  -- valores, excluir, fechar, producao

-- 3) funções de apoio (rodam com permissão do banco para não cair em laço nas regras)
create or replace function cda_eh_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from cda_admins where user_id = auth.uid()) $$;

create or replace function cda_minhas_empresas() returns setof text
language sql stable security definer set search_path = public as $$
  select empresa_id from cda_membros where user_id = auth.uid() $$;

create or replace function cda_sou_gerente(p_emp text) returns boolean
language sql stable security definer set search_path = public as $$
  select cda_eh_admin() or exists (select 1 from cda_membros where user_id = auth.uid() and empresa_id = p_emp and papel = 'gerente') $$;

-- o que cada um pode GRAVAR: preços e regras (cfg) só gerente/administrador; o resto conforme as guias liberadas
create or replace function cda_pode_gravar(p_emp text, p_chave text) returns boolean
language plpgsql stable security definer set search_path = public as $$
declare m cda_membros;
begin
  if cda_eh_admin() then return true; end if;
  select * into m from cda_membros where user_id = auth.uid() and empresa_id = p_emp;
  if not found then return false; end if;
  if m.papel = 'gerente' then return true; end if;
  return case p_chave
    when 'cfg'        then false
    when 'orcamentos' then m.abas && array['orcamentos','importar']
    when 'clientes'   then m.abas && array['orcamentos','importar','pedidos']
    when 'pedidos'    then m.abas && array['pedidos','orcamentos','importar','plano','producao','expedicao']
    when 'planos'     then m.abas && array['plano','producao']
    when 'romaneios'  then m.abas && array['expedicao']
    when 'mov'        then m.abas && array['estoque','plano','producao']
    when 'correcoes'  then true
    else false end;
end $$;

grant execute on function cda_eh_admin(), cda_minhas_empresas(), cda_sou_gerente(text), cda_pode_gravar(text,text) to authenticated;

-- 4) regras dos dados: lê quem é da empresa (ou administrador); grava conforme o papel/guias; apagar só administrador
alter table cda_dados enable row level security;
drop policy if exists "membros_da_empresa" on cda_dados;
drop policy if exists "dados_ler" on cda_dados;
drop policy if exists "dados_criar" on cda_dados;
drop policy if exists "dados_mudar" on cda_dados;
drop policy if exists "dados_apagar" on cda_dados;
create policy "dados_ler" on cda_dados for select to authenticated
  using (cda_eh_admin() or empresa_id in (select cda_minhas_empresas()));
create policy "dados_criar" on cda_dados for insert to authenticated
  with check (cda_pode_gravar(empresa_id, chave));
create policy "dados_mudar" on cda_dados for update to authenticated
  using (cda_pode_gravar(empresa_id, chave)) with check (cda_pode_gravar(empresa_id, chave));
create policy "dados_apagar" on cda_dados for delete to authenticated using (cda_eh_admin());

-- 5) quem vê os vínculos: a própria pessoa, o gerente da empresa e o administrador (mudanças só pelas funções abaixo)
drop policy if exists "ve_o_proprio_vinculo" on cda_membros;
drop policy if exists "membros_ver" on cda_membros;
create policy "membros_ver" on cda_membros for select to authenticated
  using (user_id = auth.uid() or cda_sou_gerente(empresa_id));
revoke insert, update, delete on table public.cda_membros from authenticated;

-- 6) revisões do leitor: a empresa envia e vê as dela; o administrador vê, resolve e apaga as de todas
drop policy if exists "revisoes_da_empresa" on cda_revisoes;
drop policy if exists "revisoes_ler" on cda_revisoes;
drop policy if exists "revisoes_enviar" on cda_revisoes;
drop policy if exists "revisoes_mudar" on cda_revisoes;
drop policy if exists "revisoes_apagar" on cda_revisoes;
create policy "revisoes_ler" on cda_revisoes for select to authenticated
  using (cda_eh_admin() or empresa_id in (select cda_minhas_empresas()));
create policy "revisoes_enviar" on cda_revisoes for insert to authenticated
  with check (cda_eh_admin() or empresa_id in (select cda_minhas_empresas()));
create policy "revisoes_mudar" on cda_revisoes for update to authenticated using (cda_eh_admin());
create policy "revisoes_apagar" on cda_revisoes for delete to authenticated using (cda_eh_admin());

-- 7) arquivos dos projetos: cada empresa na sua pasta; o administrador lê todas (para as revisões)
drop policy if exists "projetos_ler" on storage.objects;
create policy "projetos_ler" on storage.objects for select to authenticated
  using (bucket_id = 'projetos' and (public.cda_eh_admin() or (storage.foldername(name))[1] in (select public.cda_minhas_empresas())));
drop policy if exists "projetos_gravar" on storage.objects;
create policy "projetos_gravar" on storage.objects for insert to authenticated
  with check (bucket_id = 'projetos' and (public.cda_eh_admin() or (storage.foldername(name))[1] in (select public.cda_minhas_empresas())));
drop policy if exists "projetos_atualizar" on storage.objects;
create policy "projetos_atualizar" on storage.objects for update to authenticated
  using (bucket_id = 'projetos' and (public.cda_eh_admin() or (storage.foldername(name))[1] in (select public.cda_minhas_empresas())));
drop policy if exists "projetos_apagar" on storage.objects;
create policy "projetos_apagar" on storage.objects for delete to authenticated
  using (bucket_id = 'projetos' and (public.cda_eh_admin() or (storage.foldername(name))[1] in (select public.cda_minhas_empresas())));

-- 8) funções da tela de Configurações
-- administrador: lista de empresas
create or replace function cda_admin_empresas() returns table (empresa_id text, pessoas bigint)
language plpgsql stable security definer set search_path = public as $$
begin
  if not cda_eh_admin() then raise exception 'Somente o administrador'; end if;
  return query select e.emp, (select count(*) from cda_membros m where m.empresa_id = e.emp)
    from (select d.empresa_id as emp from cda_dados d union select m.empresa_id from cda_membros m) e order by 1;
end $$;

-- administrador: liga uma conta (já criada em Authentication → Users) a uma empresa como gerente ou usuário
create or replace function cda_admin_vincular(p_email text, p_emp text, p_papel text) returns text
language plpgsql security definer set search_path = public as $$
declare u uuid;
begin
  if not cda_eh_admin() then raise exception 'Somente o administrador'; end if;
  if p_papel not in ('gerente','usuario') then raise exception 'Papel inválido'; end if;
  if coalesce(trim(p_emp),'') = '' then raise exception 'Informe a empresa'; end if;
  select id into u from auth.users where lower(email) = lower(trim(p_email));
  if u is null then raise exception 'Não existe conta com o e-mail %. Crie antes em Authentication → Users → Add user.', p_email; end if;
  insert into cda_membros (user_id, empresa_id, papel) values (u, trim(p_emp), p_papel)
  on conflict (user_id, empresa_id) do update set papel = excluded.papel;
  return 'ok';
end $$;

-- administrador: tira o acesso de alguém a uma empresa
create or replace function cda_admin_desvincular(p_user uuid, p_emp text) returns text
language plpgsql security definer set search_path = public as $$
begin
  if not cda_eh_admin() then raise exception 'Somente o administrador'; end if;
  delete from cda_membros where user_id = p_user and empresa_id = p_emp;
  return 'ok';
end $$;

-- gerente (da empresa) e administrador: lista das pessoas com e-mail, papel e liberações
create or replace function cda_membros_lista(p_emp text) returns table (user_id uuid, empresa_id text, email text, papel text, abas text[], poderes text[])
language plpgsql stable security definer set search_path = public as $$
begin
  if p_emp is null then
    if not cda_eh_admin() then raise exception 'Somente o administrador'; end if;
    return query select m.user_id, m.empresa_id, u.email::text, m.papel, m.abas, m.poderes
      from cda_membros m join auth.users u on u.id = m.user_id order by m.empresa_id, m.papel, u.email;
  else
    if not cda_sou_gerente(p_emp) then raise exception 'Somente o gerente da empresa'; end if;
    return query select m.user_id, m.empresa_id, u.email::text, m.papel, m.abas, m.poderes
      from cda_membros m join auth.users u on u.id = m.user_id where m.empresa_id = p_emp order by m.papel, u.email;
  end if;
end $$;

-- gerente: define as guias e permissões de um usuário da empresa (gerente não altera outro gerente)
create or replace function cda_definir_acesso(p_user uuid, p_emp text, p_abas text[], p_poderes text[]) returns text
language plpgsql security definer set search_path = public as $$
begin
  if not cda_sou_gerente(p_emp) then raise exception 'Somente o gerente da empresa'; end if;
  if not cda_eh_admin() and exists (select 1 from cda_membros where user_id = p_user and empresa_id = p_emp and papel = 'gerente') then
    raise exception 'O acesso de um gerente só o administrador altera'; end if;
  update cda_membros set abas = coalesce(p_abas,'{}'), poderes = coalesce(p_poderes,'{}') where user_id = p_user and empresa_id = p_emp;
  if not found then raise exception 'Pessoa não encontrada nesta empresa'; end if;
  return 'ok';
end $$;

revoke all on function cda_admin_empresas(), cda_admin_vincular(text,text,text), cda_admin_desvincular(uuid,text),
  cda_membros_lista(text), cda_definir_acesso(uuid,text,text[],text[]) from public, anon;
grant execute on function cda_admin_empresas(), cda_admin_vincular(text,text,text), cda_admin_desvincular(uuid,text),
  cda_membros_lista(text), cda_definir_acesso(uuid,text,text[],text[]) to authenticated;

-- 9) torne-se administrador: troque o e-mail abaixo pelo SEU e rode (só uma vez)
-- insert into cda_admins (user_id) select id from auth.users where email = 'SEU-EMAIL@exemplo.com' on conflict do nothing;
