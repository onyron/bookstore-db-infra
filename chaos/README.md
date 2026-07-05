# Отчет по тестированию отказоустойчивости

## Сценарий 1 — отказ primary PostgreSQL.
**Получение текущего лидера.**  
Ввод:
```bash  
docker compose exec patroni1 patronictl -c /etc/patroni/patronictl.yml list  
```
Вывод:
```text  
Cluster: pbd-cluster (7637905381220864031) ----+-------------+-----+------------+-----+  
| Member   | Host     | Role    | State     | TL | Receive LSN | Lag | Replay LSN | Lag |
+----------+----------+---------+-----------+----+-------------+-----+------------+-----+
| patroni1 | patroni1 | Leader  | running   |  1 |             |     |            |     |
| patroni2 | patroni2 | Replica | streaming |  1 |   0/3679C70 |   0 |  0/3679C70 |   0 |
+----------+----------+---------+-----------+----+-------------+-----+------------+-----+
```

**Подключение к БД через HAProxy.**
```bash
psql -h localhost -p 5432 -U user -d db
```

**Проверка записи.**  
Ввод:
```bash
create table if not exists ha_test(id int primary key, note text);
insert into ha_test values (1, 'before failover') on conflict (id) do update set note = excluded.note;
select * from ha_test;
```
Вывод:
```text
 id |      note
----+-----------------
  1 | before failover
```


**Остановка лидера.**
```bash
docker compose stop patroni1
```

**Получение нового лидера.**  
Ввод:
```bash
docker compose exec patroni2 patronictl -c /etc/patroni/patronictl.yml list
```

Вывод:
```text
+ Cluster: pbd-cluster (7637905381220864031) -+-------------+-----+------------+-----+
| Member   | Host     | Role   | State   | TL | Receive LSN | Lag | Replay LSN | Lag |
+----------+----------+--------+---------+----+-------------+-----+------------+-----+
| patroni2 | patroni2 | Leader | running |  2 |             |     |            |     |
+----------+----------+--------+---------+----+-------------+-----+------------+-----+
```

**Проверка записи.**  
Ввод:
```bash
insert into ha_test values (2, 'after failover') on conflict (id) do update set note = excluded.note;
select * from ha_test order by id;
```

Вывод:
```text
не удалось получить данные с сервера: Software caused connection abort (0x00002745/10053)
Подключение к серверу потеряно. Попытка восстановления удачна.
```

**Проверка записи после восстановления подключения.**  
Ввод:
```bash
insert into ha_test values (2, 'after failover') on conflict (id) do update set note = excluded.note;
select * from ha_test order by id;
```

Вывод:
```text
INSERT 0 1
db=# select * from ha_test order by id;
 id |      note
----+-----------------
  1 | before failover
  2 | after failover
```


## Сценарий 2 — потеря связи с etcd
**Запуск цикла запросов**
```bash
while($true) {psql -h localhost -p 5432 -U user -d db -c "insert into ha_test(id,note) values(1, 'etcd test') on conflict (id) do update set note=excluded.note;"; Start-Sleep -Seconds 1}
```

**Запуск инъекции отказа**
```bash
docker compose run --rm pumba netem --duration 1m loss --percent 100 "re2:etcd"
```

**Реакция Patroni на недоступность DCS**
```bash
patroni1-1  | 2026-06-15 10:30:21,131 ERROR: Error communicating with DCS
```

**Ошибка при попытке INSERT**
```bash
ERROR:  cannot execute INSERT in a read-only transaction
```

**Ошибка подключения у клиентов**
```bash
psql: error: connection to server at "localhost" (::1), port 5432 failed: server closed the connection unexpectedly
        This probably means the server terminated abnormally
        before or while processing the request.
```

## Графики в Grafana
#### График 1. Операции записи.
![График операций записи](./images/insert.jpg)

#### График 2. Транзакции.
![График транзакций](./images/transactions.jpg)