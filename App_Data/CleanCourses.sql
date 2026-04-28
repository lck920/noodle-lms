-- ========================================
-- Clean All Sample Courses and Related Data
-- ========================================
-- This script removes all sample/fake courses, lessons, quizzes, 
-- and enrollments while keeping user accounts intact.

USE NoodleDB;
GO

-- Step 1: Delete all quiz results (no foreign key constraints will block)
DELETE FROM QuizResults;
PRINT 'Deleted all quiz results.';

-- Step 2: Delete all quiz questions
DELETE FROM QuizQuestions;
PRINT 'Deleted all quiz questions.';

-- Step 3: Delete all quizzes
DELETE FROM Quizzes;
PRINT 'Deleted all quizzes.';

-- Step 4: Delete all forum posts (if any)
DELETE FROM Posts;
PRINT 'Deleted all forum posts.';

-- Step 5: Delete all enrollments
DELETE FROM Enrollments;
PRINT 'Deleted all enrollments.';

-- Step 6: Delete all lessons
DELETE FROM Lessons;
PRINT 'Deleted all lessons.';

-- Step 7: Delete all courses
DELETE FROM Courses;
PRINT 'Deleted all courses.';

-- Step 8: Reset identity seeds (so new courses start from ID 1)
DBCC CHECKIDENT ('Courses', RESEED, 0);
DBCC CHECKIDENT ('Lessons', RESEED, 0);
DBCC CHECKIDENT ('Quizzes', RESEED, 0);
DBCC CHECKIDENT ('QuizQuestions', RESEED, 0);
DBCC CHECKIDENT ('QuizResults', RESEED, 0);
DBCC CHECKIDENT ('Enrollments', RESEED, 0);
DBCC CHECKIDENT ('Posts', RESEED, 0);

PRINT '========================================';
PRINT 'All sample courses and related data have been removed!';
PRINT 'User accounts remain intact.';
PRINT 'Ready for real course data.';
PRINT '========================================';
