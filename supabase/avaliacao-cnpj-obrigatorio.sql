-- AvaliaTrabalho: CNPJ obrigatório para inserir avaliação (exceção: conta do responsável).
-- Rodar no Supabase SQL Editor (projeto avalia-trabalho).
-- Mantém e-mail confirmado + forma, e exige dados.cnpj com 14 dígitos,
-- salvo quando o e-mail do JWT é o da conta do responsável (comparado por hash).

do $$
declare p record;
begin
  for p in select policyname from pg_policies
           where schemaname='public' and tablename='avaliacoes' and cmd='INSERT'
  loop
    execute format('drop policy %I on public.avaliacoes', p.policyname);
  end loop;
end $$;

create policy "avaliacoes_insert_email_confirmado_cnpj"
  on public.avaliacoes for insert to authenticated
  with check (
    public.email_confirmado_jwt()
    and id = dados ->> 'id'
    and coalesce(dados ->> 'nota', '') ~ '^[1-5]$'
    and length(coalesce(dados ->> 'empresa', '')) >= 2
    and length(coalesce(dados ->> 'positivos', '')) >= 5
    and length(coalesce(dados ->> 'negativos', '')) >= 5
    and (
      coalesce(dados ->> 'cnpj', '') ~ '^[0-9]{14}$'
      or encode(sha256(convert_to(lower(public.email_jwt()), 'UTF8')), 'hex')
         = '616c4b174ca6373f818c7c05d5968f6062e38e666801ee8d4837b0e7028a6583'
    )
  );
