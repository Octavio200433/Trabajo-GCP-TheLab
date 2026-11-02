-- Las cuatro preguntas del TP, en una fila.
with viajes as (
    select * from {{ ref('wide_viajes') }}
),

zona_top_26_sep as (
    select pickup_location_id
    from viajes
    where fecha_subida = date '2026-09-26'
    group by pickup_location_id
    order by count(*) desc
    limit 1
)

select
    -- 1. ¿Cuántos viajes válidos hay?
    (select count(*) from viajes) as respuesta_1,
    -- 2. Suma del total_amount de los viajes válidos que suben en Manhattan.
    (select round(sum(total_amount), 2) from viajes
        where borough = 'Manhattan') as respuesta_2,
    -- 3. Zona de subida con más viajes válidos el sábado 26/09/2026.
    (select pickup_location_id from zona_top_26_sep) as respuesta_3,
    -- 4. Viajes válidos que empezaron en una hora con lluvia.
    (select countif(hora_con_lluvia) from viajes) as respuesta_4
