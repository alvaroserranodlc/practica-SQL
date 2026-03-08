-- Enunciado 1
  
  select
  	count(*) as total
  from flights;
  
 	-- Hay 1209 registros en total
  
  select
  	count(distinct(unique_identifier)) as vuelos_distintos
  from flights;
 
	-- Hay 266 vuelos distintos
	
  select
  	count(*)
  from (	
  	select
  		unique_identifier
  	from flights
  	group by unique_identifier
  	having count(*) > 1
  ) as vuelos_mas1;
  
    -- Hay 250 vuelos que tienen mas de un registro
  

-- Enunciado 2
 
 	select
 		*
 	from flights
 	where unique_identifier = 'IB-107-20240122-MAD-JFK';
 	
 	select
 		*
 	from flights
 	where unique_identifier = 'KL-106-20240218-AMS-BCN';
 	
 	-- Se observa que el sistema genera actualizaciones periódicos cada 6 horas (un registro nuevo con distino updated_at cada 6h). Por tanto, el número de registros por vuelo depende de cuánto tiempo esté activo en el sistema.
 	
 -- Enunciado 3
 
 	select
 		unique_identifier,
 		count(distinct created_at)
 	from flights
 	group by 1;
 	
 	select
 		unique_identifier,
 		created_at
 	from flights
 	group by 1,2
 	having created_at is null;
 	
 	-- Hay 266 vuelos diferentes pero 43 con created_at nulo.
    
 	select	
 	 distinct(unique_identifier)
 	from flights
 	where updated_at >= created_at;
 	
 	-- De Los que no son nulos en la columna created_at todos cumplen que updated_at es igual o mayor a created_at
 	
 	-- En resumen, los datos son consistentes y coherentes en el tiempo, pero existe un problema de completitud porque hay 43 vuelos sin valor en el campo created_at.
 	
 	
 -- Enunciado 4
 	
 	with flights_limpia as(
 		select
 			*,
 			row_number() over(partition by unique_identifier order by updated_at desc nulls last) as rn
 		from flights
), flights_final as(
 		select 
 			*
 		from flights_limpia
 		where rn = 1
)
 	select 
 			*
 	from flights_final;
 		
 	-- La vista sobre la que realizaré los demas ejercicios será esta en la que filtro por rn=1 para tener el dato mas reciente de updated_at. He decidido no filtrar los updated_at nulos para mantener la integridad. Como en algunos casos toma el rn=1 el null. Uso nulls last para que, en caso de existir actualizaciones reales, el valor NULL no se posicione el primero por defecto en la ordenación.
 	
 	
 		
 -- Enunciado 5
 
 with flights_limpia as(
 		select
 			*,
 			row_number() over(partition by unique_identifier order by updated_at desc nulls last) as rn
 		from flights
), flights_final as(
 		select 
 			*
 		from flights_limpia
 		where rn = 1
)
	select
 		flight_row_id,
  		unique_identifier,
 	 	coalesce (local_departure, created_at) as effective_local_departure,
  		coalesce (local_actual_departure, local_departure, created_at) as effective_local_actual_departure,
  		local_arrival,
  		local_actual_arrival,
  		gmt_departure,
 		gmt_actual_departure,
  		gmt_arrival,
  		gmt_actual_arrival,
  		departure_airport,
  		arrival_airport,
  		airline_code,
  		delay_mins,
  		arrival_status,
  		created_at,
  		updated_at
 	from flights_final;
 	
 	-- A partir de la CTE del enunciado 4, se han reemplazado las columnas originales por sus versiones reconstruidas mediante la función COALESCE
 	
 	
 -- Enuciado 6
  with flights_limpia as(
 		select
 			*,
 			row_number() over(partition by unique_identifier order by updated_at desc nulls last) as rn
 		from flights
), flights_final as(
 		select 
 			*
 		from flights_limpia
 		where rn = 1 
)
 select
 	coalesce(arrival_status, 'NA'),
 	count(unique_identifier)
 from flights_final
 group by arrival_status
 order by count(unique_identifier) desc;
 
   -- DY (Delayed), OT (On time), EY (Early), NS (No Show), 6 (Cancelled) y 7 sin información.
   
   
   -- Enunciado 7
   
   
     with flights_limpia as(
 		select
 			*,
 			row_number() over(partition by unique_identifier order by updated_at desc nulls last) as rn
 		from flights
	), flights_final as(
 		select 
 			*
 		from flights_limpia
 		where rn = 1 
	 )
 	select
 		airp.country
 	from flights_final
 	inner join airports as airp
 	on departure_airport = airp.airport_code
 	group by airp.country;
 	
 	-- Lista de paises de donde salen los vuelos
 	
     with flights_limpia as(
 		select
 			*,
 			row_number() over(partition by unique_identifier order by updated_at desc nulls last) as rn
 		from flights
	), flights_final as(
 		select 
 			*
 		from flights_limpia
 		where rn = 1 
	) 	
	/*select
    	airp.country as country,
    	count(unique_identifier) as total_vuelos
	from flights_final as fli
	inner join airports as airp
    on fli.departure_airport = airp.airport_code
	group by airp.country
	order by total_vuelos desc;*/
	
 	select
    	coalesce(airp.country, 'Otros aeropuertos no incluidos en airports') as country,
    	count(unique_identifier) as total_vuelos
	from flights_final as fli
	left join airports as airp
    on fli.departure_airport = airp.airport_code
	group by airp.country
	order by total_vuelos desc;
	
	-- Cuantos vuelos sale de cada pais, al principio como se puede ver hice inner join pero se perdian 43 vuelos por no estar en la tabla de airports 


 -- Enunciado 8
 	
 	
    with flights_limpia as(
 		select
 			*,
 			row_number() over(partition by unique_identifier order by updated_at desc nulls last) as rn
 		from flights
	), flights_final as(
 		select 
 			*
 		from flights_limpia
 		where rn = 1 
	) 	
	
	select
  		coalesce(airp.country, 'Otros aeropuertos no incluidos en airports') as country,
 		round(avg(fli.delay_mins)) as avg_delay_mins
	from flights_final as fli
	left join airports as airp
  	on fli.departure_airport = airp.airport_code
	where fli.delay_mins >= 0
	group by country
	order by avg_delay_mins desc;
	
	
	-- Delay medio por pais excluyendo los delay negativos (vuelos adelantados)
 	
 	
 	with flights_limpia as(
 		select
 			*,
 			row_number() over(partition by unique_identifier order by updated_at desc nulls last) as rn
 		from flights
), flights_final as(
 		select 
 			*
 		from flights_limpia
 		where rn = 1 
)
	select
  		coalesce(airp.country, 'Otros aeropuertos no incluidos en airports') as country,
 		coalesce(arrival_status, 'NA') as status,
 		count(*)
	from flights_final as fli
	left join airports as airp
  	on fli.departure_airport = airp.airport_code
	group by 1,2
	order by 1,3 desc;
	
	-- Estados de vuelo por país
	
	
 -- Enunciado 9
 
 		with flights_limpia as(
 		select
 			*,
 			row_number() over(partition by unique_identifier order by updated_at desc nulls last) as rn,
 			extract(month from updated_at) as month
 		from flights
), flights_final as(
 		select 
 			*
 		from flights_limpia
 		where rn = 1 
) 	


 	select
  		coalesce(arrival_status, 'NA') as status,
  		coalesce(airp.country, 'Otros aeropuertos no incluidos en airports') as country,
 		case
 			when month in (12,1,2) then 'Invierno'
 			when month in (3,4,5) then 'Primavera'
 			when month in (6,7,8) then 'Verano'
 			Else 'Otoño'
 		end as season,
 		count(*) as total_vuelos
	from flights_final as fli
	left join airports as airp
  	on fli.departure_airport = airp.airport_code
	group by 1,2,3
	order by 2,3,4 desc;

	-- El estado de vuelo por país y por época del año
	
	with flights_limpia as(
 		select
 			*,
 			row_number() over(partition by unique_identifier order by updated_at desc nulls last) as rn,
 			extract(month from updated_at) as month
 		from flights
), flights_final as(
 		select 
 			*
 		from flights_limpia
 		where rn = 1 
) 	
	
	select
  		case
 			when month in (12,1,2) then 'Invierno'
 			when month in (3,4,5) then 'Primavera'
 			when month in (6,7,8) then 'Verano'
 			Else 'Otoño'
 		end as season,
 		coalesce(airp.country, 'Otros aeropuertos no incluidos en airports') as country,
 		round(avg(fli.delay_mins)) as avg_delay_mins
	from flights_final as fli
	left join airports as airp
  	on fli.departure_airport = airp.airport_code
	where fli.delay_mins >= 0
	group by 1,2
	order by 1,2,3 desc;
	
	-- Analizamos si la estaciones del año impactan en el delay medio por país de los vuelos
 
 -- Enunciado 10
 
 with flights_pre as(
 		select
 			*,
 			LAG(updated_at) OVER (PARTITION BY unique_identifier ORDER BY updated_at nulls last) AS prev_updated_at
 		from flights
), flights_final as(
 		select 
 			*,
 			updated_at - prev_updated_at as intervalo
 		from flights_pre
)
 	select
    	departure_airport,
    	extract(hour from avg(intervalo)) as average_hours
	from flights_final
	where prev_updated_at is not null
	group by departure_airport;
	
	 -- Hago un CTE diferente añadiendo una función LAG que permite añadir en una columna contigua el registro anterior al de la misma fila para asi poder calcular la diferencia (intervalo)

 
 -- Enunciado 11
 
 with flights_limpia as(
 		select
 			*,
 			row_number() over(partition by unique_identifier order by updated_at desc nulls last) as rn
 		from flights
	), flights_final as(
 		select 
 			*
 		from flights_limpia
 		where rn = 1 
	), flights_consistent as(
			select
			*,
			concat(airline_code, '-', split_part(unique_identifier, '-', 2), '-', left(replace(cast(local_departure AS TEXT), '-', ''), 8), '-', departure_airport, '-', arrival_airport) as new_unique_identifier
		from flights_final
	)	

		select
			unique_identifier,
		 	case
		 		when unique_identifier = new_unique_identifier then 'consistent'
		 	else 'noconsistent'
		 	end as is_consistent
		from flights_consistent;
	
 		-- Creamos la columna is_consistent para analizar las consistencia del dato comparando unique_identifier y new_identifier (creado a partir de la concatenación de otras columnas)
	
	    with flights_limpia as(
 		select
 			*,
 			row_number() over(partition by unique_identifier order by updated_at desc nulls last) as rn
 		from flights
	), flights_final as(
 		select 
 			*
 		from flights_limpia
 		where rn = 1 
	), flights_consistent as(
			select
			*,
			concat(airline_code, '-', split_part(unique_identifier, '-', 2), '-', left(replace(cast(local_departure AS TEXT), '-', ''), 8), '-', departure_airport, '-', arrival_airport) as new_unique_identifier
		from flights_final
	),	
	
		flights_is_consistent as( 
		select
			*,
		 	case
		 		when unique_identifier = new_unique_identifier then 'consistent'
		 	else 'noconsistent'
		 	end as is_consistent
		from flights_consistent
	)
	  select
	  	count(is_consistent) as noconsistent
	  from flights_is_consistent
	  where is_consistent = 'noconsistent';
	  
	  	-- 15 vuelos no son consistentes
	  	
	   with flights_limpia as(
 		select
 			*,
 			row_number() over(partition by unique_identifier order by updated_at desc nulls last) as rn
 		from flights
	), flights_final as(
 		select 
 			*
 		from flights_limpia
 		where rn = 1 
	), flights_consistent as(
			select
			*,
			concat(airline_code, '-', split_part(unique_identifier, '-', 2), '-', left(replace(cast(local_departure AS TEXT), '-', ''), 8), '-', departure_airport, '-', arrival_airport) as new_unique_identifier
		from flights_final
	),	
	
		flights_is_consistent as( 
		select
			*,
		 	case
		 		when unique_identifier = new_unique_identifier then 'consistent'
		 	else 'noconsistent'
		 	end as is_consistent
		from flights_consistent
	)
	 select
	 	count(fli.unique_identifier) as total,
	 	al.name as airline
	 from flights_is_consistent as fli
	 inner join airlines as al
	 on fli.airline_code = al.airline_code
	 WHERE is_consistent = 'noconsistent'
	 group by al.name;
	 
	 	-- los 15 vuelos inconsistentes son de iberia