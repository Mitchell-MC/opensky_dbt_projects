select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select queried_airport
from DATAEXPERT_STUDENT.HITESH.OPENSKY_DEPARTURES
where queried_airport is null



      
    ) dbt_internal_test