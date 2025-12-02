psql -h localhost hel-p 5432 -U myuser -d mydb


# PostgreSQL psql Command Overview

# Connect to a database (from terminal)
psql -h localhost -U postgres -d mydb

# Quit psql
\q

# 1. Listing Information
\l           -- list databases
\dt          -- list tables in current schema
\dt *.*      -- list tables in all schemas
\dn          -- list schemas
\du          -- list users / roles
\di          -- list indexes

# 2. Inspecting Objects
\d table     -- describe table
\d+ table    -- describe table with extended info
\conninfo    -- show current connection info

# 3. Switching Context
\c dbname                  -- switch to another database
SET search_path TO schema; -- change active schema

# 4. Running SQL
SELECT * FROM table;

# 5. Useful Extras
\! clear   -- clear screen (macOS/Linux)
\?         -- help for psql commands
\h         -- help for SQL commands
```
