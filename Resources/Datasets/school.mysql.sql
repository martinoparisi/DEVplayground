-- MySQL variant of school.sql (TEXT columns become VARCHAR so they can be keys, REAL becomes DECIMAL).
-- Sample school: students, courses and enrollments with grades.
CREATE TABLE students (
    id    INTEGER PRIMARY KEY,
    name  VARCHAR(100) NOT NULL,
    year  INTEGER NOT NULL CHECK (year BETWEEN 1 AND 5)
);

CREATE TABLE courses (
    id      INTEGER PRIMARY KEY,
    title   VARCHAR(100) NOT NULL UNIQUE,
    credits INTEGER NOT NULL
);

CREATE TABLE enrollments (
    student_id INTEGER NOT NULL REFERENCES students(id),
    course_id  INTEGER NOT NULL REFERENCES courses(id),
    grade      INTEGER CHECK (grade BETWEEN 18 AND 30),
    PRIMARY KEY (student_id, course_id)
);

INSERT INTO students (id, name, year) VALUES
 (1, 'Sofia', 1), (2, 'Marco', 2), (3, 'Giulia', 2), (4, 'Luca', 3), (5, 'Chiara', 1), (6, 'Matteo', 3);

INSERT INTO courses (id, title, credits) VALUES
 (1, 'Programming', 12), (2, 'Databases', 9), (3, 'Calculus', 9), (4, 'Networks', 6);

INSERT INTO enrollments (student_id, course_id, grade) VALUES
 (1, 1, 28), (1, 3, NULL),
 (2, 1, 24), (2, 2, 30), (2, 3, 21),
 (3, 1, 30), (3, 2, 27),
 (4, 2, 19), (4, 4, 25),
 (5, 1, NULL),
 (6, 3, 26), (6, 4, 28);
