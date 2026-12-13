-- Pas de rappel par mail (Brevo) le vendredi, le samedi et le dimanche : Sarah ne travaille pas ces jours-là.
-- Le cron tourne en UTC (19h30 / 20h30 UTC = 21h30 Paris, même jour) : 1-4 = lundi → jeudi.
select cron.unschedule('rappel-quotidien');
select cron.schedule('rappel-quotidien', '30 19,20 * * 1-4', $$select public.rappel_quotidien()$$);
