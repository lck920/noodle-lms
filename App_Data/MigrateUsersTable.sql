-- Migration Script: Add Phone and DateOfBirth to Users Table
-- Run this if you already have an existing database and want to add the new columns

USE NoodleDB;
GO

-- Check if columns already exist before adding
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Users') AND name = 'CountryCode')
    ALTER TABLE Users ADD CountryCode NVARCHAR(5) NOT NULL DEFAULT '+60';

IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Users') AND name = 'PhoneNumber')
    ALTER TABLE Users ADD PhoneNumber NVARCHAR(20);

IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Users') AND name = 'DateOfBirth')
    ALTER TABLE Users ADD DateOfBirth DATE;

GO

-- Update existing users with placeholder phone numbers if needed
UPDATE Users 
SET PhoneNumber = '000000000'
WHERE PhoneNumber IS NULL;

-- Make PhoneNumber NOT NULL after updating
ALTER TABLE Users ALTER COLUMN PhoneNumber NVARCHAR(20) NOT NULL;

GO

PRINT 'Migration completed successfully!';
