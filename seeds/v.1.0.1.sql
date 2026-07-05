INSERT INTO publishers (publisher_id, name)
SELECT i, faker.company()
FROM generate_series(1, GREATEST(3, :seed_count)) AS s(i)
ON CONFLICT (publisher_id) DO UPDATE SET name = EXCLUDED.name;

INSERT INTO series (series_id, name)
SELECT i, faker.word()
FROM generate_series(1, GREATEST(3, :seed_count)) AS s(i)
ON CONFLICT (series_id) DO UPDATE SET name = EXCLUDED.name;

INSERT INTO categories (category_id, name)
SELECT i, faker.word()
FROM generate_series(1, GREATEST(5, :seed_count)) AS s(i)
ON CONFLICT (category_id) DO UPDATE SET name = EXCLUDED.name;

INSERT INTO bindings (binding_id, name)
VALUES (1, 'hardcover'), (2, 'paperback'), (3, 'soft touch')
ON CONFLICT (binding_id) DO UPDATE SET name = EXCLUDED.name;

INSERT INTO photos (photo_id, thumbnail_photo, large_photo)
SELECT i, decode(md5(i::text), 'hex'), decode(md5((i * 1000)::text), 'hex')
FROM generate_series(1, 10 * :seed_count) AS s(i)
ON CONFLICT (photo_id) DO UPDATE SET
  thumbnail_photo = EXCLUDED.thumbnail_photo,
  large_photo = EXCLUDED.large_photo;

INSERT INTO authors (author_id, first_name, last_name, patronymic, description)
SELECT
  i,
  faker.first_name(),
  faker.last_name(),
  faker.first_name(),
  faker.text()
FROM generate_series(1, 4 * :seed_count) AS s(i)
ON CONFLICT (author_id) DO UPDATE SET
  first_name = EXCLUDED.first_name,
  last_name = EXCLUDED.last_name,
  patronymic = EXCLUDED.patronymic,
  description = EXCLUDED.description;

INSERT INTO tags (tag_id, name)
SELECT i, faker.word()
FROM generate_series(1, 3 * :seed_count) AS s(i)
ON CONFLICT (tag_id) DO UPDATE SET name = EXCLUDED.name;

INSERT INTO books (
  book_id,
  name,
  price,
  description,
  publisher_id,
  series_id,
  binding_id,
  page_count,
  publication_year,
  isbn,
  category_id,
  width,
  height,
  depth,
  weight,
  photo_id
)
SELECT
  i,
  faker.sentence(),
  300 + i * 10,
  faker.text(),
  1 + ((i - 1) % GREATEST(3, :seed_count)),
  1 + ((i - 1) % GREATEST(3, :seed_count)),
  1 + ((i - 1) % 3),
  100 + (i % 10) * 50,
  2000 + (i % 25),
  faker.isbn13(),
  1 + ((i - 1) % GREATEST(5, :seed_count)),
  15 + (i % 10),
  20 + (i % 15),
  2 + (i % 5),
  200 + (i % 15) * 100,
  i
FROM generate_series(1, 10 * :seed_count) AS s(i)
ON CONFLICT (book_id) DO UPDATE SET
  name = EXCLUDED.name,
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  publisher_id = EXCLUDED.publisher_id,
  series_id = EXCLUDED.series_id,
  binding_id = EXCLUDED.binding_id,
  page_count = EXCLUDED.page_count,
  publication_year = EXCLUDED.publication_year,
  isbn = EXCLUDED.isbn,
  category_id = EXCLUDED.category_id,
  width = EXCLUDED.width,
  height = EXCLUDED.height,
  depth = EXCLUDED.depth,
  weight = EXCLUDED.weight,
  photo_id = EXCLUDED.photo_id;

INSERT INTO book_authors (book_authors_id, book_id, author_id)
SELECT i, i, 1 + ((i - 1) % GREATEST(1, 4 * :seed_count))
FROM generate_series(1, 10 * :seed_count) AS s(i)
ON CONFLICT (book_authors_id) DO UPDATE SET
  book_id = EXCLUDED.book_id,
  author_id = EXCLUDED.author_id;

INSERT INTO book_tags (book_tags_id, book_id, tag_id)
SELECT i, i, 1 + ((i - 1) % GREATEST(1, 3 * :seed_count))
FROM generate_series(1, 10 * :seed_count) AS s(i)
ON CONFLICT (book_tags_id) DO UPDATE SET
  book_id = EXCLUDED.book_id,
  tag_id = EXCLUDED.tag_id;
