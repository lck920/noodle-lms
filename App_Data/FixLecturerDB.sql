USE NoodleDB;
GO

-- 1. Add missing columns if they don't exist
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'Users') AND name = 'CountryCode')
BEGIN
    ALTER TABLE Users ADD CountryCode NVARCHAR(10) NULL;
    PRINT 'Added CountryCode column';
END

IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'Users') AND name = 'PhoneNumber')
BEGIN
    ALTER TABLE Users ADD PhoneNumber NVARCHAR(20) NULL;
    PRINT 'Added PhoneNumber column';
END

IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'Users') AND name = 'DateOfBirth')
BEGIN
    ALTER TABLE Users ADD DateOfBirth DATE NULL;
    PRINT 'Added DateOfBirth column';
END
GO

-- 2. Create the Lecturer Account
IF NOT EXISTS (SELECT * FROM Users WHERE Email = 'lecturer@noodle.com')
BEGIN
    INSERT INTO Users (FullName, Email, PasswordHash, Role, CountryCode, PhoneNumber, DateOfBirth)
    VALUES (
        'Jane Lecturer', 
        'lecturer@noodle.com', 
        'a665a45920422f9d417e4867efdc4fb8a04a1f3fff1fa07e998e86f7f7a27ae3', -- Hash for "123"
        'Lecturer',
        '+60',
        '111222333',
        '1985-05-10'
    );
    PRINT 'Created lecturer account.';
END
ELSE
BEGIN
    -- Ensure the existing account has the correct columns populated if they were null
    UPDATE Users 
    SET Role = 'Lecturer',
        CountryCode = '+60',
        PhoneNumber = '111222333',
        DateOfBirth = '1985-05-10'
    WHERE Email = 'lecturer@noodle.com';
    PRINT 'Updated existing lecturer account.';
END
GO
