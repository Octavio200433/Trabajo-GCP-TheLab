-- Cada hora del período tiene que tener su medición de clima.
-- Si faltara una, los viajes de esa hora quedarían como "sin lluvia" en silencio.
-- Devuelve las horas que faltan: si devuelve alguna, falla.
with horas_esperadas as (
    select datetime(hora) as fecha_hora
    from unnest(generate_timestamp_array(
        timestamp '2026-09-14 00:00:00',
        timestamp '2026-10-11 23:00:00',
        interval 1 hour
    )) as hora
)

select e.fecha_hora
from horas_esperadas as e
left join {{ ref('stg_clima') }} as c
    on c.fecha_hora = e.fecha_hora
where c.fecha_hora is null
