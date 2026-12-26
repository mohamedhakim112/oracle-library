# Oracle library management

The [combined script](Library_Management_System.sql) brings the four database sessions together for reference. Use the individual files and follow their numbered sections when running the exercises. The file order differs from the order in which the sessions interact.

## Session sequence

Use SQL*Plus or a compatible script runner on a disposable Oracle development database. Review the container names `XEPDB1` and `ORCLPDB` before executing statements. The setup grants broad privileges, creates users and includes a test user cleanup command.

| Step | Session | Action |
| --- | --- | --- |
| 1 | [SYS](Library_Project.sql) | Create the `Manger` account and grant user administration privileges. |
| 2 | [Manger](Manger.sql) | Create `USER1` and `USER2`. |
| 3 | [SYS](Library_Project.sql) | Grant the schema and session privileges. Keep test-user cleanup for later. |
| 4–6 | [USER1](USER1.sql) | Create the library schema, seed its records and grant access to the second session. |
| 7 | [USER2](USER2.sql) | Insert book types before books and commit. |
| 8–10 | USER1 → Manger → USER1 | Set up the audit trigger, create the test user and inspect the log. |

The setup prompts for local passwords. Step 1 includes a password change, so connect using the second value. The spelling `Manger` matches the original schema scripts.

## Exercises

Continue with the numbered tasks in [USER1.sql](USER1.sql) to explore overdue notices, dynamic fees, validation, auditing, loan history, returns and suspension. The final locking exercises require two concurrent sessions. Follow the comments in both [USER1.sql](USER1.sql) and [USER2.sql](USER2.sql) before committing or rolling back.
