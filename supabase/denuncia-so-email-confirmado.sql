-- Denúncias (e demais inserts em denuncias): só authenticated com e-mail confirmado.
do $$
declare p record;
begin
  for p in select policyname from pg_policies
           where schemaname='public' and tablename='denuncias' and cmd='INSERT'
  loop
    execute format('drop policy %I on public.denuncias', p.policyname);
  end loop;
end $$;
create policy "denuncias_insert_email_confirmado"
  on public.denuncias for insert to authenticated
  with check (public.email_confirmado_jwt());
