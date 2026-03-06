select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select snapshot_time
from DATAEXPERT_STUDENT.HITESH.OPENSKY_STATE_VECTORS
where snapshot_time is null



      
    ) dbt_internal_test