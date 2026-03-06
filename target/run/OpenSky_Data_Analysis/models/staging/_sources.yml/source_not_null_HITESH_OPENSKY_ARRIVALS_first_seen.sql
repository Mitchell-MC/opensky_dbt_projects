select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select first_seen
from DATAEXPERT_STUDENT.HITESH.OPENSKY_ARRIVALS
where first_seen is null



      
    ) dbt_internal_test