# Trabajo práctico integrador

Ingeniería y Análisis de Datos en Google Cloud - UTN FRRo y TheLab Technology

## Partición y clustering

La partición y el clustering están declarados en el `config()` del modelo `wide_viajes` (`dbt/models/marts/wide_viajes.sql`), que es la tabla con un registro por viaje válido y de donde salen las cuatro respuestas.

La tabla está particionada por día sobre `fecha_subida`. Elegí la fecha de subida porque es la que se usa para definir si un viaje es válido (tiene que estar entre el 14 de septiembre y el 11 de octubre) y también es la que filtran las consultas, por ejemplo la pregunta 3 que pide un solo día. De esta forma una consulta sobre un día lee una sola partición de las 28 y eso ya se ve en el estimador antes de ejecutarla. Además cada día nuevo de viajes queda en su propia partición, que se puede vencer o reemplazar sin tocar el resto.

Hay que aclarar que la tabla es chica (unos 47 MB) y cada partición queda muy lejos del tamaño a partir del cual Google recomienda particionar. Igual la particioné porque lo pide la consigna y porque una tabla de viajes crece todos los días, así que el diseño ya queda preparado para cuando el volumen lo justifique.

Para el clustering usé `borough` y `pickup_location_id`, en ese orden. Son las columnas que usan las preguntas para filtrar o agrupar: la 2 filtra por Manhattan y la 3 agrupa por zona de subida. Puse primero el borough porque cada zona pertenece a un solo distrito, entonces la tabla queda ordenada por distrito y dentro de cada distrito por zona. A diferencia de la partición, el ahorro del clustering no se ve en el estimador sino después, en los bytes facturados.

En los demás modelos no declaré partición ni clustering. Los de staging son views y una view no se puede particionar, y `respuestas` tiene una sola fila, así que no hay nada para descartar.

## Decisión de diseño

La decisión que tomé fue marcar los viajes inválidos en staging en vez de borrarlos ahí, y hacer el filtro recién en marts.

En `stg_viajes` quedan los 398.001 viajes (ya sin duplicados) con una columna `es_valido` que junta las cuatro reglas que se pueden evaluar con la fila sola: que la subida esté dentro del período, que la bajada sea posterior a la subida, que la tarifa sea mayor a cero y que la distancia sea mayor a cero. Después, en `wide_viajes`, me quedo solo con los que tienen `es_valido` en true y aplico la quinta regla (que la zona de subida exista) con un inner join contra `stg_zonas`.

La alternativa que descarté era filtrar directamente en `stg_viajes` con un where. La descarté por dos motivos. El primero es que la regla de la zona necesita cruzar los viajes con otra fuente, y en staging cada fuente se limpia por separado, así que esa regla no podía ir ahí. Si filtraba en staging, la definición de viaje válido iba a quedar repartida entre dos capas de todas formas. El segundo es que marcando las filas puedo ver qué se descarta y por qué sin tener que volver a raw. Gracias a eso vi que los 5.391 viajes del vendor 7 tienen la hora de bajada igual a la de subida, por lo que ninguno es válido. Si hubiera filtrado en staging esas filas se habrían perdido sin que me diera cuenta.

La contra de esta decisión es que cualquier mart nuevo que lea de `stg_viajes` tiene que acordarse de filtrar por `es_valido`. Para cubrir eso agregué el test singular `assert_viajes_validos_cumplen_reglas`, que falla si en `wide_viajes` aparece algún viaje que no cumpla las reglas.
