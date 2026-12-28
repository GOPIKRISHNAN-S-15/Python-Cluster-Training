USE temp7;
GO

SELECT C.Course_ID, C.Course_Name, COUNT(E.Learner_ID) AS Total_Enrollments
FROM Course C
JOIN Enrollment E ON C.Course_ID = E.Course_ID
GROUP BY C.Course_ID, C.Course_Name
HAVING COUNT(E.Learner_ID) > (
    SELECT AVG(CAST(Total AS FLOAT))
    FROM (
        SELECT COUNT(*) AS Total
        FROM Enrollment
        GROUP BY Course_ID
    ) A
);

SELECT C.Course_ID,C.Course_Name,COUNT(E.Enrollment_ID) AS Total_Enrollments
FROM Course C
LEFT JOIN Enrollment E ON C.Course_ID = E.Course_ID
GROUP BY C.Course_ID,C.Course_Name
HAVING COUNT(E.Enrollment_ID) > (
        SELECT AVG(CAST(TotalCount AS DECIMAL(10, 2)))
        FROM (
            SELECT COUNT(E2.Enrollment_ID) AS TotalCount
            FROM Course C2
            LEFT JOIN Enrollment E2
                ON C2.Course_ID = E2.Course_ID
            GROUP BY C2.Course_ID
        ) AS CourseCounts
    );

with CourseWiseEnrollment as (
  select C.Course_ID, C.Course_Name, Count(E.Enrollment_ID)
  as Total_enrollments from Course C left join Enrollment E
  on C.Course_ID = E.Course_ID group by C.Course_ID, C.Course_Name
)
select * from CourseWiseEnrollment order by Total_enrollments DESC;

WITH TrainerSummary AS (
    SELECT
        T.Trainer_Name,
        COUNT(B.Batch_ID) AS Total_Batches
    FROM Trainer T
    LEFT JOIN Batch B
        ON T.Trainer_ID = B.Trainer_ID
    GROUP BY T.Trainer_ID, T.Trainer_Name
)

SELECT *
FROM TrainerSummary
ORDER BY Total_Batches DESC;


--trainer performace report
WITH TrainerPerformance AS (
    SELECT
        T.Trainer_ID,
        T.Trainer_Name,
        COUNT(DISTINCT B.Batch_ID) AS Total_Batches,
        COUNT(E.Enrollment_ID) AS Total_Enrollments
    FROM Trainer T
    LEFT JOIN Batch B
        ON T.Trainer_ID = B.Trainer_ID
    LEFT JOIN Enrollment E
        ON B.Batch_ID = E.Batch_ID
    GROUP BY T.Trainer_ID, T.Trainer_Name
)

SELECT *
FROM TrainerPerformance
ORDER BY Total_Enrollments DESC;

--Learner Assessment report
WITH LearnerPerformance AS (
    SELECT
        L.Learner_ID,
        L.Learner_Name,
        AVG(CAST(A.Score AS DECIMAL(10,2))) AS Average_Score
    FROM Learner L
    JOIN Assessment_Score A
        ON L.Learner_ID = A.Learner_ID
    GROUP BY L.Learner_ID, L.Learner_Name
)

SELECT *
FROM LearnerPerformance
ORDER BY Average_Score DESC;

--Course-wise Enrollment Summary
WITH CourseWiseEnrollment AS (
    SELECT
        C.Course_ID,
        C.Course_Name,
        COUNT(E.Enrollment_ID) AS Total_Enrollments
    FROM Course C
    LEFT JOIN Enrollment E
        ON C.Course_ID = E.Course_ID
    GROUP BY C.Course_ID, C.Course_Name
)

SELECT *
FROM CourseWiseEnrollment
ORDER BY Total_Enrollments DESC;

--Trainer-wise Batch Summary
WITH TrainerBatchSummary AS (
    SELECT
        T.Trainer_ID,
        T.Trainer_Name,
        COUNT(B.Batch_ID) AS Total_Batches
    FROM Trainer T
    LEFT JOIN Batch B
        ON T.Trainer_ID = B.Trainer_ID
    GROUP BY T.Trainer_ID, T.Trainer_Name
)

SELECT *
FROM TrainerBatchSummary
ORDER BY Total_Batches DESC;

--Learner-wise Average Assessment Score
WITH LearnerPerformance AS (
    SELECT
        L.Learner_ID,
        L.Learner_Name,
        AVG(CAST(A.Score AS DECIMAL(10,2))) AS Average_Score
    FROM Learner L
    LEFT JOIN Assessment_Score A
        ON L.Learner_ID = A.Learner_ID
    GROUP BY L.Learner_ID, L.Learner_Name
)

SELECT *
FROM LearnerPerformance
ORDER BY Average_Score DESC;

--Row number
select L.Learner_Name, A.Score, ROW_NUMBER() over (order by A.Score DESC)
as Row_number from Learner L join Enrollment E on
L.Learner_ID = E.Learner_ID join Assessment_Score A
on E.Learner_ID = A.Learner_ID;

--Rank
select L.Learner_Name, A.Score, Rank() over (order by A.Score DESC)
as Rank from Learner L join Enrollment E on
L.Learner_ID = E.Learner_ID join Assessment_Score A
on E.Learner_ID = A.Learner_ID;

--Dense Rank
select L.Learner_Name, A.Score, dense_Rank() over (order by A.Score DESC)
as dense_Rank from Learner L join Enrollment E on
L.Learner_ID = E.Learner_ID join Assessment_Score A
on E.Learner_ID = A.Learner_ID;

--Partition By
SELECT
    C.Course_Name,
    T.Trainer_Name,
    L.Learner_Name,
    A.Score,
    DENSE_RANK() OVER (
        PARTITION BY C.Course_ID
        ORDER BY A.Score DESC
    ) AS Course_Rank

FROM Learner L

JOIN Enrollment E
    ON L.Learner_ID = E.Learner_ID

JOIN Course C
    ON E.Course_ID = C.Course_ID

JOIN Batch B
    ON E.Batch_ID = B.Batch_ID

JOIN Trainer T
    ON B.Trainer_ID = T.Trainer_ID

JOIN Assessment_Score A
    ON L.Learner_ID = A.Learner_ID
    AND C.Course_ID = A.Course_ID;

-- Top 3 Learners
WITH CourseRanking AS (
    SELECT
        C.Course_Name,
        T.Trainer_Name,
        L.Learner_Name,
        A.Score,
        DENSE_RANK() OVER (
            PARTITION BY C.Course_ID
            ORDER BY A.Score DESC
        ) AS Course_Rank
    FROM Learner L
    JOIN Enrollment E
        ON L.Learner_ID = E.Learner_ID
    JOIN Course C
        ON E.Course_ID = C.Course_ID
    JOIN Batch B
        ON E.Batch_ID = B.Batch_ID
    JOIN Trainer T
        ON B.Trainer_ID = T.Trainer_ID
    JOIN Assessment_Score A
        ON L.Learner_ID = A.Learner_ID
        AND C.Course_ID = A.Course_ID
)
SELECT *
FROM CourseRanking
WHERE Course_Rank <= 3
ORDER BY Course_Name, Course_Rank;

ALTER TABLE Batch
ADD Available_Seats INT DEFAULT 30;

UPDATE Batch
SET Available_Seats =
    CASE Batch_ID
        WHEN 301 THEN 10
        WHEN 302 THEN 15
        WHEN 303 THEN 20
        WHEN 304 THEN 5
        WHEN 305 THEN 12
        ELSE 30
    END;

select * from Batch;

USE temp7;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @Learner_ID INT = 102;
    DECLARE @Batch_ID INT = 301;
    DECLARE @Course_ID INT;
    DECLARE @Enrollment_ID INT;

    UPDATE dbo.Batch
    SET Available_Seats = Available_Seats - 1
    WHERE Batch_ID = @Batch_ID
      AND Available_Seats > 0;

    IF @@ROWCOUNT = 0
        THROW 50001, 'No seats available.', 1;

    SELECT @Course_ID = Course_ID
    FROM dbo.Batch
    WHERE Batch_ID = @Batch_ID;

    SELECT @Enrollment_ID = ISNULL(MAX(Enrollment_ID), 0) + 1
    FROM dbo.Enrollment WITH (UPDLOCK, HOLDLOCK);

    INSERT INTO dbo.Enrollment
    (Enrollment_ID, Learner_ID, Batch_ID, Enrollment_Date, Course_ID)
    VALUES
    (@Enrollment_ID, @Learner_ID, @Batch_ID, GETDATE(), @Course_ID);

    COMMIT TRANSACTION;

    PRINT 'Enrollment successful.';

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    PRINT 'Enrollment failed.';
    PRINT ERROR_MESSAGE();

END CATCH;

SELECT * FROM dbo.Enrollment;

SELECT * FROM dbo.Batch;