-- Sin la geometría (zone_geom), las filas repetidas de las zonas 56 y 103
-- quedan idénticas y el distinct deja una por zona.
-- zone_id viene como texto: se convierte a entero para que coincida
-- con pickup_location_id de los viajes.
select distinct
    cast(zone_id as int64) as zone_id,
    zone_name,
    borough
from {{ source('nyc_taxi', 'taxi_zone_geom') }}
