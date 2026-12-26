-- Step 7 : USER2
-- Task 1 : User Management And Privileges
-- Insert the five types first because each book has a Type_ID.
select User from Dual;

insert into USER1.BookType(ID,Type_Name,Fee_Rate) Values(1, 'MysteryAndThriller', 5);
insert into USER1.BookType(ID,Type_Name,Fee_Rate) Values(2, 'Science_Fiction', 8);
insert into USER1.BookType(ID,Type_Name,Fee_Rate) Values(3, 'Historical_Fiction', 6);
insert into USER1.BookType(ID,Type_Name,Fee_Rate) Values(4, 'Personal_Development', 4);
insert into USER1.BookType(ID,Type_Name,Fee_Rate) Values(5, 'TechnologyAndInnovation', 10);

insert into USER1.Books(ID,Title,Author,Availability,Type_ID) Values(1, 'The Hidden Cipher', 'Adam Blake', 'Available', 1);
insert into USER1.Books(ID,Title,Author,Availability,Type_ID) Values(2, 'Beyond the Red Planet', 'Liam Carter', 'Available', 2);
insert into USER1.Books(ID,Title,Author,Availability,Type_ID) Values(3, 'Echoes of the Ancient World', 'Nora James', 'Available', 3);
insert into USER1.Books(ID,Title,Author,Availability,Type_ID) Values(4, 'The Art of Becoming', 'Daniel Reed', 'Available', 4);
insert into USER1.Books(ID,Title,Author,Availability,Type_ID) Values(5, 'Future Minds', 'Sophia Lane', 'Available', 5);
Commit;
-- Test
select * from USER1.BookType;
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

