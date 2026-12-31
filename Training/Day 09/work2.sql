use temp7;

-- create counselling_followup table

create table counselling_followup
(
    followup_id int identity(1,1) primary key,
    enrollment_id int not null,
    learner_id int not null,
    batch_id int not null,
    attendance_percentage decimal(5,2),
    followup_date datetime default getdate(),
    followup_status varchar(30) default 'pending',

    foreign key (enrollment_id)
        references enrollment(enrollment_id),

    foreign key (learner_id)
        references learner(learner_id),

    foreign key (batch_id)
        references batch(batch_id)
);
-- task -> flag learners with attendance below 75%

create or alter procedure sp_flag_low_attendance
as
begin
    declare @enrollment_id int;
    declare @learner_id int;
    declare @batch_id int;
    declare @attendance_percentage decimal(5,2);

    declare attendance_cursor cursor for
    select
        enrollment_id,
        learner_id,
        batch_id,
        cast(
            sum(case when status = 'Present' then 1 else 0 end) * 100.0
            / count(*) as decimal(5,2)
        ) as attendance_percentage
    from attendance
    group by enrollment_id, learner_id, batch_id;

    open attendance_cursor;

    fetch next from attendance_cursor
    into @enrollment_id, @learner_id, @batch_id, @attendance_percentage;

    while @@fetch_status = 0
    begin
        if @attendance_percentage < 75
        begin
            insert into counselling_followup
                (enrollment_id, learner_id, batch_id, attendance_percentage)
            values
                (@enrollment_id, @learner_id, @batch_id, @attendance_percentage);
        end;

        fetch next from attendance_cursor
        into @enrollment_id, @learner_id, @batch_id, @attendance_percentage;
    end;

    close attendance_cursor;
    deallocate attendance_cursor;
end;
go

exec sp_flag_low_attendance;

select * from counselling_followup;

--simple example tried by own
-- simple cursor example

declare @name varchar(100);

declare learner_cursor cursor for
select learner_name from learner;

open learner_cursor;

fetch next from learner_cursor into @name;

while @@fetch_status = 0
begin
    print @name;

    fetch next from learner_cursor into @name;
end;

close learner_cursor;
deallocate learner_cursor;