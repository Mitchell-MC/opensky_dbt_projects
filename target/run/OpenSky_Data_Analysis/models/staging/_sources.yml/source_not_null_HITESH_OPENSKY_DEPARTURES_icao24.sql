select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select icao24
from DATAEXPERT_STUDENT.HITESH.OPENSKY_DEPARTURES
where icao24 is null



      
    ) dbt_internal_test