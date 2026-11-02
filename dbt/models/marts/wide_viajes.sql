-- Una fila por viaje válido, con su zona de subida y el clima de su hora.
{{ config(
    materialized='table',
    partition_by={
      'field': 'fecha_subida',
      'data_type': 'date',
      'granularity': 'day'
    },
    cluster_by=['borough', 'pickup_location_id']
) }}

with viajes_validos as (
    select *
    from {{ ref('stg_viajes') }}
    where es_valido
),

zonas as (
    select * from {{ ref('stg_zonas') }}
),

clima as (
    select * from {{ ref('stg_clima') }}
)

select
    v.viaje_id,
    date(v.pickup_datetime) as fecha_subida,
    v.pickup_datetime,
    v.dropoff_datetime,
    v.vendor_id,
    v.passenger_count,
    v.trip_distance,
    v.pickup_location_id,
    z.zone_name as pickup_zone,
    z.borough,
    v.dropoff_location_id,
    v.payment_type,
    v.fare_amount,
    v.tip_amount,
    v.total_amount,
    c.precipitacion_mm,
    coalesce(c.precipitacion_mm > 0, false) as hora_con_lluvia
from viajes_validos as v
-- inner join: aplica la regla "la zona de subida existe en la tabla de zonas"
inner join zonas as z
    on z.zone_id = v.pickup_location_id
-- left join: se toma la medición de la hora de subida (14:35 → 14:00)
left join clima as c
    on c.fecha_hora = datetime_trunc(v.pickup_datetime, hour)
