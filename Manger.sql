-- Step 2 : Manger
-- Create the two users before SYS grants their privileges.
select user from Dual;
select * from user_sys_privs;

SET VERIFY OFF
ACCEPT pwd_user1_create CHAR PROMPT 'Password for USER1 (create): ' HIDE
create USER USER1 Identified bY "&pwd_user1_create";
UNDEFINE pwd_user1_create

SET VERIFY OFF
ACCEPT pwd_user2_create CHAR PROMPT 'Password for USER2 (create): ' HIDE
create USER USER2 Identified bY "&pwd_user2_create";
UNDEFINE pwd_user2_create

-- Step 9 : Manger
-- Create Test_User after the trigger in Step 8 to test the log.
SET VERIFY OFF
ACCEPT pwd_test_user_create CHAR PROMPT 'Password for Test_User (create): ' HIDE
create User Test_User Identified by "&pwd_test_user_create";
UNDEFINE pwd_test_user_create 

