SET @siteping_enabled_exists = (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'users'
      AND COLUMN_NAME = 'siteping_enabled'
);

SET @add_siteping_enabled_sql = IF(
    @siteping_enabled_exists = 0,
    'ALTER TABLE users ADD COLUMN siteping_enabled TINYINT(1) NOT NULL DEFAULT 0',
    'SELECT 1'
);

PREPARE add_siteping_enabled_stmt FROM @add_siteping_enabled_sql;
EXECUTE add_siteping_enabled_stmt;
DEALLOCATE PREPARE add_siteping_enabled_stmt;
