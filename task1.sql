create database onlinebook_db;
use onlinebook_db;

create table authors(
			author_id int primary key,
            author_name varchar(50)
);

insert into authors
values (1,'jack'),
		(2,'rose'),
        (3,'kim'),
        (4,'bush'),
        (5,'trump');
        
create table genres(
			genre_id int primary key,
            genre_name varchar(50)
);

insert into genres
values (1,'mystry'),
		(2,'horror'),
        (3,'magical'),
        (4,'thriler'),
        (5,'drama');
        
        
create table publishers(
			publisher_id int primary key,
            publisher_name varchar(50),
            publisher_city varchar(50)
);
        
insert into publishers
values (1,'joy publisher','chennai'),
(2,'king publisher','bangalore'),
(3,'red publisher','mumbai');


create table books(
		book_id int primary key,
        title varchar(100),
        publication_date date,
        price decimal(5,2),
        publisher_id int,
        genre_id int,
        author_id int,
        foreign key (publisher_id) references publishers(publisher_id),
        foreign key (genre_id) references genres(genre_id),
        foreign key (author_id) references authors(author_id)
);


insert into books
values (1,'art of money','2024-6-10',150,1,1,3),
(2,'my magical ring','2024-6-10',250,2,2,1),
(3,'family things','2024-6-10',320,2,5,5),
(4,'ghost place','2024-6-10',350,1,2,4),
(5,'happy place','2024-6-10',400,3,5,2),
(6,'king','2024-6-10',500,3,4,2);


CREATE INDEX idx_title ON books(title);
CREATE INDEX idx_author_id ON books(author_id);

select * from books
where title='happy place' or author_id = 3;



SELECT 
    b.book_id,
    b.title,
    a.author_name,
    p.publisher_name,
    g.genre_name,
    b.publication_date,
    b.price
FROM books b
JOIN authors a ON b.author_id = a.author_id
JOIN publishers p ON b.publisher_id = p.publisher_id
JOIN genres g ON b.genre_id = g.genre_id;


CREATE TABLE book_sales (
    sale_id INT PRIMARY KEY AUTO_INCREMENT,
    book_id INT,
    sale_date DATE,
    quantity INT,
    FOREIGN KEY (book_id) REFERENCES books(book_id)
);


INSERT INTO book_sales (book_id, sale_date, quantity) VALUES
(1, '2025-05-10', 5),
(1, '2025-05-15', 3),
(1, '2025-06-10', 2),
(2, '2025-05-20', 4),
(2, '2025-06-11', 7),
(3, '2025-05-05', 6),
(3, '2025-07-01', 3),
(4, '2025-06-15', 9),
(4, '2025-07-10', 1),
(5, '2025-07-20', 8),
(5, '2025-07-22', 6),
(3, '2025-06-05', 4),
(2, '2025-07-15', 5),
(1, '2025-07-18', 7);



CREATE TABLE monthly_sales_summary (
    summary_id INT PRIMARY KEY AUTO_INCREMENT,
    book_id INT,
    year INT,
    month INT,
    total_quantity_sold INT,
    total_revenue DECIMAL(10, 2),
    FOREIGN KEY (book_id) REFERENCES books(book_id)
);


INSERT INTO monthly_sales_summary (book_id, year, month, total_quantity_sold, total_revenue)
SELECT
    bs.book_id,
    YEAR(bs.sale_date),
    MONTH(bs.sale_date),
    SUM(bs.quantity),
    SUM(bs.quantity * b.price)
FROM
    book_sales bs
JOIN
    books b ON bs.book_id = b.book_id
GROUP BY
    bs.book_id, YEAR(bs.sale_date), MONTH(bs.sale_date)
ORDER BY
    YEAR(bs.sale_date), MONTH(bs.sale_date), SUM(bs.quantity) DESC;



SELECT
    b.title,
    a.author_name,
    SUM(bs.quantity) AS total_sold
FROM
    book_sales bs
JOIN
    books b ON bs.book_id = b.book_id
JOIN
    authors a ON b.author_id = a.author_id
GROUP BY
    b.book_id, b.title, a.author_name
ORDER BY
    total_sold DESC
LIMIT 3 OFFSET 0;

