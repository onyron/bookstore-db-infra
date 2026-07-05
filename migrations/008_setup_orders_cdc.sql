--liquibase formatted sql

--changeset onironn:31 runInTransaction:false
GRANT USAGE ON SCHEMA public TO debezium;
GRANT SELECT ON TABLE public.orders TO debezium;
ALTER TABLE public.orders REPLICA IDENTITY FULL;
DROP PUBLICATION IF EXISTS orders_publication;
CREATE PUBLICATION orders_publication FOR TABLE public.orders;
--rollback DROP PUBLICATION IF EXISTS orders_publication;
--rollback ALTER TABLE public.orders REPLICA IDENTITY DEFAULT;
--rollback REVOKE SELECT ON TABLE public.orders FROM debezium;
--rollback REVOKE USAGE ON SCHEMA public FROM debezium;