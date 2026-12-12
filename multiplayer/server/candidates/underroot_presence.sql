-- Isolated extension of Wave XXIII; no production schema change.
CREATE FUNCTION travel_qa.snapshot(p_account text,p_character text)
RETURNS jsonb LANGUAGE sql SECURITY DEFINER SET search_path=pg_catalog,travel_qa AS $$
 SELECT coalesce((SELECT jsonb_build_object('ok',true,'characterId',character_id,'instanceId',instance_id,'revision',revision,'region',region,'position',jsonb_build_object('x',x,'z',z))
 FROM travel_qa.characters WHERE account_id=p_account AND character_id=p_character AND charter AND alive AND NOT in_combat AND EXISTS (SELECT 1 FROM travel_qa.contracts c WHERE c.id=1 AND travel_qa.allowed(c.graph,region,charter,memory) AND travel_qa.clear_arrival(c.collision,region,x,z))),'{"ok":false,"code":"unauthorized"}'::jsonb)
$$;
CREATE FUNCTION travel_qa.step(p_account text,p_character text,p_instance text,p_revision bigint,p_dx float8,p_dz float8,p_ms integer)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,travel_qa AS $$
DECLARE s travel_qa.characters%ROWTYPE; g jsonb;c jsonb; mag float8; steps int; i int; distance float8; nx float8;nz float8; changed boolean:=false;
BEGIN
 IF p_dx IS NULL OR p_dz IS NULL OR p_ms IS NULL OR p_revision IS NULL OR NOT (p_dx BETWEEN -1 AND 1 AND p_dz BETWEEN -1 AND 1) OR p_ms NOT BETWEEN 1 AND 200 THEN RETURN travel_qa.denied('invalid_input');END IF;
 mag:=sqrt(p_dx*p_dx+p_dz*p_dz);
 IF mag>1.01 THEN RETURN travel_qa.denied('invalid_input');END IF;
 SELECT * INTO s FROM travel_qa.characters WHERE account_id=p_account AND character_id=p_character AND instance_id=p_instance FOR UPDATE;
 IF NOT FOUND THEN RETURN travel_qa.denied('unauthorized');END IF;
 IF s.revision<>p_revision OR s.revision>=9007199254740991 THEN RETURN travel_qa.denied('stale_revision');END IF;
 SELECT graph,collision INTO g,c FROM travel_qa.contracts WHERE id=1;
 IF NOT FOUND THEN RETURN travel_qa.denied('contract_unavailable');END IF;
 IF NOT s.alive OR s.in_combat OR NOT travel_qa.allowed(g,s.region,s.charter,s.memory) OR NOT travel_qa.clear_arrival(c,s.region,s.x,s.z) THEN RETURN travel_qa.denied('unavailable');END IF;
 IF mag>1 THEN p_dx:=p_dx/mag;p_dz:=p_dz/mag;END IF;
 distance:=4.0*p_ms/1000.0;steps:=greatest(1,ceil(distance/.18)::int);
 FOR i IN 1..steps LOOP
  nx:=s.x+p_dx*distance/steps;nz:=s.z+p_dz*distance/steps;
  IF travel_qa.clear_arrival(c,s.region,nx,s.z) THEN changed:=changed OR nx<>s.x;s.x:=nx;END IF;
  IF travel_qa.clear_arrival(c,s.region,s.x,nz) THEN changed:=changed OR nz<>s.z;s.z:=nz;END IF;
 END LOOP;
 IF changed THEN UPDATE travel_qa.characters SET x=s.x,z=s.z,revision=revision+1 WHERE character_id=p_character;END IF;
 RETURN travel_qa.snapshot(p_account,p_character);
END $$;
ALTER FUNCTION travel_qa.snapshot(text,text) OWNER TO travel_owner;
ALTER FUNCTION travel_qa.step(text,text,text,bigint,float8,float8,integer) OWNER TO travel_owner;
REVOKE ALL ON FUNCTION travel_qa.snapshot(text,text),travel_qa.step(text,text,text,bigint,float8,float8,integer) FROM PUBLIC,anon,authenticated;
GRANT EXECUTE ON FUNCTION travel_qa.snapshot(text,text),travel_qa.step(text,text,text,bigint,float8,float8,integer) TO travel_worker;
