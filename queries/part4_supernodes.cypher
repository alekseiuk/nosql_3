// Запит 1. Топ-5 фільмів-супервузлів (за кількістю оцінок)
MATCH (m:Movie)<-[r:RATED]-()
RETURN m.title AS MovieTitle, count(r) AS Degree
ORDER BY Degree DESC
LIMIT 5;

// Запит 2. Топ-5 користувачів-супервузлів (найактивніші критики)
MATCH (u:User)-[r:RATED]->()
RETURN u.userId AS UserId, count(r) AS Degree
ORDER BY Degree DESC
LIMIT 5;

// Запит 3. Топ-5 жанрів-супервузлів (за кількістю фільмів)
MATCH (g:Genre)<-[r:IN_GENRE]-(m:Movie)
RETURN g.name AS GenreName, count(r) AS Degree
ORDER BY Degree DESC
LIMIT 5;