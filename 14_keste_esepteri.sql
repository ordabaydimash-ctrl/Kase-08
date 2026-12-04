-- =============================================================
-- КІТАПХАНАНЫ БАСҚАРУ ЖҮЙЕСІ: 14 КЕСТЕ БОЙЫНША ЕСЕПТЕР
-- Дерекқор: PostgreSQL (pgAdmin 4)
-- Қолдану: library_db дерекқорын таңдап, Query Tool терезесінде
-- осы файлдың барлық сұранысын орындаңыз (F5).
-- Ескерту: бұл файл тек SELECT сұраныстарынан тұрады, деректерді өзгертпейді.
-- =============================================================

-- 1. ОҚЫРМАНДАР ЕСЕБІ
SELECT id, full_name, email, phone, registered_at, status
FROM readers
ORDER BY registered_at DESC, full_name;

-- 2. КІТАПТАР ЕСЕБІ
SELECT b.id, b.title, b.isbn, p.name AS publisher,
       c.name AS category, b.published_year
FROM books b
LEFT JOIN publishers p ON p.id = b.publisher_id
LEFT JOIN categories c ON c.id = b.category_id
ORDER BY b.title;

-- 3. АВТОРЛАР ЕСЕБІ
SELECT id, full_name
FROM authors
ORDER BY full_name;

-- 4. КІТАП - АВТОР БАЙЛАНЫСЫ ЕСЕБІ
SELECT b.id AS book_id, b.title, a.id AS author_id, a.full_name AS author_name
FROM book_authors ba
JOIN books b ON b.id = ba.book_id
JOIN authors a ON a.id = ba.author_id
ORDER BY b.title, a.full_name;

-- 5. БАСПАЛАР ЕСЕБІ (әр баспаның кітап саны)
SELECT p.id, p.name, p.city, COUNT(b.id) AS books_count
FROM publishers p
LEFT JOIN books b ON b.publisher_id = p.id
GROUP BY p.id, p.name, p.city
ORDER BY books_count DESC, p.name;

-- 6. САНАТТАР ЕСЕБІ (әр санаттағы кітап саны)
SELECT c.id, c.name, COUNT(b.id) AS books_count
FROM categories c
LEFT JOIN books b ON b.category_id = c.id
GROUP BY c.id, c.name
ORDER BY books_count DESC, c.name;

-- 7. КІТАП ДАНАЛАРЫ ЕСЕБІ (қолжетімділік күйі бойынша)
SELECT bc.status, COUNT(*) AS copies_count
FROM book_copies bc
GROUP BY bc.status
ORDER BY bc.status;

-- 8. ФИЛИАЛДАР ЕСЕБІ (әр филиалдағы кітап даналары)
SELECT br.id, br.name, br.address, COUNT(bc.id) AS copies_count
FROM branches br
LEFT JOIN book_copies bc ON bc.branch_id = br.id
GROUP BY br.id, br.name, br.address
ORDER BY br.name;

-- 9. КІТАП БЕРУ ЕСЕБІ
SELECT bo.id AS borrowing_id, r.full_name AS reader,
       b.title AS book_title, bc.inventory_code,
       bo.borrowed_at, bo.due_date, bo.status,
       e.full_name AS employee
FROM borrowings bo
JOIN readers r ON r.id = bo.reader_id
JOIN book_copies bc ON bc.id = bo.copy_id
JOIN books b ON b.id = bc.book_id
LEFT JOIN employees e ON e.id = bo.employee_id
ORDER BY bo.borrowed_at DESC, bo.id DESC;

-- 10. БРОНЬ / АЛДЫН АЛА ТАПСЫРЫС ЕСЕБІ
SELECT rs.id AS reservation_id, r.full_name AS reader,
       b.title AS book_title, rs.reserved_at, rs.status
FROM reservations rs
JOIN readers r ON r.id = rs.reader_id
JOIN books b ON b.id = rs.book_id
ORDER BY rs.reserved_at DESC, rs.id DESC;

-- 11. ҚАЙТАРЫЛҒАН КІТАПТАР ЕСЕБІ
SELECT ret.id AS return_id, bo.id AS borrowing_id,
       r.full_name AS reader, b.title AS book_title,
       ret.returned_at, ret.condition_note
FROM returns ret
JOIN borrowings bo ON bo.id = ret.borrowing_id
JOIN readers r ON r.id = bo.reader_id
JOIN book_copies bc ON bc.id = bo.copy_id
JOIN books b ON b.id = bc.book_id
ORDER BY ret.returned_at DESC, ret.id DESC;

-- 12. АЙЫППҰЛДАР ЕСЕБІ (күйі бойынша саны мен жалпы сомасы)
SELECT f.status, COUNT(*) AS fines_count,
       COALESCE(SUM(f.amount), 0) AS total_fine_amount
FROM fines f
GROUP BY f.status
ORDER BY f.status;

-- 13. ТӨЛЕМДЕР ЕСЕБІ
SELECT p.id AS payment_id, f.id AS fine_id,
       r.full_name AS reader, p.amount, p.paid_at, p.method,
       f.status AS fine_status
FROM payments p
JOIN fines f ON f.id = p.fine_id
JOIN borrowings bo ON bo.id = f.borrowing_id
JOIN readers r ON r.id = bo.reader_id
ORDER BY p.paid_at DESC, p.id DESC;

-- 14. ҚЫЗМЕТКЕРЛЕР ЕСЕБІ (әр қызметкер рәсімдеген кітап беру саны)
SELECT e.id, e.full_name, e.email, br.name AS branch,
       COUNT(bo.id) AS borrowings_count
FROM employees e
LEFT JOIN branches br ON br.id = e.branch_id
LEFT JOIN borrowings bo ON bo.employee_id = e.id
GROUP BY e.id, e.full_name, e.email, br.name
ORDER BY borrowings_count DESC, e.full_name;

-- =============================================================
-- ЕСЕПТЕР АЯҚТАЛДЫ: барлығы 14 SELECT сұранысы.
-- =============================================================
