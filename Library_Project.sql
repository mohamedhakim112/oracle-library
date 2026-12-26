-- Step 1 : SYS
-- Create Manger so he can create USER1 and USER2.
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS CONTAINER_NAME
FROM DUAL;


SELECT NAME, OPEN_MODE
FROM V$PDBS;

ALTER SESSION SET CONTAINER = XEPDB1;

SELECT SYS_CONTEXT('USERENV', 'CON_NAME')
FROM DUAL;
--------------------------------------------------------------------------------------------------------------------------------------------------
SET VERIFY OFF
ACCEPT pwd_manger_create CHAR PROMPT 'Password for Manger (create): ' HIDE
create user Manger Identified by "&pwd_manger_create";
UNDEFINE pwd_manger_create
SET VERIFY OFF
ACCEPT pwd_manger_alter CHAR PROMPT 'Password for Manger (alter): ' HIDE
alter user Manger Identified by "&pwd_manger_alter";
UNDEFINE pwd_manger_alter 

Grant create session to Manger ;
Grant create user to Manger;

-- Step 3 : SYS
-- Run this part after Manger creates USER1 and USER2.
Grant create session to USER1;
Grant create session to USER2;

Grant Create table to USER1;
Grant Unlimited Tablespace To User1;
GRANT CREATE PROCEDURE TO USER1;
Alter User USER1 Quota UNLIMITED on Users;
Grant Create Synonym To USER1;
-- Bonus 12 : USER1 needs to see the blocker and the waiting session.
Grant Select On Sys.V_$Session To USER1;

-- Skip the next line when using XEPDB1.
Alter session set container= ORCLPDB;

grant ADMINISTER DATABASE TRIGGER to USER1;

grant create Trigger to USER1;

-- SYS : Run this line only after checking Test_User in UserCreationLog.
DROP USER TEST_USER;


