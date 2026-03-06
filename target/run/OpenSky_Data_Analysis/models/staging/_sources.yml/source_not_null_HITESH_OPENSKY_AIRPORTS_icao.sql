select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select icao
from DATAEXPERT_STUDENT.HITESH.OPENSKY_AIRPORTS
where icao is null



      
    ) dbt_internal_test