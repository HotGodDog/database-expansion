do $$
begin

    -- Очистка для повторного запуска

    begin

        drop table if exists fact_personnel cascade;
        drop table if exists fact_sales cascade;
        drop table if exists dim_jobs cascade;
        drop table if exists dim_payment_types cascade;

        drop sequence if exists seq_fact_personnel cascade;
        drop sequence if exists seq_fact_sales cascade;
        drop sequence if exists seq_dim_jobs cascade;
        drop sequence if exists seq_dim_payment_types cascade;

    end;



        -- Недостающий ресурс должностей

    begin

        create sequence seq_dim_jobs;
        comment on sequence seq_dim_jobs is 'Счётчик внутренних кодов должностей';

        create table dim_jobs
        (
            id              bigint default nextval('public.seq_dim_jobs') not null,
            external_id     bigint not null,
            name            text not null,
            rate_per_hour   numeric(18,2) not null,
            date_add        timestamp default now()
        );
        alter sequence seq_dim_jobs owned by dim_jobs.id;
        comment on table dim_jobs                   is 'Ресурс: должности и почасовые ставки';
        comment on column dim_jobs.id               is 'Код должности';
        comment on column dim_jobs.external_id      is 'Код должности в исходной базе MSSQL';
        comment on column dim_jobs.name             is 'Название должности';
        comment on column dim_jobs.rate_per_hour    is 'Почасовая ставка для расчёта расходов на зарплату';
        comment on column dim_jobs.date_add         is 'Дата добавления записи';

        alter table dim_jobs add constraint pk_dim_jobs primary key (id);
        comment on constraint pk_dim_jobs on dim_jobs is 'Первичный ключ должности';


        exception when others then
            raise notice 'Ошибка при создании ресурса должностей и классификации оплат: %', SQLERRM;
            raise;
    end;



        -- Недостающий ресурс типов оплаты

        begin

        create sequence seq_dim_payment_types;
        comment on sequence seq_dim_payment_types is 'Счётчик внутренних кодов типов оплаты';

        create table dim_payment_types
        (
            id          bigint default nextval('public.seq_dim_payment_types') not null,
            external_id bigint not null,
            name        text not null,
            date_add    timestamp default now()
        );
        alter sequence seq_dim_payment_types owned by dim_payment_types.id;
        comment on table dim_payment_types              is 'Ресурс: типы оплаты';
        comment on column dim_payment_types.id          is 'Код типа оплаты';
        comment on column dim_payment_types.external_id is 'Код типа оплаты в исходной базе MSSQL';
        comment on column dim_payment_types.name        is 'Название типа оплаты';
        comment on column dim_payment_types.date_add    is 'Дата добавления записи';

        alter table dim_payment_types add constraint pk_dim_payment_types primary key (id);
        comment on constraint pk_dim_payment_types on dim_payment_types is 'Первичный ключ типа оплаты';


        exception when others then
            raise notice 'Ошибка при создании ресурса типов оплаты и классификации оплат: %', SQLERRM;
            raise;
    end;



    -- Создание таблицы фактов продаж

    begin

        create sequence seq_fact_sales;
        comment on sequence seq_fact_sales is 'Счётчик внутренних кодов фактов продаж';

        create table fact_sales
        (
            id              bigint default nextval('public.seq_fact_sales') not null,
            company_id      bigint not null,
            storage_id      bigint not null,
            payment_type_id bigint not null,
            operation       text not null,
            amount          numeric(18,2) not null,
            bank_commission numeric(18,2) not null,
            time_id         bigint not null
        );
        alter sequence seq_fact_sales owned by fact_sales.id;
        comment on table fact_sales                     is 'Факт: помесячные итоги продаж и возвратов по типам оплаты';
        comment on column fact_sales.id                 is 'Код факта продажи';
        comment on column fact_sales.company_id         is 'Код организации (ресурс dim_companies)';
        comment on column fact_sales.storage_id         is 'Код склада (ресурс dim_storages)';
        comment on column fact_sales.payment_type_id    is 'Код типа оплаты (ресурс dim_payment_types)';
        comment on column fact_sales.operation          is 'Операция: Продажа или Возврат';
        comment on column fact_sales.amount             is 'Сумма операции, возврат определяется полем operation';
        comment on column fact_sales.bank_commission    is 'Комиссия банка по безналичной оплате';
        comment on column fact_sales.time_id            is 'Код месяца операции (ресурс dim_time)';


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

        alter table fact_sales add constraint fk_fact_sales_payment_type
            foreign key (payment_type_id) references dim_payment_types (id);
        comment on constraint fk_fact_sales_payment_type on fact_sales is 'Связь факта продажи с типом оплаты';

        alter table fact_sales add constraint fk_fact_sales_time
            foreign key (time_id) references dim_time (id);
        comment on constraint fk_fact_sales_time on fact_sales is 'Связь факта продажи с месяцем операции';

        alter table fact_sales add constraint chk_fact_sales_operation
            check (operation in ('Продажа', 'Возврат'));
        comment on constraint chk_fact_sales_operation on fact_sales is 'Допустимые операции: Продажа или Возврат';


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
            id              bigint default nextval('public.seq_fact_personnel') not null,
            employee_id     bigint not null,
            job_id          bigint not null,
            working_hours   numeric(10,2) not null,
            time_id         bigint not null
        );
        alter sequence seq_fact_personnel owned by fact_personnel.id;
        comment on table fact_personnel                 is 'Факт: помесячное число отработанных часов сотрудника';
        comment on column fact_personnel.id             is 'Код факта работы персонала';
        comment on column fact_personnel.employee_id    is 'Код сотрудника (ресурс dim_employees)';
        comment on column fact_personnel.job_id         is 'Код должности (ресурс dim_jobs)';
        comment on column fact_personnel.working_hours  is 'Суммарная продолжительность закрытых смен за месяц в часах';
        comment on column fact_personnel.time_id        is 'Код месяца работы (ресурс dim_time)';


        exception when others then
            raise notice 'Ошибка при создании таблицы фактов персонала: %', SQLERRM;
            raise;
    end;



    -- Ключи и связи фактов персонала

    begin

        alter table fact_personnel add constraint pk_fact_personnel primary key (id);
        comment on constraint pk_fact_personnel on fact_personnel is 'Первичный ключ факта работы персонала';

        alter table fact_personnel add constraint fk_fact_personnel_employee
            foreign key (employee_id) references dim_employees (id);
        comment on constraint fk_fact_personnel_employee on fact_personnel is 'Связь факта работы персонала с сотрудником';

        alter table fact_personnel add constraint fk_fact_personnel_job
            foreign key (job_id) references dim_jobs (id);
        comment on constraint fk_fact_personnel_job on fact_personnel is 'Связь факта работы персонала с должностью';

        alter table fact_personnel add constraint fk_fact_personnel_time
            foreign key (time_id) references dim_time (id);
        comment on constraint fk_fact_personnel_time on fact_personnel is 'Связь факта работы персонала с месяцем начала смены';


        exception when others then
            raise notice 'Ошибка при создании ключей и связей фактов персонала: %', SQLERRM;
            raise;
    end;

end $$;