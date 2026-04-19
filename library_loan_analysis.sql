DROP TABLE IF EXISTS IssuedBooks;
DROP TABLE IF EXISTS Students;
DROP TABLE IF EXISTS Books;

CREATE TABLE Books (
    BookID INT PRIMARY KEY,
    Title VARCHAR(150) NOT NULL,
    Author VARCHAR(100) NOT NULL,
    Category VARCHAR(50) NOT NULL
);

CREATE TABLE Students (
    StudentID INT PRIMARY KEY,
    StudentName VARCHAR(100) NOT NULL,
    Email VARCHAR(150) UNIQUE,
    CollegeName VARCHAR(120) NOT NULL,
    AccountStatus VARCHAR(20) NOT NULL DEFAULT 'Active'
);

CREATE TABLE IssuedBooks (
    IssueID INT PRIMARY KEY,
    BookID INT NOT NULL,
    StudentID INT NOT NULL,
    IssueDate DATE NOT NULL,
    ReturnDate DATE,
    FOREIGN KEY (BookID) REFERENCES Books(BookID),
    FOREIGN KEY (StudentID) REFERENCES Students(StudentID)
);

INSERT INTO Books (BookID, Title, Author, Category) VALUES
(101, 'Wings of Fire', 'A. P. J. Abdul Kalam', 'Biography'),
(102, 'Train to Pakistan', 'Khushwant Singh', 'Fiction'),
(103, 'The Discovery of India', 'Jawaharlal Nehru', 'History'),
(104, 'Concepts of Physics', 'H. C. Verma', 'Science'),
(105, 'Malgudi Days', 'R. K. Narayan', 'Fiction'),
(106, 'India After Gandhi', 'Ramachandra Guha', 'History');

INSERT INTO Students (StudentID, StudentName, Email, CollegeName, AccountStatus) VALUES
(1, 'Aarav Sharma', 'aarav.sharma@cuc.edu.in', 'Chandigarh University College', 'Active'),
(2, 'Priya Verma', 'priya.verma@cuc.edu.in', 'Chandigarh University College', 'Active'),
(3, 'Rohan Mehta', 'rohan.mehta@cuc.edu.in', 'Chandigarh University College', 'Active'),
(4, 'Sneha Kapoor', 'sneha.kapoor@cuc.edu.in', 'Chandigarh University College', 'Active'),
(5, 'Kunal Singh', 'kunal.singh@cuc.edu.in', 'Chandigarh University College', 'Active');

INSERT INTO IssuedBooks (IssueID, BookID, StudentID, IssueDate, ReturnDate) VALUES
(1001, 101, 1, CURDATE() - INTERVAL 20 DAY, NULL),
(1002, 103, 2, CURDATE() - INTERVAL 18 DAY, NULL),
(1003, 105, 3, CURDATE() - INTERVAL 10 DAY, CURDATE() - INTERVAL 2 DAY),
(1004, 104, 4, CURDATE() - INTERVAL 5 DAY, NULL),
(1005, 106, 1, CURDATE() - INTERVAL 40 DAY, CURDATE() - INTERVAL 20 DAY),
(1006, 102, 5, CURDATE() - INTERVAL 4 YEAR, CURDATE() - INTERVAL 3 YEAR - INTERVAL 10 MONTH);

SELECT
    ib.IssueID,
    s.StudentName,
    s.CollegeName,
    b.Title,
    b.Category,
    ib.IssueDate,
    DATEDIFF(CURDATE(), ib.IssueDate) AS DaysBorrowed,
    DATEDIFF(CURDATE(), ib.IssueDate) - 14 AS OverdueDays,
    (DATEDIFF(CURDATE(), ib.IssueDate) - 14) * 5 AS PenaltyAmount
FROM IssuedBooks ib
JOIN Students s ON s.StudentID = ib.StudentID
JOIN Books b ON b.BookID = ib.BookID
WHERE ib.ReturnDate IS NULL
  AND DATEDIFF(CURDATE(), ib.IssueDate) > 14
ORDER BY OverdueDays DESC;

SELECT
    b.Category,
    COUNT(*) AS TotalBorrows
FROM IssuedBooks ib
JOIN Books b ON b.BookID = ib.BookID
GROUP BY b.Category
ORDER BY TotalBorrows DESC;

UPDATE Students s
SET s.AccountStatus = 'Inactive'
WHERE NOT EXISTS (
    SELECT 1
    FROM IssuedBooks ib
    WHERE ib.StudentID = s.StudentID
      AND ib.IssueDate >= CURDATE() - INTERVAL 3 YEAR
);

SELECT StudentID, StudentName, AccountStatus
FROM Students
ORDER BY StudentID;
