select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select name
from DATAEXPERT_STUDENT.HITESH.OPENSKY_AIRPORTS
where name is null



      
    ) dbt_internal_test