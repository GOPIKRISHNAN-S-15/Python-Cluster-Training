use temp7;
--after trigger insert 
create trigger trg_learner_insert1
on learner
after insert
as
begin
    print 'new learner inserted successfully';
end;
-- insert
insert into learner
(learner_id, learner_name, email, age, city)
values
(107, 'test learner', 'test@gmail.com', 25, 'jodhpur');

--after trigger update
create trigger trg_learner_update
on learner
after update
as
begin
    print 'learner details updated successfully';
end;
-- update
update learner
set city = 'chennai'
where learner_id = 101;


--after trigger delete
create trigger trg_learner_delete1
on learner
after delete
as
begin
    print 'learner deleted successfully';
end;
-- delete
delete from learner
where learner_id = 110;
--instead of create 
create trigger trg_insert
on learner
instead of insert
as
begin
    print 'insert operation executed';

    insert into learner
    select * from inserted;
end;
--instead of update
create trigger trg_update
on learner
instead of update
as
begin
    print 'update operation executed';

    update learner
    set city = 'chennai'
    where learner_id in (
        select learner_id from inserted
    );
end;

--insteadof delete
create trigger trg_delete2
on learner
instead of delete
as
begin
    print 'delete operation executed';

    delete from learner
    where learner_id in (
        select learner_id from deleted
    );
end;

insert into learner
(learner_id, learner_name, email, age, city)
values
(110, 'test', 'test@gmail.com', 25, 'karur');

update learner
set city = 'madurai'
where learner_id = 110;

delete from learner
where learner_id = 110;

select name
from sys.triggers
where parent_id = object_id('learner');

drop trigger if exists
trg_learner_insert,
trg_learner_delete,
trg_learner_insert1,
trg_learner_update,
trg_learner_delete1,
trg_insert,
trg_update;

-- after insert trigger on course
create trigger trg_course_insert
on course
after insert
as
begin
    print 'new course inserted successfully';
end;

-- test after insert trigger
insert into course
(course_id, course_name, fee)
values
(110, 'python training', 5000);

-- after update trigger on trainer
create trigger trg_trainer_update
on trainer
after update
as
begin
    print 'trainer details updated successfully';
end;

-- test after update trigger
update trainer
set trainer_name = 'arun kumar'
where trainer_id = 1;

-- instead of delete trigger on course
create trigger trg_course_delete
on course
instead of delete
as
begin
    print 'course deletion is not allowed';
end;

-- test instead of delete trigger
delete from course
where course_id = 110;

-- after update trigger on course
create or alter trigger trg_course_update
on course
after update
as
begin
    select * from inserted;
end;

-- update single row
update course
set fee = 18000
where course_id = 101;

-- update multiple rows

update course
set fee = 20000
where course_id in (102, 103);

-- after insert trigger on enrollment
create or alter trigger trg_enrollment_insert
on enrollment
after insert
as
begin
    insert into enrollment_audit
    (enrollment_id, action_type)
    select enrollment_id, 'insert'
    from inserted;
end;

-- test insert trigger
insert into enrollment
(enrollment_id, learner_id, batch_id, enrollment_date, course_id)
values
(8, 101, 301, getdate(), 201);

-- after update trigger on enrollment
create or alter trigger trg_enrollment_update
on enrollment
after update
as
begin
    insert into enrollment_audit
    (enrollment_id, action_type)
    select enrollment_id, 'update'
    from inserted;
end;

-- test update trigger
update enrollment
set enrollment_date = '2026-12-28'
where enrollment_id = 8;

-- after delete trigger on enrollment
create or alter trigger trg_enrollment_delete
on enrollment
after delete
as
begin
    insert into enrollment_audit
    (enrollment_id, action_type)
    select enrollment_id, 'delete'
    from deleted;
end;

-- test delete trigger
delete from enrollment
where enrollment_id = 8;

select * from enrollment_audit;

-- after update trigger on learner

create or alter trigger trg_learner_city_update
on learner
after update
as
begin
    select
        d.learner_id,
        d.city as old_city,
        i.city as new_city
    from deleted d
    inner join inserted i
        on d.learner_id = i.learner_id;
end;

-- test update trigger
update learner
set city = 'chennai'
where learner_id in (101, 102, 103);

-- after insert trigger on course
create or alter trigger trg_course_insert
on course
after insert
as
begin
    select * from inserted;
end;

-- insert three courses

insert into course
(course_id, course_name, fee, duration)
values
(301, 'c programming', 10000, 30),
(302, 'c++ programming', 12000, 40),
(303, 'python programming', 15000, 45);

-- verify course records

select * from course
where course_id in (301, 302, 303);

-- prevent negative course fees
create or alter trigger trg_course_fee_validation
on course
after insert, update
as
begin
    set nocount on;
    if exists (
        select 1
        from inserted
        where isnull(fee, 0) < 0
    )
    begin
        throw 50001, 'course fee cannot be negative', 1;
    end;
end;

-- test negative course fee
update course
set fee = -5000
where course_id = 301;

-- check course fee
select * from course
where course_id = 301;

-- disable trigger
disable trigger trg_course_fee_validation
on course;

-- enable trigger
enable trigger trg_course_fee_validation
on course;