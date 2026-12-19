---
id: my-ex-members
title: Members table
kind: write
difficulty: beginner
runtime: mysql
lesson: my-basics
skills: my-basics
ordered: true
---
## Description
Create `members` with `id` (INT AUTO_INCREMENT primary key), `email` (VARCHAR(255), required, unique), `plan` (ENUM `'free'`, `'pro'`, `'team'`, default `'free'`) and `credits` (DECIMAL(8,2), default 0). Insert:

- `ada@example.com` on the `pro` plan with 12.50 credits;
- `bob@example.com` with the default plan and credits;
- `eve@example.com` on the `team` plan with 3 credits.

Return `id, email, plan, credits` ordered by `id`.

## Objective
Use MySQL types, AUTO_INCREMENT, ENUM and defaults.

## Starter
```sql
CREATE TABLE members (id INT, email TEXT, plan TEXT, credits FLOAT);
INSERT INTO members VALUES (1, 'ada@example.com', 'pro', 12.5);
SELECT * FROM members;
```

## Solution
```sql
CREATE TABLE members (
    id      INT AUTO_INCREMENT PRIMARY KEY,
    email   VARCHAR(255) NOT NULL UNIQUE,
    plan    ENUM('free', 'pro', 'team') NOT NULL DEFAULT 'free',
    credits DECIMAL(8,2) NOT NULL DEFAULT 0
);
INSERT INTO members (email, plan, credits) VALUES ('ada@example.com', 'pro', 12.50);
INSERT INTO members (email) VALUES ('bob@example.com');
INSERT INTO members (email, plan, credits) VALUES ('eve@example.com', 'team', 3);
SELECT id, email, plan, credits FROM members ORDER BY id;
```

## Explanation
AUTO_INCREMENT numbers the rows 1, 2, 3; the defaults fill bob's plan and credits; `DECIMAL(8,2)` prints exactly two decimals.

## Hints
1. `id INT AUTO_INCREMENT PRIMARY KEY` — don't insert ids.
2. `plan ENUM('free', 'pro', 'team') NOT NULL DEFAULT 'free'`.
3. Insert bob with only his email so the defaults apply.

## Tests
```test name="Rows"
```
```test name="Column definitions"
@@query
SELECT COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE, COLUMN_DEFAULT, EXTRA FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'members' ORDER BY ORDINAL_POSITION;
```
