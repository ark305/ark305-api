-- Keep the existing recorded_at when a provider transitions off-duty without a new GPS fix,
-- so stale coordinates are never marked fresh by an off-duty update.
create or replace function tracking_private.stamp_location() returns trigger
  language plpgsql set search_path = '' as $$
begin
  if tg_op = 'UPDATE'
    and not new.on_duty
    and new.latitude is not distinct from old.latitude
    and new.longitude is not distinct from old.longitude
    and new.accuracy_m is not distinct from old.accuracy_m then
    new.recorded_at := old.recorded_at;
  else
    new.recorded_at := now();
  end if;
  return new;
end;
$$;
