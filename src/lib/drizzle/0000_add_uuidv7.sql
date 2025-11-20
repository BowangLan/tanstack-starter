-- Enable the pg_uuidv7 extension (if available)
-- If this fails, you'll need to use the custom function below instead

-- Option 1: Try to enable extension (comment out if not available)
-- CREATE EXTENSION IF NOT EXISTS pg_uuidv7;

-- Option 2: Custom UUIDv7 function (use this if extension not available)
-- This is a compatible implementation of UUIDv7
CREATE OR REPLACE FUNCTION uuidv7() RETURNS uuid AS $$
DECLARE
  unix_ts_ms bytea;
  uuid_bytes bytea;
BEGIN
  unix_ts_ms = substring(int8send(floor(extract(epoch from clock_timestamp()) * 1000)::bigint) from 3);

  uuid_bytes = overlay(
    uuid_send(gen_random_uuid())
    placing unix_ts_ms from 1 for 6
  );

  uuid_bytes = set_byte(uuid_bytes, 6, (b'0111' || get_byte(uuid_bytes, 6)::bit(4))::bit(8)::int);
  uuid_bytes = set_byte(uuid_bytes, 8, (b'10' || substring(get_byte(uuid_bytes, 8)::bit(8) from 3))::bit(8)::int);

  RETURN encode(uuid_bytes, 'hex')::uuid;
END;
$$ LANGUAGE plpgsql VOLATILE;
