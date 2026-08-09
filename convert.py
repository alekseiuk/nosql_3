import csv
import os

# Переконуємося, що папка import існує (на всяк випадок)
os.makedirs('import', exist_ok=True)

# 1. Фільми
with open('import/movies.dat', encoding='latin-1') as f_in, \
     open('import/movies.csv', 'w', newline='', encoding='utf-8') as f_out:
    writer = csv.writer(f_out)
    writer.writerow(['movieId', 'title', 'year', 'genres'])
    for line in f_in:
        parts = line.strip().split('::')
        # parts[1] виглядає як "Toy Story (1995)"
        raw_title = parts[1]
        title = raw_title[:-7].strip() # Забираємо останні 7 символів " (YYYY)"
        year = raw_title[-5:-1]        # Витягуємо самі цифри "YYYY"
        writer.writerow([parts[0], title, year, parts[2]])

# 2. Оцінки
with open('import/ratings.dat', encoding='latin-1') as f_in, \
     open('import/ratings.csv', 'w', newline='', encoding='utf-8') as f_out:
    writer = csv.writer(f_out)
    writer.writerow(['userId', 'movieId', 'rating', 'timestamp'])
    for line in f_in:
        parts = line.strip().split('::')
        writer.writerow(parts)

# 3. Користувачі
with open('import/users.dat', encoding='latin-1') as f_in, \
     open('import/users.csv', 'w', newline='', encoding='utf-8') as f_out:
    writer = csv.writer(f_out)
    writer.writerow(['userId', 'gender', 'age', 'occupation', 'zip'])
    for line in f_in:
        parts = line.strip().split('::')
        writer.writerow(parts)

print("Конвертація успішно завершена! Файли збережено у папці import/")