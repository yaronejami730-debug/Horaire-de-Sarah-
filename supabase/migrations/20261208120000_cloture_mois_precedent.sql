-- Clôture = toujours un mois passé. Jamais de blocage de saisie.
--  1. La clôture ne bloque plus l'ajout / la modification / la suppression d'heures.
--  2. app_paid refuse le mois en cours et les mois futurs (heure de Paris).
--  3. Réouvre les mois clôturés par erreur (mois en cours ou futurs).

drop trigger if exists entries_guard on public.entries;
drop function if exists public.guard_paid_month();

create or replace function public.app_paid(p text, k text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v jsonb := pin_ok(p);
  courant text := to_char(now() at time zone 'Europe/Paris', 'YYYY-MM');
begin
  if v is not null then return v; end if;
  if k !~ '^\d{4}-(0[1-9]|1[0-2])$' then
    return jsonb_build_object('ok', false, 'error', 'Mois invalide.');
  end if;
  if k >= courant then
    return jsonb_build_object('ok', false, 'error', 'On ne clôture que le mois précédent, une fois qu''il est terminé.');
  end if;
  insert into months(month, statut, paye_le) values (k, 'paye', now())
  on conflict (month) do update set statut = 'paye', paye_le = now();
  return jsonb_build_object('ok', true);
exception when others then
  return jsonb_build_object('ok', false, 'error', sqlerrm);
end $$;

revoke all on function public.app_paid(text,text) from public;
grant execute on function public.app_paid(text,text) to anon;

delete from public.months
where month >= to_char(now() at time zone 'Europe/Paris', 'YYYY-MM');
