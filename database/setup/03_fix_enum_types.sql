-- Script to fix Status and Environment columns to use INT instead of NVARCHAR
-- This is required because C# enums are stored as integers

USE ServerInventoryDB;
GO

PRINT 'Dropping CHECK constraints...';

-- Drop existing check constraints
DECLARE @ConstraintName NVARCHAR(200);

-- Drop Status constraint
SELECT @ConstraintName = name 
FROM sys.check_constraints 
WHERE parent_object_id = OBJECT_ID('Servers') 
AND COL_NAME(parent_object_id, parent_column_id) = 'Status';

IF @ConstraintName IS NOT NULL
    EXEC('ALTER TABLE Servers DROP CONSTRAINT ' + @ConstraintName);

-- Drop Environment constraint  
SELECT @ConstraintName = name 
FROM sys.check_constraints 
WHERE parent_object_id = OBJECT_ID('Servers') 
AND COL_NAME(parent_object_id, parent_column_id) = 'Environment';

IF @ConstraintName IS NOT NULL
    EXEC('ALTER TABLE Servers DROP CONSTRAINT ' + @ConstraintName);

-- Drop ServerType constraint
SELECT @ConstraintName = name 
FROM sys.check_constraints 
WHERE parent_object_id = OBJECT_ID('Servers') 
AND COL_NAME(parent_object_id, parent_column_id) = 'ServerType';

IF @ConstraintName IS NOT NULL
    EXEC('ALTER TABLE Servers DROP CONSTRAINT ' + @ConstraintName);

PRINT 'Converting string values to integers...';

-- Status enum: Active=0, Inactive=1, Maintenance=2, Decommissioned=3
-- (Updated based on actual enum definition)
UPDATE Servers 
SET Status = 
    CASE Status
        WHEN 'Active' THEN '0'
        WHEN 'Production' THEN '0'
        WHEN 'Inactive' THEN '1'
        WHEN 'Staging' THEN '1'
        WHEN 'Maintenance' THEN '2'
        WHEN 'Development' THEN '2'
        WHEN 'Decommissioned' THEN '3'
        ELSE '0'
    END;

-- Environment enum: Production=0, Staging=1, Development=2, Testing=3
UPDATE Servers 
SET Environment = 
    CASE Environment
        WHEN 'Production' THEN '0'
        WHEN 'Staging' THEN '1'
        WHEN 'Development' THEN '2'
        WHEN 'Testing' THEN '3'
        ELSE '0'
    END;

-- ServerType enum: Physical=0, Virtual=1, Cloud=2, Container=3
UPDATE Servers 
SET ServerType = 
    CASE ServerType
        WHEN 'Physical' THEN '0'
        WHEN 'Virtual' THEN '1'
        WHEN 'Cloud' THEN '2'
        WHEN 'Container' THEN '3'
        ELSE '1'
    END;

PRINT 'Altering column types to INT...';

-- Now alter the column types to INT
ALTER TABLE Servers ALTER COLUMN Status INT NOT NULL;
ALTER TABLE Servers ALTER COLUMN Environment INT NOT NULL;
ALTER TABLE Servers ALTER COLUMN ServerType INT NOT NULL;

PRINT 'Status, Environment, and ServerType columns have been fixed to INT!';
PRINT 'Restart your backend to test.';
GO
