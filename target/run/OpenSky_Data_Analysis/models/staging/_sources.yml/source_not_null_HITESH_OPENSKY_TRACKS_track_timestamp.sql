select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select track_timestamp
from DATAEXPERT_STUDENT.HITESH.OPENSKY_TRACKS
where track_timestamp is null



      
    ) dbt_internal_test