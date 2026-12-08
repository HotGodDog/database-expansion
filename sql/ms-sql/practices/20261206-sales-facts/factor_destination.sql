-- Скрипт для создания таблиц фактов и временной шкалы
do $$
begin

  -- Удаление существующих структур
   begin
      drop sequence if exists seq_dim_periods cascade;
      drop table if exists dim_periods cascade;
      drop sequence if exists seq_dim_payment_types cascade;
      drop table if exists dim_payment_types cascade;
      drop sequence if exists seq_dim_transaction_types cascade;
      drop table if exists dim_transaction_types cascade;
      drop sequence if exists seq_fact_sales cascade;
      drop table if exists fact_sales cascade;
   end;



   -- Новая структура
   begin

      create sequence seq_dim_periods;
      create table dim_periods
      (
          id bigint primary key DEFAULT nextval('public.seq_dim_periods'),
          "year" integer not null,
          "month" integer not null,
          start_period timestamp not null,
          stop_period timestamp not null,
          "quarter" integer not null,
         date_add timestamp default now()
      );

      comment on table public.dim_periods is 'Ресурс: Временная шкала';
      comment on column public.dim_periods.start_period is 'Дата начала';
      comment on column public.dim_periods.stop_period is 'Дата окончание';
      comment on column public.dim_periods.quarter is 'Номер квартала';

   end;

   -- Переносим данные
   begin

      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2020,11,'2020-11-01 00:00:00','2020-11-30 23:59:59',4);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2020,12,'2020-12-01 00:00:00','2020-12-31 23:59:59',4);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2021,1,'2021-01-01 00:00:00','2021-01-31 23:59:59',1);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2021,2,'2021-02-01 00:00:00','2021-02-28 23:59:59',1);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2021,3,'2021-03-01 00:00:00','2021-03-31 23:59:59',1);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2021,4,'2021-04-01 00:00:00','2021-04-30 23:59:59',2);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2021,5,'2021-05-01 00:00:00','2021-05-31 23:59:59',2);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2021,6,'2021-06-01 00:00:00','2021-06-30 23:59:59',2);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2021,7,'2021-07-01 00:00:00','2021-07-31 23:59:59',3);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2021,8,'2021-08-01 00:00:00','2021-08-31 23:59:59',3);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2021,9,'2021-09-01 00:00:00','2021-09-30 23:59:59',3);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2021,10,'2021-10-01 00:00:00','2021-10-31 23:59:59',4);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2021,11,'2021-11-01 00:00:00','2021-11-30 23:59:59',4);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2021,12,'2021-12-01 00:00:00','2021-12-31 23:59:59',4);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2022,1,'2022-01-01 00:00:00','2022-01-31 23:59:59',1);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2022,2,'2022-02-01 00:00:00','2022-02-28 23:59:59',1);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2022,3,'2022-03-01 00:00:00','2022-03-31 23:59:59',1);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2022,4,'2022-04-01 00:00:00','2022-04-30 23:59:59',2);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2022,5,'2022-05-01 00:00:00','2022-05-31 23:59:59',2);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2022,6,'2022-06-01 00:00:00','2022-06-30 23:59:59',2);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2022,7,'2022-07-01 00:00:00','2022-07-31 23:59:59',3);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2022,8,'2022-08-01 00:00:00','2022-08-31 23:59:59',3);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2022,9,'2022-09-01 00:00:00','2022-09-30 23:59:59',3);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2022,10,'2022-10-01 00:00:00','2022-10-31 23:59:59',4);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2022,11,'2022-11-01 00:00:00','2022-11-30 23:59:59',4);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2022,12,'2022-12-01 00:00:00','2022-12-31 23:59:59',4);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2023,1,'2023-01-01 00:00:00','2023-01-31 23:59:59',1);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2023,2,'2023-02-01 00:00:00','2023-02-28 23:59:59',1);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2023,3,'2023-03-01 00:00:00','2023-03-31 23:59:59',1);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2023,4,'2023-04-01 00:00:00','2023-04-30 23:59:59',2);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2023,5,'2023-05-01 00:00:00','2023-05-31 23:59:59',2);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2023,6,'2023-06-01 00:00:00','2023-06-30 23:59:59',2);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2023,7,'2023-07-01 00:00:00','2023-07-31 23:59:59',3);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2023,8,'2023-08-01 00:00:00','2023-08-31 23:59:59',3);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2023,9,'2023-09-01 00:00:00','2023-09-30 23:59:59',3);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2023,10,'2023-10-01 00:00:00','2023-10-31 23:59:59',4);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2023,11,'2023-11-01 00:00:00','2023-11-30 23:59:59',4);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2023,12,'2023-12-01 00:00:00','2023-12-31 23:59:59',4);
      insert into dim_periods("year", "month", start_period, stop_period, "quarter") values (2024,1,'2024-01-01 00:00:00','2024-01-31 23:59:59',1);
   end;

   -- Типы оплат
   begin 
      create sequence seq_dim_payment_types;
      create table dim_payment_types
      (
         id bigint primary key DEFAULT nextval('public.seq_dim_payment_types'),
         external_id bigint not null,
         name text,
         date_add timestamp default now()
      );

      comment on table public.dim_payment_types is 'Ресурc: Тип оплат';
      
      insert into dim_payment_types(external_id, name) values (211, 'Наличные');
      insert into dim_payment_types(external_id, name) values (216, 'Безналичные');
      insert into dim_payment_types(external_id, name) values (218, 'Сдача');
   end;

   -- Типы операций
   begin
      create sequence seq_dim_transaction_types;
      create table dim_transaction_types
      (
         id bigint primary key DEFAULT nextval('public.seq_dim_transaction_types'),
         external_id bigint not null,
         name text,
         date_add timestamp default now()
      );

      comment on table public.dim_transaction_types is 'Ресурс: Типы операций';
   end;

   begin
      create sequence seq_fact_sales;
      create table fact_sales
      (
          id bigint primary key DEFAULT nextval('public.seq_fact_sales'),
          company_id bigint not null,
          period_id bigint not null,
          payment_type_id bigint not null,
          transaction_type_id bigint not null,
          amount float not null,
          discount_amount float not null,
          bank_commission float not null,
          ticket_count integer not null
      );

      comment on table public.fact_sales is 'Факты: Продажи';

      -- Формируем связи
     
		alter table fact_sales add constraint  fk_fact_sales_company_id 
		foreign key (company_id) 
		references dim_companies (id);

      alter table fact_sales add constraint  fk_fact_sales_period_id 
		foreign key (period_id) 
		references dim_periods (id);

      alter table fact_sales add constraint  fk_fact_sales_payment_type_id
		foreign key (payment_type_id) 
		references dim_payment_types (id);

      alter table fact_sales add constraint fk_fact_sales_transaction_type_id
            foreign key (transaction_type_id)
            references dim_transaction_types (id);

   end;

 end $$;  


