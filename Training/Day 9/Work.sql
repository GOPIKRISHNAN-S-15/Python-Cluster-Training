use temp7;
create view vw_learner_details as select Learner_ID,Learner_Name,Email,age from Learner;
--vw_learner_details = select Learner_ID,Learner_Name,Email,City from Learner;
select * from vw_learner_details;
select * from Learner;

alter view vw_learner_details as
select Learner_ID, Learner_Name,Email,Department,Age from Learner;
select * from vw_learner_details;

----
create view vw_learner_enrollement as
select L.learner_Name,C.Course_name,B.Batch_Name,E.Enrollment_Date from Learner L
join Enrollment E on L.Learner_ID=E.Learner_ID join Course C on E.Course_ID=C.Course_ID
join Batch B on E.Batch_ID = B.Batch_ID;

select * from vw_learner_enrollement; 
drop view vw_learner_enrollement; 

--- Task1 
create view vw_course_enrollment as 
SELECT
    C.Course_Name,
    C.Fee,
    COUNT(E.Enrollment_ID) AS Total_Enrollments
FROM Course C
LEFT JOIN Enrollment E
    ON C.Course_ID = E.Course_ID
GROUP BY
    C.Course_Name,
    C.Fee;

SELECT * FROM vw_course_enrollment;

create view vw_course_enrollment1 as 
SELECT
    C.Course_Name,
    C.Fee,
    COUNT(E.Enrollment_ID) AS Total_Enrollments,
    COUNT(E.enrollment_ID)*C.Fee as Revenue_by_Course
FROM Course C
LEFT JOIN Enrollment E
    ON C.Course_ID = E.Course_ID
GROUP BY
    C.Course_Name,
    C.Fee;

SELECT * FROM vw_course_enrollment1;

--
create VIEW vw_department_learners AS
SELECT Learner_ID,Learner_Name,Email,Department
FROM Learner
WHERE Department = 'AIDS'
WITH CHECK OPTION;

SELECT * FROM vw_department_learners;

UPDATE vw_department_learners
SET Department = 'CSE'
WHERE Learner_ID = 104;

--
CREATE VIEW vw_trainer_details
AS
SELECT Trainer_ID, Trainer_Name
FROM Trainer
WHERE Trainer_ID = 1
WITH CHECK OPTION;

SELECT * FROM vw_trainer_details;

UPDATE vw_trainer_details
SET Trainer_ID = 2
WHERE Trainer_ID = 1;

-- task 1 -> create vw_course_details showing course id, course name, duration and fee.
create view vw_course_details as
select course_id, course_name, fee from course;
select * from vw_course_details;

-- task 2 -> create vw_trainer_batches showing trainer name and batch name.
create view vw_trainer_batches as
select t.trainer_name, b.batch_name from batch b join trainer t on t.trainer_id=b.trainer_id;
select * from vw_trainer_batches;

-- task 3 -> create vw_learner_enrollment showing learner, course and batch details.
create view vw_learner_enrollment as
select l.learner_name, c.course_name, b.batch_name from learner l join enrollment e
on l.learner_id = e.learner_id join course c on e.course_id = c.course_id join batch b on e.batch_id = b.batch_id;

select * from vw_learner_enrollment;

-- task 4 -> alter one view to add another column.
alter view vw_trainer_batches as
select t.trainer_id, t.trainer_name, b.batch_name from trainer t join batch b
on t.trainer_id = b.trainer_id;

select * from vw_trainer_batches;

-- task 1 -> create vw_learner_progress

create or alter view vw_learner_progress
as
select
    l.learner_id,
    l.learner_name,
    c.course_name,
    count(a.score_id) as total_assessments,
    avg(cast(a.score as decimal(10,2))) as average_score
from learner l
join enrollment e
    on l.learner_id = e.learner_id
join course c
    on e.course_id = c.course_id
left join assessment_score a
    on e.enrollment_id = a.enrollment_id
group by
    l.learner_id,
    l.learner_name,
    c.course_name;
go

select * from vw_learner_progress;


-- task 2 -> create vw_course_utilization

create or alter view vw_course_utilization
as
select
    c.course_id,
    c.course_name,
    count(distinct b.batch_id) as total_batches,
    count(e.enrollment_id) as total_enrollments
from course c
left join batch b
    on c.course_id = b.course_id
left join enrollment e
    on b.batch_id = e.batch_id
group by
    c.course_id,
    c.course_name;
go

select * from vw_course_utilization;


-- task 3 -> create vw_trainer_load

create or alter view vw_trainer_load
as
select
    t.trainer_id,
    t.trainer_name,
    count(distinct b.batch_id) as total_batches,
    count(e.enrollment_id) as total_learners
from trainer t
left join batch b
    on t.trainer_id = b.trainer_id
left join enrollment e
    on b.batch_id = e.batch_id
group by
    t.trainer_id,
    t.trainer_name;
go

select * from vw_trainer_load;

create or alter procedure sp_get_all_learners as begin select * from Learner; End;
exec sp_get_all_learners;

-- task 1 -> get all courses
create or alter procedure sp_get_all_courses
as
begin
    select * from course;
end;
go

exec sp_get_all_courses;

select * from course;
select count(*) from course;
-- task 2 -> get all trainers
create or alter procedure sp_get_all_trainers as
begin select * from trainer; end;
exec sp_get_all_trainers;

-- task 3 -> get all batches
create or alter procedure sp_get_all_batches as 
begin select * from batch; end;
exec sp_get_all_batches;

use temp7;
go

-- input parameters

create or alter procedure sp_get_learner_by_id
    @learner_id int
as
begin
    select *
    from learner
    where learner_id = @learner_id;
end;
go

-- execute

exec sp_get_learner_by_id
    @learner_id = 101;


-- output parameters

create or alter procedure sp_get_learner_count
    @total int output
as
begin
    select @total = count(*)
    from learner;
end;
go

-- execute

declare @count int;

exec sp_get_learner_count
    @total = @count output;

select @count as total_learners;

-- input parameter -> get learners older than given age

create or alter procedure sp_get_older_learners
    @age int
as
begin
    select *
    from learner
    where age > @age;
end;
go

-- execute

exec sp_get_older_learners @age = 22;


--
declare @Total int;
select @Total=count(*) from Learner;
if @Total>4
begin
print 'Sufficient learner record'
end
else
begin
print 'More Learner records required'
end;

--
-- execute output parameter

declare @count int;

exec sp_get_learner_count
    @total = @count output;

select @count as total_learners;


-- count learners using variable

declare @total int;

select @total = count(*) from learner;

print @total;

-- age category using case

select learner_name, age,
case
    when age < 18 then 'minor'
    when age between 18 and 30 then 'young adult'
    else 'adult'
end as age_category
from learner;

declare @counter int = 1;
while @counter <= 10
begin print @counter * 2;

set @counter = @counter + 1;
end;
--
declare @counter int = 1;
while @counter <= 10
begin
    print @counter;
    set @counter = @counter + 1;
end;
--
declare @counter int = 1;
while @counter <= 10
begin
    print @counter * 2;
    set @counter = @counter + 1;
end;

--
begin try
    declare @Number int = 10
    declare @result int;

    set @result = @number / 0;
    print @result;
end try
begin catch
    print 'An error occurred';
    print Error_Message();
end catch;

--Error_Message()
--Error_Number()
--Error_Line()
--Error_Procedure()
--Error_Severity()


declare @total int = 1;

if @total <= 10
begin
   throw 50001, 'invalid enrollment request.', 1;
end

declare @total int = 1;
if @total <= 10
begin
    begin try
        throw 50001, 'invalid enrollment request.', 1;
    end try
    begin catch
        print error_message();
    end catch;
end

---- task 1 -> generate batch report
create or alter procedure sp_generate_batch_report
as
begin
    select
        c.course_name,
        t.trainer_name,
        count(e.enrollment_id) as total_learners
    from batch b
    join course c
        on b.course_id = c.course_id
    join trainer t
        on b.trainer_id = t.trainer_id
    left join enrollment e
        on b.batch_id = e.batch_id
    group by
        c.course_name,
        t.trainer_name;
end;
go

-- execute

exec sp_generate_batch_report;

