INSERT INTO clients (client_id, phone, first_name, last_name, patronymic, birth_date)
SELECT
  i,
  '+100000' || lpad(i::text, 5, '0'),
  faker.first_name(),
  faker.last_name(),
  faker.first_name(),
  (DATE '1980-01-01' + ((i % 10000) * INTERVAL '1 day'))::date
FROM generate_series(1, 5 * :seed_count) AS s(i)
ON CONFLICT (client_id) DO UPDATE SET
  phone = EXCLUDED.phone,
  first_name = EXCLUDED.first_name,
  last_name = EXCLUDED.last_name,
  patronymic = EXCLUDED.patronymic,
  birth_date = EXCLUDED.birth_date;
