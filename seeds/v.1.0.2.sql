INSERT INTO shops (shop_id, address)
SELECT i, faker.address()
FROM generate_series(1, GREATEST(2, :seed_count)) AS s(i)
ON CONFLICT (shop_id) DO UPDATE SET address = EXCLUDED.address;

INSERT INTO employees (employee_id, login, password, shop_id)
SELECT
  i,
  'employee' || i,
  'password' || i,
  1 + ((i - 1) % GREATEST(2, :seed_count))
FROM generate_series(1, 3 * :seed_count) AS s(i)
ON CONFLICT (employee_id) DO UPDATE SET
  login = EXCLUDED.login,
  password = EXCLUDED.password,
  shop_id = EXCLUDED.shop_id;
