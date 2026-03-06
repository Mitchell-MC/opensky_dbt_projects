
    
    

select
    icao as unique_field,
    count(*) as n_records

from DATAEXPERT_STUDENT.HITESH.OPENSKY_AIRPORTS
where icao is not null
group by icao
having count(*) > 1


