select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select last_seen
from DATAEXPERT_STUDENT.HITESH.OPENSKY_FLIGHTS
where last_seen is null



      
    ) dbt_internal_test