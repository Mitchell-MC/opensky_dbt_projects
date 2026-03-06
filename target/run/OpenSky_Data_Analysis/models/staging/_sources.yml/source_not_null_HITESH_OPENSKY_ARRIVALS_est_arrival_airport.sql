select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select est_arrival_airport
from DATAEXPERT_STUDENT.HITESH.OPENSKY_ARRIVALS
where est_arrival_airport is null



      
    ) dbt_internal_test