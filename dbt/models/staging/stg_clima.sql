-- Cuatro horas vienen repetidas, con todas las columnas iguales.
-- El distinct deja una fila por hora.
select distinct
    fecha_hora,
    temperatura_c,
    precipitacion_mm,
    viento_kmh,
    codigo_clima
from {{ source('tp_raw', 'clima') }}
