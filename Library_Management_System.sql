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

--------------------------------------------------------------------------------
-- TASK 1 : USER MANAGEMENT AND PRIVILEGES
-- DATABASE SETUP : TABLES CREATION AND SAMPLE DATA

-- Step 4 : USER1
-- Create the tables and give USER2 access to the books and their types.
select User from Dual;

create table BookType(
ID Number PRIMARY key,
Type_Name VARCHAR2(50),
Fee_Rate Number(10,2));

create table Books(
ID Number PRIMARY key,
Title VARCHAR2(100),
Author VARCHAR2(100),
Availability VARCHAR2(20),
Type_ID NUMBER ,
FOREIGN key (Type_ID) REFERENCES BookType(ID));

Grant insert , select on Books to USER2;
Grant insert , select on BookType to USER2;

CREATE TABLE UserCreationLog (
    id NUMBER PRIMARY KEY,
    username VARCHAR2(100),
    created_by VARCHAR2(100),
    creation_date DATE
);

Create table Students(
ID Number Primary key,
Name varchar2(100),
Membership_status varchar2(20));

Create table Brrowingerecords(
ID Number primary key,
Book_ID Number,
Student_ID Number,
Borrow_Date Date,
Return_Date Date,
Status varchar2(20),
Foreign key (Book_ID) References Books(ID),
Foreign key (Student_ID)References Students(ID));

Create table Penalites(
ID Number Primary key,
Student_ID Number,
Borrow_Record_ID Number,
Amount Number(10,2),
Reason varchar2(200),
Payment_Status varchar2(20),
Foreign key (Student_ID)References Students(ID),
Foreign key (Borrow_Record_ID) References Brrowingerecords(ID));

Create table NotificationLogs(
ID Number Primary key,
Student_ID Number,
Book_ID Number,
OverDue_Days Number,
Notification_Date Date,
Foreign key (Student_ID)References Students(ID),
Foreign key (Book_ID) References Books(ID));

-- Step 5 : USER1
-- Both names refer to the same table.
Create Synonym BookTypes For BookType;
Create Synonym BorrowingRecords For Brrowingerecords;
Create Synonym Penalties For Penalites;

-- Check the allowed values for each status.
Alter Table Books Modify Availability Not Null;
Alter Table Books Add Check (Availability In ('Available','Borrowed'));
Alter Table Students Modify Membership_Status Not Null;
Alter Table Students Add Check (Membership_Status In ('Active','Suspended'));
Alter Table Brrowingerecords Modify Status Default 'Borrowed' Not Null;
Alter Table Brrowingerecords Add Check ((Status = 'Borrowed' And Return_Date Is Null) Or (Status = 'Returned' And Return_Date Is Not Null));
Alter Table Penalites Modify Payment_Status Not Null;
Alter Table Penalites Add Check (Payment_Status In ('Paid','Unpaid'));

-- Step 6 : USER1
insert into students Values(1, 'Ahmed', 'Active');
insert into students Values(2, 'Mohamed', 'Active');
insert into students Values(3, 'Ali', 'Suspended');
commit;

-- Run the two triggers in Task 10 before the sample loans in Step 8.
-- Step 8 : USER1
-- Run Step 7 in USER2 first so the books exist before borrowing.
insert into Brrowingerecords values(1, 1, 1, SYSDATE - 10, NULL, 'Borrowed');
insert into Brrowingerecords values(2, 2, 2, SYSDATE - 3, NULL, 'Borrowed');
insert into Brrowingerecords values(3, 3, 1, SYSDATE - 12, SYSDATE - 5, 'Returned');
insert into Brrowingerecords values(4, 4, 1, SYSDATE - 6, NULL, 'Borrowed');
insert into Brrowingerecords values(5, 5, 3, SYSDATE - 13, NULL, 'Borrowed');
commit;

select TABLE_NAME FROM USER_TABLES
order BY TABLE_NAME;

select BR.ID, BR.Book_ID, B.Title, BT.Fee_Rate
from Brrowingerecords BR, Books B, booktype BT
where BR.Book_ID = B.ID
And B.Type_ID = BT.ID;

select ID, Borrow_Date ,Return_Date,Status from Brrowingerecords;

-- Save each new username, who created it and the creation date.
CREATE OR REPLACE TRIGGER TRG_USER_CREATION_LOG
AFTER CREATE ON DATABASE
BEGIN
    IF ORA_DICT_OBJ_TYPE = 'USER' THEN
        INSERT INTO USERCREATIONLOG
        (ID, USERNAME, CREATED_BY, CREATION_DATE)
        SELECT NVL(MAX(ID), 0) + 1,
               ORA_DICT_OBJ_NAME,
               ORA_LOGIN_USER,
               SYSDATE
        FROM USERCREATIONLOG;
    END IF;
END;
/

select TRIGGER_NAME, status from USER_TRIGGERS
where TRIGGER_NAME = 'TRG_USER_CREATION_LOG';

-- Step 10 : USER1
-- Run Step 9 in Manger first.
select * from UserCreationLog where Username = 'TEST_USER';
--------------------------------------------------------------------------------
-- TASK 2 : OVERDUE NOTIFICATIONS
-- Send a notification for each borrowed book after the first 7 days.
CREATE OR REPLACE PROCEDURE OVERDUE_NOTIFICATIONS
AS
    V_ID NUMBER;

    CURSOR C1 IS
    SELECT ID, Student_ID, Book_ID, Borrow_Date
    FROM Brrowingerecords
    where Status = 'Borrowed';
Begin
for R1 in C1
Loop
if TRUNC(SYSDATE - R1.Borrow_Date) > 7 THEN
select NVL(MAX(ID), 0) + 1 into V_ID FROM NotificationLogs;
insert into NotificationLogs Values ( V_ID, R1.Student_ID, R1.Book_ID,TRUNC(SYSDATE - R1.Borrow_Date) - 7,SYSDATE);
END if;
END Loop;
END;
/

EXEC overdue_notifications;

SELECT * FROM notificationlogs;

-- This test shows the total days. Subtract 7 for overdue days as shown in NotificationLogs.
select ID,Student_Id,
TRUNC(SYSDATE - Borrow_Date) As OverDue_Days from Brrowingerecords where STATUS ='Borrowed';
--------------------------------------------------------------------------------
-- TASK 3 : DYNAMIC LATE FEE CALCULATION
-- Multiply the extra days by the book type fee and update the penalty if it already exists.
Create Or Replace Function Calculate_Late_Fee
(
P_Borrow_Record_Id Number
)
Return Number As
V_Student_Id Number;
V_Borrow_Date Date;
V_End_Date Date;
V_Fee_Rate Number;
V_Amount Number;
V_Id Number;
V_Count Number;
Begin
Select Brrowingerecords.Student_Id, Brrowingerecords.Borrow_Date,
Case
When Brrowingerecords.Status = 'Borrowed'
Then Sysdate
Else Brrowingerecords.Return_Date
End, Booktype.Fee_Rate
Into V_Student_Id, V_Borrow_Date, V_End_Date, V_Fee_Rate
From Brrowingerecords, Books, Booktype Where Brrowingerecords.Book_Id = Books.Id
And Books.Type_Id = Booktype.Id
And Brrowingerecords.Id = P_Borrow_Record_Id;
If Trunc(V_End_Date - V_Borrow_Date) > 7 Then V_Amount := (Trunc(V_End_Date - V_Borrow_Date) - 7) * V_Fee_Rate;
Else V_Amount := 0;
End If;
Select Count(*) Into V_Count From Penalites Where Borrow_Record_Id = P_Borrow_Record_Id;
 If V_Count > 0 Then Update Penalites
Set Amount = V_Amount Where Borrow_Record_Id = P_Borrow_Record_Id;
Else
Select Nvl(Max(Id), 0) + 1 Into V_Id From Penalites;
Insert Into Penalites Values (V_Id, V_Student_Id, P_Borrow_Record_Id, V_Amount, 'Late return', 'Unpaid');
End If;
Return V_Amount;
End;
/

Set Serveroutput On;

Declare
    V_Result Number;
Begin
    V_Result := Calculate_Late_Fee(1);
    Dbms_Output.Put_Line('Late Fee = ' || V_Result);
End;
/

-- Function Tests
-- Run record 1 again to check that it has one penalty. Record 5 has 6 extra days.
Declare
V_Result Number;
Begin
V_Result := Calculate_Late_Fee(1);
Dbms_Output.Put_Line('Record 1 Again = ' || V_Result);
V_Result := Calculate_Late_Fee(5);
Dbms_Output.Put_Line('Record 5 Late Fee = ' || V_Result);
End;
/
Select * From Penalites;

-- Record 3 was returned on day 7. Undo this test before the delete test in Task 5.
Savepoint Fee_Test;
Begin
Dbms_Output.Put_Line('Record 3 Late Fee = ' || Calculate_Late_Fee(3));
End;
/
Rollback To Fee_Test;
--------------------------------------------------------------------------------
-- TASK 4 : BORROWING VALIDATION TRIGGER
-- Check the membership, book availability, overdue books and the 3 book limit.
Create Or Replace Trigger Validate_Borrowing
Before Insert On Brrowingerecords For Each Row
Declare
V_Count Number;
Begin
If :New.Status <> 'Borrowed' Or :New.Return_Date Is Not Null Then
Raise_Application_Error(-20005, 'New Records Must Start As Borrowed');
End If;

Select Count(*) Into V_Count From Students
Where Id = :New.Student_Id And Membership_Status = 'Suspended';
If V_Count > 0 Then
Raise_Application_Error(-20001, 'Student Is Suspended');
End If;

Select Count(*) Into V_Count From Books Where ID = :New.Book_ID And Availability = 'Borrowed';
If V_Count > 0 Then
Raise_Application_Error(-20002, 'Book Is Already Borrowed');
End If;

Select Count(*)
Into V_Count
From Brrowingerecords
Where Book_Id = :New.Book_Id
And Status = 'Borrowed';
If V_Count > 0 Then
Raise_Application_Error(-20002, 'Book Is Already Borrowed');
End If;

Select Count(*) Into V_Count From Brrowingerecords
Where Student_Id = :New.Student_Id And Status = 'Borrowed' And Trunc(Sysdate - Borrow_Date) > 7;
If V_Count > 0 Then
Raise_Application_Error(-20003, 'Student Has An Overdue Book');
End If;

Select Count(*)
Into V_Count
From Brrowingerecords
Where Student_Id = :New.Student_Id
And Status = 'Borrowed';

If V_Count >= 3 Then
Raise_Application_Error(-20004, 'Student Already Borrowed 3 Books');
End If;

End;
/

-- TRIGGER TESTS

-- Free ID 4 and books 4 and 5 for these tests only.
Savepoint Borrow_Test;
Update Brrowingerecords Set ID = 6, Status = 'Returned', Return_Date = Sysdate Where ID = 4;
Update Brrowingerecords Set Status = 'Returned', Return_Date = Sysdate Where ID = 5;

-- The next three inserts should be rejected.
Insert Into Brrowingerecords
Values (4, 4, 3, Sysdate, Null, 'Borrowed');

Insert Into Brrowingerecords
Values (4, 1, 1, Sysdate, Null, 'Borrowed');

Insert Into Brrowingerecords
Values (4, 1, 2, Sysdate, Null, 'Borrowed');

-- Ahmed has an overdue book and book 3 is available.
insert into Brrowingerecords Values(4, 3, 1, Sysdate, Null, 'Borrowed');

-- Mohamed has book 2. Books 3 and 4 are allowed but book 5 is his fourth book.
insert into Brrowingerecords Values(4, 3, 2, Sysdate, Null, 'Borrowed');
insert into Brrowingerecords Values(7, 4, 2, Sysdate, Null, 'Borrowed');
insert into Brrowingerecords Values(8, 5, 2, Sysdate, Null, 'Borrowed');
Rollback To Borrow_Test;
--------------------------------------------------------------------------------
-- Task 5 : Audit Trail for Borrowing Records
Create Table AuditTrail (
Id Number Primary Key,
Table_Name Varchar2(50),
Operation Varchar2(10),
Old_Data Varchar2(1000),
New_Data Varchar2(1000),
Operation_Time Timestamp Default Systimestamp
);

-- Save the old and new borrowing details before each update.
Create Or Replace Trigger Trg_Borrowing_Before_Update
Before Update On Brrowingerecords
For Each Row
Declare
V_Id Number;
Begin
Select Nvl(Max(Id), 0) + 1
Into V_Id
From AuditTrail;

Insert Into AuditTrail
(Id, Table_Name, Operation, Old_Data, New_Data, Operation_Time)
Values (
V_Id,
'Brrowingerecords',
'Update',
:Old.Book_Id || ', ' || :Old.Student_Id || ', ' || To_Char(:Old.Borrow_Date, 'YYYY-MM-DD HH24:MI:SS') || ', ' || Nvl(To_Char(:Old.Return_Date, 'YYYY-MM-DD HH24:MI:SS'), 'Null') || ', ' ||
:Old.Id || ', ' || :Old.Status,
:New.Book_Id || ', ' || :New.Student_Id || ', ' || To_Char(:New.Borrow_Date, 'YYYY-MM-DD HH24:MI:SS') || ', ' || Nvl(To_Char(:New.Return_Date, 'YYYY-MM-DD HH24:MI:SS'), 'Null') || ', ' ||
:New.Id || ', ' || :New.Status,
Systimestamp
);
End;
/

-- Save only the old details when a record is deleted.
Create Or Replace Trigger Trg_Borrowing_Before_Delete
Before Delete On Brrowingerecords
For Each Row
Declare
V_Id Number;
Begin
Select Nvl(Max(Id), 0) + 1
Into V_Id
From AuditTrail;

Insert Into AuditTrail
(Id, Table_Name, Operation, Old_Data, New_Data, Operation_Time)
Values (
V_Id,
'Brrowingerecords',
'Delete',
:Old.Book_Id || ', ' || :Old.Student_Id || ', ' || To_Char(:Old.Borrow_Date, 'YYYY-MM-DD HH24:MI:SS') || ', ' || Nvl(To_Char(:Old.Return_Date, 'YYYY-MM-DD HH24:MI:SS'), 'Null') || ', ' ||
:Old.Id || ', ' || :Old.Status,
Null,
Systimestamp
);
End;
/

-- Trigger Tests

Savepoint Audit_Test;
Update Brrowingerecords
Set Return_Date = Sysdate, Status = 'Returned'
Where Id = 2;

Delete From Brrowingerecords
Where Id = 3;

Select * From AuditTrail;

-- Keep records 2 and 3 for the return tests and the bonus.
Rollback To Audit_Test;
Commit;
--------------------------------------------------------------------------------
-- Task 6 : Borrowing History Report

-- Show all loans for one student, including books with no penalty.
Create Or Replace Procedure Borrowing_History_Report
(
P_Student_ID Number
)
As
Cursor C1 Is
Select BR.Id, B.Title, BR.Borrow_Date, BR.Return_Date,
Case
When Trunc(Nvl(BR.Return_Date, Sysdate) - BR.Borrow_Date) > 7
Then 'Overdue'
Else 'On Time'
End As Borrowing_Status,
Nvl(P.Amount, 0) As Penalty_Amount
From Brrowingerecords BR, Books B, Penalites P
Where BR.Book_Id = B.Id
And BR.Id = P.Borrow_Record_Id(+)
And BR.Student_Id = P_Student_ID
Order By BR.Borrow_Date;

V_Count Number := 0;

Begin
For R1 In C1
Loop
V_Count := V_Count + 1;

Dbms_Output.Put_Line('Book Title: ' || R1.Title);
Dbms_Output.Put_Line('Borrow Date: ' || To_Char(R1.Borrow_Date, 'YYYY-MM-DD'));
Dbms_Output.Put_Line('Return Date: ' || Nvl(To_Char(R1.Return_Date, 'YYYY-MM-DD'), 'Not Returned'));
Dbms_Output.Put_Line('Status: ' || R1.Borrowing_Status);
Dbms_Output.Put_Line('Penalty Amount: ' || R1.Penalty_Amount);
Dbms_Output.Put_Line('--------------------------');

End Loop;

If V_Count = 0 Then
Dbms_Output.Put_Line('No Borrowing Records Found');
End If;

End;
/

-- Procedure Test
Set Serveroutput On;
Begin
Borrowing_History_Report(1);
End;
/
--------------------------------------------------------------------------------
-- Task 7 : Safe Return Process With Transactions
-- Return all the books together. If one record fails, undo all returns and keep the penalties.
Declare
Type T_Ids Is Table Of Number;
Procedure Return_Books(P_Student_Id Number, P_Ids T_Ids) As
Begin
For I In 1 .. P_Ids.Count
Loop
Update BorrowingRecords Set Return_Date = Sysdate, Status = 'Returned'
Where ID = P_Ids(I) And Student_ID = P_Student_Id And Status = 'Borrowed' And Return_Date Is Null;
If Sql%Rowcount = 0 Then
Raise_Application_Error(-20007, 'Cannot Return Record ' || P_Ids(I));
End If;
End Loop;
Commit;
Dbms_Output.Put_Line('All Books Returned Successfully');
Exception
When Others Then
Rollback;
Dbms_Output.Put_Line('Return Cancelled. ' || Sqlerrm);
End;
Begin
-- Record 2 belongs to Mohamed. Record 3 was already returned.
Return_Books(1, T_Ids(1, 2));
Return_Books(1, T_Ids(1, 3));
-- Records 1 and 4 belong to Ahmed and are still borrowed.
Return_Books(1, T_Ids(1, 4));
End;
/
-- Return Test
select ID, Student_ID, Return_Date, Status from BorrowingRecords Order By ID;
select * from Penalties where Student_ID = 1;
--------------------------------------------------------------------------------
-- Task 8 : Books Availability Report
-- Show each book with its current borrower and the days over 7 if it is overdue.
Declare
Cursor C1 Is
Select B.Title, S.Name, BR.Borrow_Date
From Books B Left Join BorrowingRecords BR On B.ID = BR.Book_ID And BR.Status = 'Borrowed' And BR.Return_Date Is Null
Left Join Students S On BR.Student_ID = S.ID
Order By B.ID;
V_Days Number;
Begin
For R1 In C1
Loop
Dbms_Output.Put_Line('Book Title: ' || R1.Title);
If R1.Borrow_Date Is Null Then
Dbms_Output.Put_Line('Status: Available');
Else
Dbms_Output.Put_Line('Borrowed By: ' || R1.Name);
V_Days := Trunc(Sysdate) - Trunc(R1.Borrow_Date) - 7;
If V_Days > 0 Then
Dbms_Output.Put_Line('Status: Overdue');
Dbms_Output.Put_Line('Overdue Days: ' || V_Days);
Else
Dbms_Output.Put_Line('Status: Borrowed');
End If;
End If;
Dbms_Output.Put_Line('--------------------------');
End Loop;
End;
/
-- Report Test
select ID, Title, Availability from Books Order By ID;
--------------------------------------------------------------------------------
-- Task 9 : Automated Suspension
-- Suspend a student only when the total unpaid penalties exceed 50.
Create Or Replace Procedure Automated_Suspension
As
Cursor C1 Is
Select ID From Students;
V_Total_Penalties Number;
Begin
For R1 In C1
Loop
Select Nvl(Sum(Amount), 0) Into V_Total_Penalties From Penalties
Where Student_ID = R1.ID And Payment_Status = 'Unpaid';

If V_Total_Penalties > 50 Then
Update Students Set Membership_Status = 'Suspended' Where ID = R1.ID;
Else
Update Students Set Membership_Status = 'Active' Where ID = R1.ID;
End If;
End Loop;
Dbms_Output.Put_Line('Students Membership Status Updated');
End;
/
-- Procedure Tests
-- Ali is active at 50 and when the 60 is paid. Rollback restores the unpaid 60.
Update Penalties Set Amount = 50 Where Borrow_Record_ID = 5;
Exec Automated_Suspension;
select * from Students where ID = 3;

Update Penalties Set Amount = 60, Payment_Status = 'Paid' Where Borrow_Record_ID = 5;
Exec Automated_Suspension;
select * from Students where ID = 3;
Rollback;

Exec Automated_Suspension;
select * from Students Order By ID;
Commit;
--------------------------------------------------------------------------------
-- Task 10 : Data Integrity And Reporting
-- Count open loans.
Create Or Replace Function Total_Borrowed_Books
Return Number As
V_Count Number;
Begin
Select Count(*) Into V_Count From BorrowingRecords Where Return_Date Is Null And Status <> 'Returned';
Return V_Count;
End;
/

-- Mark the book as borrowed when a student borrows it.
Create Or Replace Trigger Update_Book_After_Insert
After Insert On Brrowingerecords For Each Row
When (New.Status = 'Borrowed')
Begin
Update Books Set Availability = 'Borrowed' Where ID = :New.Book_ID;
End;
/

-- Make the book available when the student returns it.
Create Or Replace Trigger Update_Book_After_Return
After Update Of Status On Brrowingerecords For Each Row
When (Old.Status = 'Borrowed' And New.Status = 'Returned')
Begin
Update Books Set Availability = 'Available' Where ID = :New.Book_ID;
End;
/

-- Function And Trigger Tests
select Total_Borrowed_Books() As Total_Books from Dual;
insert into BorrowingRecords Values(7, 3, 2, Sysdate, Null, 'Borrowed');
select ID, Availability from Books where ID = 3;
select Total_Borrowed_Books() As Total_Books from Dual;

Update BorrowingRecords Set Return_Date = Sysdate, Status = 'Returned' Where ID = 7;
select ID, Availability from Books where ID = 3;
select Total_Borrowed_Books() As Total_Books from Dual;
Rollback;
--------------------------------------------------------------------------------
-- Bonus 11 : USER1 - Session 1
-- Give USER2 access to insert and check the penalty.
Grant insert , select on Penalites to USER2;

-- Lock the table and leave record 2 uncommitted. Run the USER2 insert in a second session.
Lock Table BorrowingRecords In Exclusive Mode;
Update BorrowingRecords Set Status = 'Returned', Return_Date = Sysdate Where ID = 2;
--------------------------------------------------------------------------------
-- Bonus 12 : USER1 - Session 1

-- Run this query while USER2 is waiting to see both sessions.
Select B.Username As Blocker, B.Sid As Blocker_Sid, B.Serial# As Blocker_Serial,
W.Username As Waiting_User, W.Sid As Waiting_Sid, W.Serial# As Waiting_Serial, W.Event, W.Seconds_In_Wait
From V$Session B, V$Session W
Where W.Blocking_Session = B.Sid And B.Username = 'USER1' And W.Username = 'USER2';

-- Commit or Rollback releases the lock. Rollback keeps record 2 borrowed.
Rollback;
-- Step 7 : USER2
-- Task 1 : User Management And Privileges
-- Insert the five types first because each book has a Type_ID.
select User from Dual;

insert into USER1.BookTypes(ID,Type_Name,Fee_Rate) Values(1, 'MysteryAndThriller', 5);
insert into USER1.BookTypes(ID,Type_Name,Fee_Rate) Values(2, 'Science_Fiction', 8);
insert into USER1.BookTypes(ID,Type_Name,Fee_Rate) Values(3, 'Historical_Fiction', 6);
insert into USER1.BookTypes(ID,Type_Name,Fee_Rate) Values(4, 'Personal_Development', 4);
insert into USER1.BookTypes(ID,Type_Name,Fee_Rate) Values(5, 'TechnologyAndInnovation', 10);

insert into USER1.Books(ID,Title,Author,Availability,Type_ID) Values(1, 'The Hidden Cipher', 'Adam Blake', 'Available', 1);
insert into USER1.Books(ID,Title,Author,Availability,Type_ID) Values(2, 'Beyond the Red Planet', 'Liam Carter', 'Available', 2);
insert into USER1.Books(ID,Title,Author,Availability,Type_ID) Values(3, 'Echoes of the Ancient World', 'Nora James', 'Available', 3);
insert into USER1.Books(ID,Title,Author,Availability,Type_ID) Values(4, 'The Art of Becoming', 'Daniel Reed', 'Available', 4);
insert into USER1.Books(ID,Title,Author,Availability,Type_ID) Values(5, 'Future Minds', 'Sophia Lane', 'Available', 5);
Commit;
-- Test
select * from USER1.BookTypes;
select * from USER1.Books;
--------------------------------------------------------------------------------
-- Bonus 11 : USER2 - Session 2

-- Run while USER1 holds the lock. The insert waits for the foreign key check on record 2.
insert into USER1.Penalties Values(10, 2, 2, 0, 'Bonus Test', 'Unpaid');
--------------------------------------------------------------------------------
-- Bonus 12 : USER2 - Session 2

-- When USER1 releases the lock, check the new penalty and undo the test.
select * from USER1.Penalties where ID = 10;
Rollback;

