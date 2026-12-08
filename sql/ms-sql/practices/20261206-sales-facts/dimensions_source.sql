
with 
-- Список единиц измерения
cte_ranges as
(
    select 
        t3.ID as external_id,
        t3.[description] as name, 
        t3.portionrate as factor,
        t1.ID as base_size_id,
        t1.[Description] as base_name,
        t2.id as group_base_id,
        t2.Description as group_name
    from [dbo].[bm_classifierSizes] as t1
    inner join bm_classifierSizesGroup as t2 on t1.GroupID = t2.ID
    inner join [size] as t3 on t3.BaseSizeID = t1.ID
    where
        -- Есть в продуктах
        exists (
            select 1 from product as tt
                where tt.SizeID = t3.ID and tt.IsUse = 1
                )
),
-- Категории
cte_categories as 
(
        select 
            -- Внешний код
            t1.id as external_id ,
            -- Наименование
            t1.[description] as name, 
            -- Код связанной группы
            t1.ParentID as group_id,
            -- Наименование связанной группы
            t2.[description] as group_name
        from category as t1
        left join category as t2 on t1.ParentID = t2.Id
),
-- Места хранения
cte_storages as 
(
      select 
         id as external_id,
         [description] as name
      from storages
),
-- Список продуктов
cte_products as 
(
      select 
          id as external_id,
          [description] as name
      from product

),
-- Список постащиков
cte_vendors as 
(
      select 
        t1.id as external_id,
        t1.clientid + ' (' + t1.firstname + ')' as name,
        t2.[description] as group_name,
        t2.vendorgroupid as group_id
       from vendors as t1
      inner join vendorgroup as t2 on t1.clientgroup = t2.vendorgroupid
),
-- Список организаций
cte_companies as
(
     select 
         ID as external_id,
         CompanyName as name
     from bm_Companies t1
),
cte_personnel as
(
   select 
         personid as external_id,
         ltrim( rtrim (   coalesce( lastname, '') + ' ' + coalesce(firstname, '') + ' ' + coalesce( middlename, '' ) )) as name
   from personnel
)
-- Формируем перенос данных
select 
   ' insert into dim_ranges(external_id, name, factor, base_size_id, base_name, group_base_id, group_name) values (' +
   CAST(external_id as varchar(max)) + ',''' +
   name + ''',' +
   CAST(  factor as varchar(max)) + ',' +
   CAST( base_size_id as varchar(max)) + ',''' +
   base_name + ''',' +
   CAST( group_base_id as varchar(max) ) + ',''' +
   group_name + ''');'
from   cte_ranges

union all


select 
    ' insert into dim_categories( external_id, name, group_id, group_name ) values (' +
    CAST(external_id as varchar(max)) + ',''' +
    name + ''',' +  
    case when coalesce(group_id,0) = 0 then 'null' else '''' + CAST(group_id as varchar(max)) + '''' end + ',' +
    case when coalesce(group_id,0) = 0  then 'null' else '''' + group_name + '''' end +
    ');'
from cte_categories

union all


select 
   ' insert into dim_storages (external_id, name) values (' + CAST(external_id as varchar(max)) + ',''' + name + ''');'
from  cte_storages

union all


select 
   ' insert into dim_products (external_id, name) values (' + CAST(external_id as varchar(max)) + ',''' + name + ''');'
from  cte_products

union all

select 
   ' insert into dim_vendors (external_id, name, group_id, group_name) values (' +
   CAST(external_id as varchar(max)) + ',''' +
   name + ''',' +
   CAST(group_id as varchar(max)) + ',''' +
   group_name + ''');'
from     cte_vendors

union all

select 
      ' insert into dim_companies(external_id, name) values (' +
         CAST(external_id as varchar(max)) + ',''' +
          name + ''');'
from cte_companies

union all

select 
      ' insert into dim_employees(external_id, name) values (' +
         CAST(external_id as varchar(max)) + ',''' +
          name + ''');'
from cte_personnel

go
