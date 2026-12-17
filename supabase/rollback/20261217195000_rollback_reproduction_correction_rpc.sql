-- Rollback for 20261217195000_kibar_reproduction_correction_rpc.sql.
-- Run only if the correction RPC migration was previously applied and the feature is being withdrawn.
-- This removes only the new RPC; it does not modify or delete reproduction records or audit history.
drop function if exists public.kibar_correct_reproduction_record(text, uuid, jsonb, text);
