-- create database db2026;

do $$
begin

  begin
     drop table if exists dim_ranges cascade;
     drop sequence if exists  seq_dim_ranges cascade;
     drop table if exists dim_categories cascade;
     drop  sequence if exists seq_dim_categories cascade;
     drop table if exists dim_storages cascade;
     drop sequence if exists seq_dim_storages cascade;
     drop table if exists dim_products cascade;
     drop sequence if exists seq_dim_products cascade;
     drop table if exists dim_vendors cascade;
     drop sequence if exists seq_dim_vendors cascade;
     drop table if exists dim_companies cascade;
     drop sequence if exists seq_dim_companies cascade;
     drop table if exists dim_employees cascade;
     drop sequence if exists seq_dim_employees cascade;
  end;   

  -- Ресурс: единицы измерения
  begin

    create sequence seq_dim_ranges;
    create table dim_ranges
    (
        -- Внутрений код
        id bigint primary key DEFAULT nextval('public.seq_dim_ranges'),
        -- Внешний код
        external_id bigint,
        -- Наименование
        name text,
        -- Коэффициент пересчета
        factor float,
        -- Код базовой единицы
        base_size_id bigint,
        -- Наименование базовой единицы
        base_name text,
        -- Код группы базовой единицы
        group_base_id bigint,
        -- Название группы
        group_name text,
        -- Дата добавления
        date_add timestamp default now()
    );

    comment on table "dim_ranges" is 'Ресурс: Единицы измерения';
    comment on column public.dim_ranges.external_id is 'Внешний ключ';
    comment on column public.dim_ranges.factor is 'Коэффицент пересчета';

   -- Ресурс: Категории
   create sequence seq_dim_categories;
   create table dim_categories
   (
        -- Внутрений код
        id bigint primary key DEFAULT nextval('public.seq_dim_categories'),
        -- Внешний код
        external_id bigint,
        -- Наименование
        name text,
        -- Код группы
        group_id bigint,
        -- Название группы
        group_name text,
        -- Дата добавления
        date_add timestamp default now()
   );

   comment on table public.dim_categories is  'Ресурс: Категории';
   comment on column public.dim_categories.external_id is 'Внешний ключ';
 

  -- Ресурс: Склады
   create sequence seq_dim_storages;
   create table dim_storages(
        -- Внутрений код
        id bigint primary key DEFAULT nextval('public.seq_dim_storages'),
        -- Внешний код
        external_id bigint,
        -- Наименование
        name text,
        -- Дата добавления
        date_add timestamp default now()
   );

   comment on table public.dim_storages is 'Ресурс: Склады';
   comment on column public.dim_storages.external_id is 'Внешний ключ';

  
   -- Ресурс: Продукция
   create sequence seq_dim_products;
   create table dim_products
   (
          -- Внутрений код
        id bigint primary key DEFAULT nextval('public.seq_dim_products'),
        -- Внешний код
        external_id bigint,
        -- Наименование
        name text,
        -- Дата добавления
        date_add timestamp default now()
   );

   comment on table public.dim_products is 'Ресурс: Продукция';
   comment on column public.dim_products.external_id is 'Внешний код';


    -- Ресурс: Поставщики
   create sequence seq_dim_vendors;
   create table dim_vendors
   (
       id bigint primary key DEFAULT nextval('public.seq_dim_vendors'),
        -- Внешний код
        external_id bigint,
        -- Наименование
        name text,
        -- Код группы 
        group_id bigint,
        -- Название группы
        group_name text,
        -- Дата добавления
        date_add timestamp default now()
   );


   comment on table public.dim_vendors is 'Ресурс: Поставщики';
   comment on column  public.dim_vendors.external_id is 'Внешний ключ';

   -- Ресурс: Компании
   create sequence seq_dim_companies;
   create table dim_companies
   (
       id bigint primary key DEFAULT nextval('public.seq_dim_companies'),
        -- Внешний код
        external_id bigint,
        -- Наименование
        name text,
        date_add timestamp default now()
   );

   comment on table public.dim_companies is 'Ресурс: Организации';
   comment on column  public.dim_companies.external_id is 'Внешний ключ';

   -- Ресурс: Персонал
   create sequence seq_dim_employees;
   create table dim_employees
   (
       id bigint primary key DEFAULT nextval('public.seq_dim_employees'),
        -- Внешний код
        external_id bigint,
        -- Наименование
        name text,
        date_add timestamp default now()
   );

   comment on table public.dim_employees is 'Ресурс: Сотрудники';
   comment on column  public.dim_employees.external_id is 'Внешний ключ';

   
 end;

 -- Очистка данных
 begin
    
    delete from "public"."dim_categories";
    delete from "public"."dim_companies";
    delete from "public"."dim_products";
    delete from "public"."dim_ranges";
    delete from "public"."dim_storages";
    delete from "public"."dim_vendors";
    delete from "public"."dim_employees";

 end;



end $$;



