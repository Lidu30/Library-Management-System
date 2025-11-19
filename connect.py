"""
This script connects to the PostgreSQL library database and provides basic
application functions, such as searching for books, checking availability, and
borrowing a book.
"""



import datetime
import psycopg2


"""Database connection (use environment variables for credentials in real projects)"""

# Acquire a connection to the database by specifying the credentials.
conn = psycopg2.connect(
    host="the host", 
    database="database_name",
    user="user",
    password="password")
# print(conn)

# Create a cursor. The cursor allows you to execute database queries.
cur = conn.cursor()


# Simple function to get all books with a specific genre.
def get_book_title_by_genre():
    genre = input("Please enter a genre: ")
    query = "SELECT books.title FROM books LEFT JOIN genre ON books.bookid = genre.bookid WHERE genre.genre = %s;"
    cur.execute(query, (genre,))
    result = cur.fetchall()
    titles = [row[0] for row in result]

    print(titles)

def get_all_physical_books_by_title():
    title = input("Please enter a title: ")
    query = "SELECT books.title, resources.physicalID from books join resources on books.bookid= resources.bookid where books.title =  %s;"
    cur.execute(query, (title,))
    books = cur.fetchall()
    for book in books:
        print(book)

def get_available_books():
    query = """
    SELECT B.title, COUNT(R.physicalID) AS num
    FROM Books B
    JOIN Resources R ON B.bookID = R.bookID
    LEFT JOIN (
        SELECT physicalID, MAX(DoB) AS MaxDoB
        FROM Borrowing
        GROUP BY physicalID
    ) AS LatestBorrowing ON R.physicalID = LatestBorrowing.physicalID
    LEFT JOIN Borrowing Bo ON LatestBorrowing.physicalID = Bo.physicalID AND LatestBorrowing.MaxDoB = Bo.DoB
    WHERE Bo.DoR IS NOT NULL OR Bo.physicalID IS NULL
    GROUP BY B.title
    ORDER BY B.title;
    """
    cur.execute(query)
    result = cur.fetchall()
    available_books = [(row[0], row[1]) for row in result]

    for book in available_books:
        print(f"Title: {book[0]}, Available Copies: {book[1]}")


def borrow_book():
    user_email = input("Please enter your email: ")
    
    # Check if the email exists in the database
    user_query = "SELECT userid FROM users WHERE email = %s;"
    cur.execute(user_query, (user_email,))
    user = cur.fetchone()
   
    if not user:
        print("User with this email does not exist.")
        return

    # Get the userID from the query result
    user_id = user[0]

    book_title = input("Please enter a book title: ")

    book_query = "SELECT bookID FROM Books WHERE title = %s;"
    cur.execute(book_query, (book_title,))
    book_ID = cur.fetchall()

    if not book_ID:
        print("Book with this title does not exist.")
        return

    if len(book_ID) > 1:
        print("Multiple copies of the book found. Please specify the bookID.")
        for book_IDs in book_ID:
            author_query = "SELECT author FROM Author WHERE bookID = %s;"
            cur.execute(author_query, (book_IDs,))
            authors = cur.fetchall()
            authors_str = ', '.join([author[0] for author in authors])
            print(f"Book ID: {book_IDs[0]}, Authors: {authors_str}")

        # Ask the user to input the bookID of the book they want to borrow
        selected_book_ID = int(input("Please enter the Book ID of the book you want to borrow: "))

        # Check if the selected bookID is valid
        if selected_book_ID not in [book_IDs[0] for book_IDs in book_ID]:
            print("Invalid Book ID.")
            return
        else:
            Nbook_ID = selected_book_ID
    else:
        Nbook_ID = book_ID[0][0]

    
    # Get an available physicalID from the Resources table
    resource_query = """
    Select R.physicalID
    from Books B
    JOIN Resources R ON B.bookID = R.bookID
    LEFT JOIN (
        SELECT physicalID, MAX(DoB) AS MaxDoB
        FROM Borrowing
        GROUP BY physicalID
    ) AS LatestBorrowing ON R.physicalID = LatestBorrowing.physicalID
    LEFT JOIN Borrowing Bo ON LatestBorrowing.physicalID = Bo.physicalID AND LatestBorrowing.MaxDoB = Bo.DoB
    WHERE (Bo.DoR IS NOT NULL OR Bo.physicalID IS NULL)
    AND B.bookID = %s
    LIMIT 1
"""
    cur.execute(resource_query, (Nbook_ID,))
    resource = cur.fetchone()

    if not resource:
        print("No available copies of the book.")
        return

    physical_id = resource[0]
    date_borrowing = datetime.datetime.now()
    due_date = date_borrowing + datetime.timedelta(days=7)

    # Find the borrowingID on the lastrow
    cur.execute("SELECT MAX(borrowingID) FROM Borrowing;")
    max_id = cur.fetchone()[0]

    # If the table is empty, start from 1, otherwise increment the max_id by 1
    if max_id is None:
        new_id = 1
    else:
        new_id = max_id + 1

    # Add the borrowed book to the Borrowing table
    borrowing_query = "INSERT INTO Borrowing (borrowingID, physicalID, userID, DoB, DoR, DoE) VALUES (%s, %s, %s, %s, %s, %s);"
    cur.execute(borrowing_query, (new_id, physical_id, user_id, date_borrowing, None, due_date ))
    # Commit the transaction
    conn.commit()

    print(f"Book borrowed successfully! Please return it by {due_date.strftime('%Y-%m-%d')}.")

    
if __name__ == "__main__":
    
    
    borrow_book()
    #get_available_books()
    #get_all_physical_books_by_title()
    
    # Close the connection to the database.
    conn.close()





