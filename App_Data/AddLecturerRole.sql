-- ========================================
-- Add Lecturer Role Support
-- ========================================
-- This migration adds course ownership tracking

USE NoodleDB;
GO

-- Add CreatedBy column to track course owner (lecturer)
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'Courses') AND name = 'CreatedBy')
BEGIN
    ALTER TABLE Courses
    ADD CreatedBy INT NULL;
    
    -- Add foreign key constraint
    ALTER TABLE Courses
    ADD CONSTRAINT FK_Courses_Users 
    FOREIGN KEY (CreatedBy) REFERENCES Users(UserId);
    
    PRINT 'Added CreatedBy column to Courses table.';
END
ELSE
BEGIN
    PRINT 'CreatedBy column already exists.';
END
GO

-- Create a sample Lecturer account
-- Password: 123 (same hash as existing accounts)
IF NOT EXISTS (SELECT * FROM Users WHERE Email = 'lecturer@noodle.com')
BEGIN
    INSERT INTO Users (FullName, Email, PasswordHash, CountryCode, PhoneNumber, DateOfBirth, Role) 
    VALUES ('Jane Lecturer', 'lecturer@noodle.com', 'a665a45920422f9d417e4867efdc4fb8a04a1f3fff1fa07e998e86f7f7a27ae3', '+60', '111222333', '1985-05-10', 'Lecturer');
    
    PRINT 'Created sample Lecturer account: lecturer@noodle.com / 123';
END
ELSE
BEGIN
    PRINT 'Lecturer account already exists.';
END
GO

PRINT '========================================';
PRINT 'Migration completed successfully!';
PRINT 'New roles: Admin, Lecturer, Member';
PRINT '========================================';
