-- AvaliaTrabalho: só conta com e-mail confirmado pode inserir avaliação.
-- Rodar no Supabase SQL Editor (projeto avalia-trabalho).
-- Remove políticas de insert anônimo/público da tabela avaliacoes e cria insert só para authenticated.
do $$
declare p record;
begin
  for p in select policyname from pg_policies
           where schemaname='public' and tablename='avaliacoes' and cmd='INSERT'
  loop
    execute format('drop policy %I on public.avaliacoes', p.policyname);
  end loop;
end $$;
create policy "avaliacoes_insert_autenticado"
  on public.avaliacoes for insert to authenticated
  with check (true);
