--liquibase formatted sql

--changeset onironn:12
CREATE TABLE "shops" (
  "shop_id" integer PRIMARY KEY,
  "address" text
);
--rollback drop table shops

--changeset onironn:13
CREATE TABLE "employees" (
  "employee_id" integer PRIMARY KEY,
  "login" text,
  "password" text,
  "shop_id" integer
);
ALTER TABLE "employees"
  ADD CONSTRAINT "fk_employees_shop" FOREIGN KEY ("shop_id") REFERENCES "shops" ("shop_id") DEFERRABLE INITIALLY IMMEDIATE;
--rollback alter table "employees" drop constraint "fk_employees_shop";
--rollback drop table employees