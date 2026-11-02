with sin_duplicados as (
    -- Dos filas son el mismo viaje si coinciden en todas sus columnas.
    select distinct *
    from {{ source('tp_raw', 'viajes') }}
),

tipado as (
    select
        -- Huella de la fila completa: identifica cada viaje.
        farm_fingerprint(to_json_string(sin_duplicados)) as viaje_id,
        vendor_id,
        pickup_datetime,
        -- El vendor 1 manda la bajada como dd/mm/aaaa; el resto, como aaaa-mm-dd.
        coalesce(
            safe.parse_datetime('%Y-%m-%d %H:%M:%S', dropoff_datetime),
            safe.parse_datetime('%d/%m/%Y %H:%M:%S', dropoff_datetime)
        ) as dropoff_datetime,
        passenger_count,
        trip_distance,
        pickup_location_id,
        dropoff_location_id,
        payment_type,
        fare_amount,
        tip_amount,
        total_amount
    from sin_duplicados
)

select
    *,
    -- Reglas de viaje válido que se resuelven mirando la fila sola.
    -- Las filas inválidas se marcan, no se borran: el filtro se aplica en marts,
    -- junto con la regla de la zona, que necesita la tabla de zonas.
    coalesce(
        date(pickup_datetime) between date '2026-09-14' and date '2026-10-11'
        and dropoff_datetime > pickup_datetime
        and fare_amount > 0
        and trip_distance > 0,
        false
    ) as es_valido
from tipado
