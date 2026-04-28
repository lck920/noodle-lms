USE NoodleDB;
GO

-- 1. Add Status and CreatedDate to Courses if they don't exist
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'Courses') AND name = 'Status')
BEGIN
    ALTER TABLE Courses ADD Status NVARCHAR(20) NOT NULL DEFAULT 'Draft';
    PRINT 'Added Status column to Courses';
END

IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'Courses') AND name = 'CreatedDate')
BEGIN
    ALTER TABLE Courses ADD CreatedDate DATETIME DEFAULT GETDATE();
    PRINT 'Added CreatedDate column to Courses';
END

-- 2. Create CompletedCourses table
IF OBJECT_ID('CompletedCourses', 'U') IS NULL
BEGIN
    CREATE TABLE CompletedCourses (
        CompletedId INT IDENTITY(1,1) PRIMARY KEY,
        UserId INT FOREIGN KEY REFERENCES Users(UserId),
        CourseId INT FOREIGN KEY REFERENCES Courses(CourseId) ON DELETE CASCADE,
        CompletedDate DATETIME DEFAULT GETDATE()
    );
    PRINT 'Created CompletedCourses table';
END
GO
