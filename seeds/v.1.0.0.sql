INSERT INTO books (
  book_id,
  name,
  price,
  description,
  page_count,
  publication_year,
  isbn,
  width,
  height,
  depth,
  weight
)
SELECT
  i,
  faker.sentence(),
  200 + i * 10,
  faker.text(),
  100 + (i % 10) * 50,
  2000 + (i % 25),
  faker.isbn13(),
  15 + (i % 10),
  20 + (i % 15),
  2 + (i % 5),
  200 + (i % 15) * 100
FROM generate_series(1, 10 * :seed_count) AS s(i)
ON CONFLICT (book_id) DO UPDATE SET
  name = EXCLUDED.name,
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  page_count = EXCLUDED.page_count,
  publication_year = EXCLUDED.publication_year,
  isbn = EXCLUDED.isbn,
  width = EXCLUDED.width,
  height = EXCLUDED.height,
  depth = EXCLUDED.depth,
  weight = EXCLUDED.weight;
