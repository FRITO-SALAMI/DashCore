-- Cada cuenta ve solo lo suyo.
create function mi_consumo() returns numeric language plpgsql stable as $$
begin
  return (select coalesce(sum(litros), 0) from cargas where dueno = auth.uid());
end $$;
