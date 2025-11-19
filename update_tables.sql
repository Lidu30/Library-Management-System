-- Foreign key constraints

ALTER TABLE Resources
ADD CONSTRAINT fk_resources_bookid_books
FOREIGN KEY (bookID) REFERENCES Books(bookID);

ALTER TABLE Prequels
ADD CONSTRAINT fk_prequels_bookid_books
    FOREIGN KEY (bookID) REFERENCES Books(bookID),
ADD CONSTRAINT fk_prequels_prequelid_books
    FOREIGN KEY (prequelID) REFERENCES Books(bookID);

ALTER TABLE Edition
ADD CONSTRAINT fk_edition_bookid_books
FOREIGN KEY (bookID) REFERENCES Books(bookID);

ALTER TABLE Author
ADD CONSTRAINT fk_author_bookid_books
FOREIGN KEY (bookID) REFERENCES Books(bookID);

ALTER TABLE Genre
ADD CONSTRAINT fk_genre_bookid_books
FOREIGN KEY (bookID) REFERENCES Books(bookID);

ALTER TABLE Language
ADD CONSTRAINT fk_language_bookid_books
FOREIGN KEY (bookID) REFERENCES Books(bookID);

ALTER TABLE Students
ADD CONSTRAINT fk_students_userid_users
FOREIGN KEY (userID) REFERENCES Users(userID);

ALTER TABLE Admins
ADD CONSTRAINT fk_admins_userid_users
FOREIGN KEY (userID) REFERENCES Users(userID);

ALTER TABLE Borrowing
ADD CONSTRAINT fk_borrowing_physicalid_resources
    FOREIGN KEY (physicalID) REFERENCES Resources(physicalID),
ADD CONSTRAINT fk_borrowing_userid_users
    FOREIGN KEY (userID) REFERENCES Users(userID);

ALTER TABLE Fines
ADD CONSTRAINT fk_fines_borrowingid_borrowing
FOREIGN KEY (borrowingID) REFERENCES Borrowing(borrowingID);

ALTER TABLE Transactions
ADD CONSTRAINT fk_transactions_borrowingid_fines
FOREIGN KEY (borrowingID) REFERENCES Fines(borrowingID);



-- Not-null constraints

ALTER TABLE Books
ALTER COLUMN title SET NOT NULL,
ALTER COLUMN pages SET NOT NULL;

ALTER TABLE Users
ALTER COLUMN name SET NOT NULL,
ALTER COLUMN address SET NOT NULL,
ALTER COLUMN email SET NOT NULL;

ALTER TABLE Borrowing
ALTER COLUMN DoB SET NOT NULL,
ALTER COLUMN DoE SET NOT NULL;

ALTER TABLE Edition
ALTER COLUMN ISBN SET NOT NULL;

ALTER TABLE Fines
ALTER COLUMN Amount SET NOT NULL;



-- Check constraints

ALTER TABLE Fines
ADD CONSTRAINT check_fines_amount_nonneg
CHECK (Amount > 0);

ALTER TABLE Books
ADD CONSTRAINT check_books_pages_nonneg
CHECK (pages > 0);

ALTER TABLE Edition
ADD CONSTRAINT check_edition_edition_nonneg
CHECK (edition > 0);

ALTER TABLE Borrowing
ADD CONSTRAINT check_borrowing_dor_not_before_dob
CHECK (DoR IS NULL OR DoR >= DoB);

ALTER TABLE Users
ADD CONSTRAINT check_users_email_kth
CHECK (email LIKE '%@kth.se');
