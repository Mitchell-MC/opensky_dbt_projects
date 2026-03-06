select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select start_time
from DATAEXPERT_STUDENT.HITESH.OPENSKY_TRACKS
where start_time is null



      
    ) dbt_internal_test