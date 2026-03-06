select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select est_departure_airport
from DATAEXPERT_STUDENT.HITESH.OPENSKY_DEPARTURES
where est_departure_airport is null



      
    ) dbt_internal_test