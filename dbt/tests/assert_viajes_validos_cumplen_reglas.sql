-- Todo viaje de wide_viajes tiene que cumplir la definición de viaje válido.
-- El test devuelve los que no la cumplen: si devuelve alguno, falla.
select
    viaje_id,
    pickup_datetime,
    dropoff_datetime,
    fare_amount,
    trip_distance
from {{ ref('wide_viajes') }}
where fecha_subida not between date '2026-09-14' and date '2026-10-11'
   or dropoff_datetime <= pickup_datetime
   or fare_amount <= 0
   or trip_distance <= 0
