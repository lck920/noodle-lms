-- 1. Create Modules Table (Base for Lessons and Quizzes to allow ordering)
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[Modules]') AND type in (N'U'))
BEGIN
    CREATE TABLE Modules (
        ModuleId INT IDENTITY(1,1) PRIMARY KEY,
        CourseId INT FOREIGN KEY REFERENCES Courses(CourseId) ON DELETE CASCADE,
        Title NVARCHAR(200) NOT NULL,
        ModuleType NVARCHAR(50) NOT NULL, -- 'Lesson' or 'Quiz'
        OrderNo INT NOT NULL
    );
    PRINT 'Created Modules table';
END

-- 2. Create ModuleLessons (Specific attributes for Lessons)
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[ModuleLessons]') AND type in (N'U'))
BEGIN
    CREATE TABLE ModuleLessons (
        LessonId INT IDENTITY(1,1) PRIMARY KEY,
        ModuleId INT FOREIGN KEY REFERENCES Modules(ModuleId) ON DELETE CASCADE,
        VideoUrl NVARCHAR(MAX),
        ContentText NVARCHAR(MAX)
    );
    PRINT 'Created ModuleLessons table';
END

-- 3. Create ModuleQuizzes (Specific attributes for Quizzes)
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[ModuleQuizzes]') AND type in (N'U'))
BEGIN
    CREATE TABLE ModuleQuizzes (
        QuizId INT IDENTITY(1,1) PRIMARY KEY,
        ModuleId INT FOREIGN KEY REFERENCES Modules(ModuleId) ON DELETE CASCADE
    );
    PRINT 'Created ModuleQuizzes table';
END

-- 4. Drop and recreate QuizQuestions to add CorrectAnswer column if it doesn't exist
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[QuizQuestions]') AND type in (N'U'))
BEGIN
    -- Check if CorrectAnswer column exists
    IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'QuizQuestions') AND name = 'CorrectAnswer')
    BEGIN
        ALTER TABLE QuizQuestions ADD CorrectAnswer NVARCHAR(200);
        PRINT 'Added CorrectAnswer column to QuizQuestions';
    END
END
ELSE
BEGIN
    CREATE TABLE QuizQuestions (
        QuestionId INT IDENTITY(1,1) PRIMARY KEY,
        QuizId INT FOREIGN KEY REFERENCES ModuleQuizzes(QuizId) ON DELETE CASCADE,
        QuestionText NVARCHAR(MAX) NOT NULL,
        QuestionType NVARCHAR(50) DEFAULT 'MCQ', -- 'MCQ' or 'Text'
        OptionA NVARCHAR(200),
        OptionB NVARCHAR(200),
        OptionC NVARCHAR(200),
        OptionD NVARCHAR(200),
        CorrectAnswer NVARCHAR(200) -- For MCQ: 'A','B','C','D'. For Text: The expected answer.
    );
    PRINT 'Created QuizQuestions table';
END

PRINT 'Content schema setup complete!';
