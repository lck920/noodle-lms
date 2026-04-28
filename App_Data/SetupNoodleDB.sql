-- Create Database if it doesn't exist
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'NoodleDB')
BEGIN
    CREATE DATABASE NoodleDB;
END
GO

USE NoodleDB;
GO

-- Drop existing tables if they exist (for clean setup)
IF OBJECT_ID('QuizResults', 'U') IS NOT NULL DROP TABLE QuizResults;
IF OBJECT_ID('Enrollments', 'U') IS NOT NULL DROP TABLE Enrollments;
IF OBJECT_ID('Posts', 'U') IS NOT NULL DROP TABLE Posts;
IF OBJECT_ID('QuizQuestions', 'U') IS NOT NULL DROP TABLE QuizQuestions;
IF OBJECT_ID('Quizzes', 'U') IS NOT NULL DROP TABLE Quizzes;
IF OBJECT_ID('Lessons', 'U') IS NOT NULL DROP TABLE Lessons;
IF OBJECT_ID('Courses', 'U') IS NOT NULL DROP TABLE Courses;
IF OBJECT_ID('Users', 'U') IS NOT NULL DROP TABLE Users;
GO

-- 1. Create Tables
CREATE TABLE Users (
    UserId INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(100) NOT NULL UNIQUE,
    PasswordHash NVARCHAR(256) NOT NULL,
    CountryCode NVARCHAR(5) NOT NULL DEFAULT '+60',
    PhoneNumber NVARCHAR(20) NOT NULL,
    DateOfBirth DATE,
    Role NVARCHAR(20) NOT NULL, -- 'Member' or 'Admin'
    CreatedAt DATETIME DEFAULT GETDATE()
);

CREATE TABLE Courses (
    CourseId INT IDENTITY(1,1) PRIMARY KEY,
    Title NVARCHAR(200) NOT NULL,
    Description NVARCHAR(MAX),
    Level NVARCHAR(50), -- Beginner, Intermediate
    ThumbnailPath NVARCHAR(255),
    CreatedBy INT FOREIGN KEY REFERENCES Users(UserId),
    Status NVARCHAR(20) NOT NULL DEFAULT 'Draft',
    CreatedDate DATETIME DEFAULT GETDATE()
);

CREATE TABLE Lessons (
    LessonId INT IDENTITY(1,1) PRIMARY KEY,
    CourseId INT FOREIGN KEY REFERENCES Courses(CourseId) ON DELETE CASCADE,
    Title NVARCHAR(200) NOT NULL,
    VideoUrl NVARCHAR(MAX),
    ContentText NVARCHAR(MAX),
    OrderNo INT
);

CREATE TABLE Quizzes (
    QuizId INT IDENTITY(1,1) PRIMARY KEY,
    CourseId INT FOREIGN KEY REFERENCES Courses(CourseId) ON DELETE CASCADE,
    Title NVARCHAR(200) NOT NULL
);

CREATE TABLE QuizQuestions (
    QuestionId INT IDENTITY(1,1) PRIMARY KEY,
    QuizId INT FOREIGN KEY REFERENCES Quizzes(QuizId) ON DELETE CASCADE,
    QuestionText NVARCHAR(MAX) NOT NULL,
    OptionA NVARCHAR(200) NOT NULL,
    OptionB NVARCHAR(200) NOT NULL,
    OptionC NVARCHAR(200) NOT NULL,
    OptionD NVARCHAR(200) NOT NULL,
    CorrectOption CHAR(1) NOT NULL -- 'A', 'B', 'C', or 'D'
);

CREATE TABLE QuizResults (
    ResultId INT IDENTITY(1,1) PRIMARY KEY,
    QuizId INT FOREIGN KEY REFERENCES Quizzes(QuizId),
    UserId INT FOREIGN KEY REFERENCES Users(UserId),
    Score INT NOT NULL,
    AttemptDate DATETIME DEFAULT GETDATE()
);

CREATE TABLE Posts (
    PostId INT IDENTITY(1,1) PRIMARY KEY,
    CourseId INT FOREIGN KEY REFERENCES Courses(CourseId) ON DELETE CASCADE,
    UserId INT FOREIGN KEY REFERENCES Users(UserId),
    Title NVARCHAR(200) NOT NULL,
    Content NVARCHAR(MAX) NOT NULL,
    CreatedAt DATETIME DEFAULT GETDATE()
);

CREATE TABLE Enrollments (
    EnrollmentId INT IDENTITY(1,1) PRIMARY KEY,
    UserId INT FOREIGN KEY REFERENCES Users(UserId),
    CourseId INT FOREIGN KEY REFERENCES Courses(CourseId),
    EnrollDate DATETIME DEFAULT GETDATE()
);

CREATE TABLE CompletedCourses (
    CompletedId INT IDENTITY(1,1) PRIMARY KEY,
    UserId INT FOREIGN KEY REFERENCES Users(UserId),
    CourseId INT FOREIGN KEY REFERENCES Courses(CourseId) ON DELETE CASCADE,
    CompletedDate DATETIME DEFAULT GETDATE()
);

-- 2. Seed Data
-- Users (Password is '123' hashed: a665a45920422f9d417e4867efdc4fb8a04a1f3fff1fa07e998e86f7f7a27ae3)
INSERT INTO Users (FullName, Email, PasswordHash, CountryCode, PhoneNumber, DateOfBirth, Role) VALUES 
('Admin User', 'admin@noodle.com', 'a665a45920422f9d417e4867efdc4fb8a04a1f3fff1fa07e998e86f7f7a27ae3', '+60', '123456789', '1990-01-15', 'Admin'),
('Jane Lecturer', 'lecturer@noodle.com', 'a665a45920422f9d417e4867efdc4fb8a04a1f3fff1fa07e998e86f7f7a27ae3', '+60', '111222333', '1985-05-10', 'Lecturer'),
('John Member', 'john@gmail.com', 'a665a45920422f9d417e4867efdc4fb8a04a1f3fff1fa07e998e86f7f7a27ae3', '+60', '987654321', '1995-06-20', 'Member');

-- Courses
INSERT INTO Courses (Title, Description, Level, ThumbnailPath) VALUES 
('Intro to C#', 'Learn the basics of C# programming language.', 'Beginner', '/Images/csharp.png'),
('Advanced Web Development', 'Master ASP.NET Web Forms and SQL.', 'Intermediate', '/Images/web.png');

-- Lessons for C#
INSERT INTO Lessons (CourseId, Title, VideoUrl, ContentText, OrderNo) VALUES 
(1, 'Variables and Data Types', 'https://www.youtube.com/embed/ghybkPq102o', 'In this lesson, we explore int, string, and bool.', 1),
(1, 'Control Flow', 'https://www.youtube.com/embed/MeDrM2c5Wc0', 'Learn about If-Else and Loops.', 2);

-- Quizzes
INSERT INTO Quizzes (CourseId, Title) VALUES (1, 'C# Basics Quiz');

-- Questions
INSERT INTO QuizQuestions (QuizId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption) VALUES 
(1, 'Which data type is used for text?', 'int', 'bool', 'string', 'double', 'C'),
(1, 'What is the correct syntax for an integer?', 'int x = 5;', 'integer x = 5;', 'num x = 5;', 'x = 5;', 'A');
