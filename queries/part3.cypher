// ==========================================
// БАЗОВІ ЗАПИТИ
// ==========================================

// Запит 1. Знайти всі фільми жанру «Thriller» із середнім рейтингом вище 4.0.
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre {name: 'Thriller'})
MATCH (m)<-[r:RATED]-(:User)
WITH m, avg(r.rating) AS avgRating
WHERE avgRating > 4.0
RETURN m.title AS MovieTitle, round(avgRating * 100) / 100.0 AS AverageRating
ORDER BY avgRating DESC;

// Запит 2. Знайти користувачів, які поставили оцінку 5 більш ніж 50 фільмам.
MATCH (u:User)-[r:RATED]->(m:Movie)
WHERE r.rating = 5
WITH u, count(m) AS fiveStarCount
WHERE fiveStarCount > 50
RETURN u.userId AS UserId, fiveStarCount
ORDER BY fiveStarCount DESC;


// ==========================================
// ЗАПИТИ СЕРЕДНЬОГО РІВНЯ
// ==========================================

// Запит 3. Знайти фільми, які обидва користувачі (userId=1 і userId=2) оцінили високо (рейтинг >= 4).
MATCH (u1:User {userId: 1})-[r1:RATED]->(m:Movie)<-[r2:RATED]-(u2:User {userId: 2})
WHERE r1.rating >= 4 AND r2.rating >= 4
RETURN m.title AS MovieTitle, r1.rating AS User1Rating, r2.rating AS User2Rating;

// Запит 4. Знайти жанри, чиї фільми стабільно отримують високі оцінки.
MATCH (:User)-[r:RATED]->(:Movie)-[:IN_GENRE]->(g:Genre)
WITH g.name AS Genre, count(r) AS totalRatings, avg(r.rating) AS avgRating
WHERE totalRatings > 1000 // Відсікаємо статистичні аномалії
RETURN Genre, round(avgRating * 100) / 100.0 AS AverageRating, totalRatings
ORDER BY avgRating DESC;


// ==========================================
// СКЛАДНІ ЗАПИТИ
// ==========================================

// Запит 5. Рекомендація «користувачі зі схожими смаками також дивилися» (для User 1).
// Знаходимо схожих користувачів (оцінили ті самі фільми на >= 4)
MATCH (u1:User {userId: 1})-[r1:RATED]->(m:Movie)<-[r2:RATED]-(u2:User)
WHERE r1.rating >= 4 AND r2.rating >= 4
WITH u1, u2, count(m) AS similarityScore
ORDER BY similarityScore DESC LIMIT 20 // Беремо топ-20 "двійників" за смаком

// Шукаємо, що вони високо оцінили, але чого ще не бачив User 1
MATCH (u2)-[r3:RATED]->(rec:Movie)
WHERE r3.rating >= 4 AND NOT (u1)-[:RATED]->(rec)
WITH rec, count(DISTINCT u2) AS timesRecommended, avg(r3.rating) AS avgRatingFromSimilars
RETURN rec.title AS RecommendedMovie, timesRecommended, round(avgRatingFromSimilars * 100) / 100.0 AS AverageRatingFromSimilars
ORDER BY timesRecommended DESC, avgRatingFromSimilars DESC
LIMIT 10;

// Запит 6. Знайти найкоротший ланцюжок зв’язку між двома користувачами через спільні фільми.
MATCH p = shortestPath((u1:User {userId: 1})-[:RATED*]-(u2:User {userId: 50}))
RETURN length(p) AS PathLength, 
       [n IN nodes(p) | coalesce(n.title, "User " + toString(n.userId))] AS PathNodes;