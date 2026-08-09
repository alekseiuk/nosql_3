// 1. СТВОРЕННЯ ІНДЕКСІВ (КОНСТРЕЙНТІВ)
CREATE CONSTRAINT user_id IF NOT EXISTS FOR (u:User) REQUIRE u.userId IS UNIQUE;
CREATE CONSTRAINT movie_id IF NOT EXISTS FOR (m:Movie) REQUIRE m.movieId IS UNIQUE;
CREATE CONSTRAINT genre_name IF NOT EXISTS FOR (g:Genre) REQUIRE g.name IS UNIQUE;

// 2. ЗАВАНТАЖЕННЯ КОРИСТУВАЧІВ
LOAD CSV WITH HEADERS FROM 'file:///users.csv' AS row
MERGE (u:User {userId: toInteger(row.userId)})
ON CREATE SET 
    u.gender = row.gender,
    u.age = toInteger(row.age),
    u.occupation = toInteger(row.occupation),
    u.zip = row.zip;

// 3. ЗАВАНТАЖЕННЯ ФІЛЬМІВ ТА ЖАНРІВ
// Тут ми одразу розділяємо жанри (знак '|') і створюємо зв'язки Movie-Genre
LOAD CSV WITH HEADERS FROM 'file:///movies.csv' AS row
MERGE (m:Movie {movieId: toInteger(row.movieId)})
ON CREATE SET 
    m.title = row.title,
    m.year = toInteger(row.year)
WITH m, row
UNWIND split(row.genres, '|') AS genreName
MERGE (g:Genre {name: genreName})
MERGE (m)-[:IN_GENRE]->(g);

// 4. ЗАВАНТАЖЕННЯ ОЦІНОК (РЕБЕР) БАТЧАМИ ПО 10 000
CALL apoc.periodic.iterate(
  "LOAD CSV WITH HEADERS FROM 'file:///ratings.csv' AS row RETURN row",
  "MATCH (u:User {userId: toInteger(row.userId)})
   MATCH (m:Movie {movieId: toInteger(row.movieId)})
   MERGE (u)-[r:RATED]->(m)
   ON CREATE SET 
       r.rating = toInteger(row.rating), 
       r.timestamp = toInteger(row.timestamp)",
  {batchSize: 10000, parallel: false}
);