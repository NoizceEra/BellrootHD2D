-- Disposable account-bound Underroot authority overlay. Not a live migration.
-- Existing account repository and expedition functions share one PostgreSQL database.
-- Only trusted backend roles can invoke these wrappers.
GRANT USAGE ON SCHEMA public TO travel_owner;
GRANT SELECT ON public.player_accounts,public.player_characters TO travel_owner;
-- Row share locks require UPDATE privilege; no wrapper can update these columns.
GRANT UPDATE(status) ON public.player_accounts TO travel_owner;
GRANT UPDATE(updated_at) ON public.player_characters TO travel_owner;
CREATE FUNCTION travel_qa.bound_owner(p_account text,p_character text)
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,travel_qa AS $$
BEGIN
 IF p_account IS NULL OR p_character IS NULL OR p_account !~ '^[0-9a-fA-F-]{36}$' OR p_character !~ '^[0-9a-fA-F-]{36}$' THEN RETURN false; END IF;
 -- Compare as text: malformed UUIDs fail closed without throwing.
 PERFORM a.account_id FROM public.player_accounts a JOIN public.player_characters c ON c.account_id=a.account_id
 WHERE a.account_id::text=p_account AND c.character_id::text=p_character AND a.status='active' FOR SHARE OF a,c;
 RETURN FOUND;
END $$;
ALTER FUNCTION travel_qa.bound_owner(text,text) OWNER TO travel_owner;
REVOKE ALL ON FUNCTION travel_qa.bound_owner(text,text) FROM PUBLIC,anon,authenticated,travel_worker;
ALTER FUNCTION travel_qa.snapshot(text,text) RENAME TO snapshot_inner;
ALTER FUNCTION travel_qa.travel(text,text,text,text,jsonb) RENAME TO travel_inner;
ALTER FUNCTION travel_qa.step(text,text,text,bigint,float8,float8,integer) RENAME TO step_inner;
REVOKE ALL ON FUNCTION travel_qa.snapshot_inner(text,text),travel_qa.travel_inner(text,text,text,text,jsonb),travel_qa.step_inner(text,text,text,bigint,float8,float8,integer) FROM PUBLIC,anon,authenticated,travel_worker;
CREATE FUNCTION travel_qa.snapshot(p_account text,p_character text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,travel_qa AS $$
BEGIN
 IF NOT travel_qa.bound_owner(p_account,p_character) THEN RETURN travel_qa.denied('unauthorized'); END IF;
 RETURN travel_qa.snapshot_inner(p_account,p_character);
END $$;
CREATE FUNCTION travel_qa.travel(p_account text,p_character text,p_instance text,p_protocol text,p_request jsonb)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,travel_qa AS $$
BEGIN
 IF NOT travel_qa.bound_owner(p_account,p_character) THEN RETURN travel_qa.denied('unauthorized'); END IF;
 RETURN travel_qa.travel_inner(p_account,p_character,p_instance,p_protocol,p_request);
END $$;
CREATE FUNCTION travel_qa.step(p_account text,p_character text,p_instance text,p_revision bigint,p_dx float8,p_dz float8,p_ms integer)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,travel_qa AS $$
BEGIN
 IF NOT travel_qa.bound_owner(p_account,p_character) THEN RETURN travel_qa.denied('unauthorized'); END IF;
 RETURN travel_qa.step_inner(p_account,p_character,p_instance,p_revision,p_dx,p_dz,p_ms);
END $$;
ALTER FUNCTION travel_qa.snapshot(text,text) OWNER TO travel_owner;
ALTER FUNCTION travel_qa.travel(text,text,text,text,jsonb) OWNER TO travel_owner;
ALTER FUNCTION travel_qa.step(text,text,text,bigint,float8,float8,integer) OWNER TO travel_owner;
REVOKE ALL ON FUNCTION travel_qa.snapshot(text,text),travel_qa.travel(text,text,text,text,jsonb),travel_qa.step(text,text,text,bigint,float8,float8,integer) FROM PUBLIC,anon,authenticated;
GRANT EXECUTE ON FUNCTION travel_qa.snapshot(text,text),travel_qa.travel(text,text,text,text,jsonb),travel_qa.step(text,text,text,bigint,float8,float8,integer) TO travel_worker;
