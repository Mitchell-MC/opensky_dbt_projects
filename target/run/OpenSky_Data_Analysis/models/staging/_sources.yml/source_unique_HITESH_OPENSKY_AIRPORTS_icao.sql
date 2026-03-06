select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    

select
    icao as unique_field,
    count(*) as n_records

from DATAEXPERT_STUDENT.HITESH.OPENSKY_AIRPORTS
where icao is not null
group by icao
having count(*) > 1



      
    ) dbt_internal_test