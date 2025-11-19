--Books + Genres aggregation
SELECT
    Books.title,
    STRING_AGG(Genre.genre, ', ') AS genres
FROM
    Books 
Inner JOIN
    Genre ON Books.bookID = Genre.bookID
GROUP BY
    Books.title
ORDER BY
    Books.title;

--Top 5 RomCom books ranked by borrow count

SELECT
    title,
    rank
FROM (
    SELECT
        Books.title,
        RANK() OVER (ORDER BY COUNT(Borrowing.borrowingID) DESC) as rank
    FROM
        Books 
    INNER JOIN
        Genre ON Books.bookID = Genre.bookID
    INNER JOIN
        Resources ON Books.bookID = Resources.bookID
    INNER JOIN
        Borrowing ON Resources.physicalID = Borrowing.physicalID
    WHERE
        Genre.genre = 'RomCom'
    GROUP BY
        Books.title
) 
AS BookRanking
Where
    rank <= 5
ORDER BY
    rank;
--Weakly Borrowing and returning status

SELECT
    wr.week_number,
    wr.books_borrowed,
    rb.books_returned,
    rb.books_returned_late
FROM (
    SELECT
        date_part('week', DoB) AS week_number,
        COUNT(*) AS books_borrowed
    FROM
        Borrowing
    WHERE
        date_part('week', DoB) BETWEEN 1 AND 30
    GROUP BY
        week_number
) AS wr
FULL OUTER JOIN (
    SELECT
        date_part('week', DoR) AS week_number,
        COUNT(*) AS books_returned,
        COUNT(CASE WHEN DoR > DoE THEN 1 END) AS books_returned_late
    FROM
        Borrowing
    WHERE
        date_part('week', DoR) BETWEEN 1 AND 30
    GROUP BY
        week_number
) AS rb ON wr.week_number = rb.week_number
WHERE
    wr.week_number IS NOT NULL OR rb.week_number IS NOT NULL
ORDER BY
    week_number;

--Books + Prequel info in February
SELECT
    Books.title,
    CASE
        WHEN Prequels.prequelID IS NOT NULL THEN 't'
        ELSE 'f'
    END AS every,
    Borrowing.DoB
FROM
    Books 
Inner JOIN
    Resources ON Books.bookID = Resources.bookID
Inner JOIN
    Borrowing ON Resources.physicalID = Borrowing.physicalID
LEFT JOIN
    Prequels ON Books.bookID = Prequels.bookID
WHERE
    DATE_PART('month', Borrowing.DoB)= 2
ORDER BY
    Books.title;


--Recursive Harry Potter prequel chain

WITH RECURSIVE harry_potter_series AS (
  -- Non-recursive term: select the starting point, which is the last book in the Harry Potter series
  SELECT
    b.bookID,
    b.title,
    p.prequelID
  FROM
    Books b
    LEFT JOIN Prequels p ON b.bookID = p.bookID
  WHERE
    b.bookID = 8713 -- Directly using the bookID for "Harry Potter and the Deathly Hallows"

  UNION ALL

  -- Recursive term: join with Prequels to find the previous books in the series
  SELECT
    b.bookID,
    b.title,
    p.prequelID
  FROM
    Books b
    INNER JOIN harry_potter_series hps ON b.bookID = hps.prequelID
    LEFT JOIN Prequels p ON b.bookID = p.bookID
)
SELECT
  title,
  bookID,
  prequelID
FROM
  harry_potter_series;

 --Authors whose books were returned in may

SELECT DISTINCT
    author.author,
    COUNT(Borrowing.DoR) > 0 AS returned_in_may
FROM
    Author 
Left JOIN
    Books ON Author.bookID = Books.bookID
LEFT JOIN
    Resources ON Books.bookID = Resources.bookID
LEFT JOIN
    Borrowing ON Resources.physicalID = Borrowing.physicalID
WHERE
    DATE_PART('MONTH', Borrowing.DoR) = 5 OR Borrowing.DoR IS NULL
GROUP BY
    author.author
ORDER BY
    returned_in_may DESC;

--Count available copies of each book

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
