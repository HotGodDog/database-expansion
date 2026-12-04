do $$
begin

    -- Очистка для повторного запуска

    begin

        drop table if exists fact_personnel cascade;
        drop table if exists fact_sales cascade;

        drop sequence if exists seq_fact_personnel cascade;
        drop sequence if exists seq_fact_sales cascade;

    end;



    -- Создание таблицы фактов продаж

    begin

        create sequence seq_fact_sales;
        comment on sequence seq_fact_sales is 'Счётчик внутренних кодов фактов продаж';

        create table fact_sales
        (
            id                  bigint default nextval('public.seq_fact_sales') not null,
            company_id          bigint not null,
            storage_id          bigint not null,
            product_id          bigint not null,
            product_group_id    bigint not null,
            measurement_unit_id bigint not null,
            ticket_number       bigint not null,
            ticket_date         timestamp not null,
            operation_name      text not null,
            quantity            numeric(18,4) not null,
            price               numeric(18,2) not null,
            amount              numeric(18,2) not null,
            date_add            timestamp default now(),
            time_id             bigint not null
        );
        alter sequence seq_fact_sales owned by fact_sales.id;
        comment on table fact_sales                         is 'Факт: строка товарного чека продажи или возврата';
        comment on column fact_sales.id                     is 'Код факта продажи';
        comment on column fact_sales.company_id             is 'Код организации (ресурс dim_companies)';
        comment on column fact_sales.storage_id             is 'Код склада продажи (ресурс dim_storages)';
        comment on column fact_sales.product_id             is 'Код проданного продукта (ресурс dim_products)';
        comment on column fact_sales.product_group_id       is 'Код категории продукта (ресурс dim_product_groups)';
        comment on column fact_sales.measurement_unit_id    is 'Код базовой единицы измерения (ресурс dim_measurement_units)';
        comment on column fact_sales.ticket_number          is 'Номер товарного чека в исходной базе MSSQL';
        comment on column fact_sales.ticket_date            is 'Дата и время товарного чека';
        comment on column fact_sales.operation_name         is 'Название операции из отчёта: продажа, возврат или другой тип операции';
        comment on column fact_sales.quantity               is 'Количество продукта в базовой единице измерения; отрицательное при возврате';
        comment on column fact_sales.price                  is 'Цена продажи за единицу продукта';
        comment on column fact_sales.amount                 is 'Сумма строки чека; отрицательная при возврате';
        comment on column fact_sales.date_add               is 'Дата вставки записи';
        comment on column fact_sales.time_id                is 'Код месяца продажи (ресурс dim_time)';


        exception when others then
            raise notice 'Ошибка при создании таблицы фактов продаж: %', SQLERRM;
            raise;
    end;



    -- Ключи и связи фактов продаж

    begin

        alter table fact_sales add constraint pk_fact_sales primary key (id);
        comment on constraint pk_fact_sales on fact_sales is 'Первичный ключ факта продажи';

        alter table fact_sales add constraint fk_fact_sales_company
            foreign key (company_id) references dim_companies (id);
        comment on constraint fk_fact_sales_company on fact_sales is 'Связь факта продажи с организацией';

        alter table fact_sales add constraint fk_fact_sales_storage
            foreign key (storage_id) references dim_storages (id);
        comment on constraint fk_fact_sales_storage on fact_sales is 'Связь факта продажи со складом';

        alter table fact_sales add constraint fk_fact_sales_product
            foreign key (product_id) references dim_products (id);
        comment on constraint fk_fact_sales_product on fact_sales is 'Связь факта продажи с продуктом';

        alter table fact_sales add constraint fk_fact_sales_product_group
            foreign key (product_group_id) references dim_product_groups (id);
        comment on constraint fk_fact_sales_product_group on fact_sales is 'Связь факта продажи с категорией продукта';

        alter table fact_sales add constraint fk_fact_sales_measurement_unit
            foreign key (measurement_unit_id) references dim_measurement_units (id);
        comment on constraint fk_fact_sales_measurement_unit on fact_sales is 'Связь факта продажи с базовой единицей измерения';
        
        alter table fact_sales add constraint fk_fact_sales_time
            foreign key (time_id) references dim_time (id);
        comment on constraint fk_fact_sales_time on fact_sales is 'Связь факта продажи с месяцем операции';


        exception when others then
            raise notice 'Ошибка при создании ключей и связей фактов продаж: %', SQLERRM;
            raise;
    end;



    -- Создание таблицы фактов персонала

    begin

        create sequence seq_fact_personnel;
        comment on sequence seq_fact_personnel is 'Счётчик внутренних кодов фактов работы персонала';

        create table fact_personnel
        (
            id                      bigint default nextval('public.seq_fact_personnel') not null,
            employee_id             bigint not null,
            job_external_id         integer not null,
            job_title               text not null,
            work_start              timestamp not null,
            work_end                timestamp,
            working_hours           numeric(10,2),
            is_manual_adjustment    boolean not null default false,
            date_add                timestamp default now(),
            time_id                 bigint not null
        );
        alter sequence seq_fact_personnel owned by fact_personnel.id;
        comment on table fact_personnel                         is 'Факт: смена сотрудника и её фактическая продолжительность';
        comment on column fact_personnel.id                     is 'Код факта работы персонала';
        comment on column fact_personnel.employee_id            is 'Код сотрудника (ресурс dim_employees)';
        comment on column fact_personnel.job_external_id        is 'Код должности JobID в исходной базе MSSQL';
        comment on column fact_personnel.job_title              is 'Название должности из отчёта о работе персонала';
        comment on column fact_personnel.work_start             is 'Дата и время начала смены';
        comment on column fact_personnel.work_end               is 'Дата и время окончания смены; NULL для открытой смены';
        comment on column fact_personnel.working_hours          is 'Фактическая продолжительность смены в часах с учётом ручной корректировки';
        comment on column fact_personnel.is_manual_adjustment   is 'Признак ручной корректировки продолжительности смены';
        comment on column fact_personnel.date_add               is 'Дата вставки записи';
        comment on column fact_personnel.time_id                is 'Код месяца начала смены (ресурс dim_time)';


        exception when others then
            raise notice 'Ошибка при создании таблицы фактов персонала: %', SQLERRM;
            raise;
    end;



    -- Ключи, связи и ограничения фактов персонала

    begin

        alter table fact_personnel add constraint pk_fact_personnel primary key (id);
        comment on constraint pk_fact_personnel on fact_personnel is 'Первичный ключ факта работы персонала';

        alter table fact_personnel add constraint fk_fact_personnel_employee
            foreign key (employee_id) references dim_employees (id);
        comment on constraint fk_fact_personnel_employee on fact_personnel is 'Связь факта работы персонала с сотрудником';

        alter table fact_personnel add constraint chk_fact_personnel_work_period
            check (work_end is null or work_end >= work_start);
        comment on constraint chk_fact_personnel_work_period on fact_personnel is 'Окончание смены не может быть раньше её начала';

        alter table fact_personnel add constraint chk_fact_personnel_working_hours
            check (working_hours is null or working_hours >= 0);
        comment on constraint chk_fact_personnel_working_hours on fact_personnel is 'Продолжительность смены не может быть отрицательной';
        
        alter table fact_personnel add constraint fk_fact_personnel_time
            foreign key (time_id) references dim_time (id);
        comment on constraint fk_fact_personnel_time on fact_personnel is 'Связь факта работы персонала с месяцем начала смены';


        exception when others then
            raise notice 'Ошибка при создании ключей и ограничений фактов персонала: %', SQLERRM;
            raise;
    end;

end $$;