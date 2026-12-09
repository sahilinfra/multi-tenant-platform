\set ON_ERROR_STOP on

-- Run once as the RDS administrator from a secured host in the VPC.
-- Supply team_a_password and team_b_password as psql variables from a secure
-- bootstrap process. Never put their values in this file or in Git.

CREATE ROLE team_a_app LOGIN PASSWORD :'team_a_password';
CREATE DATABASE team_a OWNER team_a_app;
REVOKE CONNECT ON DATABASE team_a FROM PUBLIC;
GRANT CONNECT ON DATABASE team_a TO team_a_app;

CREATE ROLE team_b_app LOGIN PASSWORD :'team_b_password';
CREATE DATABASE team_b OWNER team_b_app;
REVOKE CONNECT ON DATABASE team_b FROM PUBLIC;
GRANT CONNECT ON DATABASE team_b TO team_b_app;