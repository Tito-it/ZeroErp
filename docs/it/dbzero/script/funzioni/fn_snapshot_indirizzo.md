{% include-markdown "it/dbzero/script/manual/fn_snapshot_indirizzo.md" %}
# ⚙️ Funzione `fn_snapshot_indirizzo`

```sql
CREATE FUNCTION fn_snapshot_indirizzo(p_indirizzo_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_snapshot_indirizzo(p_indirizzo_id bigint)
 RETURNS TABLE(snapshot jsonb, origine_soggetto_ruolo_id bigint)
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: lo snapshot canonico di un indirizzo del layer RUOLO, dal suo
--        id, col ruolo da cui viene. La forma la compone
--        script.fn_snapshot_indirizzo_componi.
DECLARE
    v_r  record;
BEGIN
    -- Guard input (ID: errore se NULL o <= 0).
    IF p_indirizzo_id IS NULL OR p_indirizzo_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'script', 'fn_snapshot_indirizzo', 'E_VALIDAZIONE',
            jsonb_build_object('p_indirizzo_id', p_indirizzo_id),
            NULL::uuid, 'p_indirizzo_id deve essere > 0');
    END IF;

    -- Risoluzione dell'indirizzo di ruolo + intestazione soggetto.
    SELECT r.soggetto_ruolo_id,
           script.fn_snapshot_indirizzo_componi(
               s.ragione_sociale_completa::text,
               r.is_normalizzato,
               r.via_norm::text,
               r.civico::text,
               r.indirizzo_libero::text,
               r.cap::text,
               r.comune_descrizione::text,
               r.provincia_sigla::text,
               r.stato_iso2::text,
               r.indirizzo_display::text) AS snapshot
      INTO v_r
      FROM anagrafiche.vw_indirizzi_resolved_ruolo r
      LEFT JOIN anagrafiche.soggetti s ON s.id = r.soggetto_id
     WHERE r.indirizzo_id = p_indirizzo_id;

    -- L'id deve esistere: chi chiama l'ha letto da un documento o da un ruolo.
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'script', 'fn_snapshot_indirizzo',
            'E_INDIRIZZO_SNAPSHOT_NOT_FOUND',
            jsonb_build_object('indirizzo_id', p_indirizzo_id),
            NULL::uuid, p_indirizzo_id::text);
    END IF;

    snapshot := v_r.snapshot;
    origine_soggetto_ruolo_id := v_r.soggetto_ruolo_id;

    RETURN NEXT;
END;
$function$

COMMENT ON FUNCTION script.fn_snapshot_indirizzo(p_indirizzo_id bigint)
IS 'Lo snapshot canonico (intestazione, via, cap, citta, prov, stato, display) di un indirizzo del layer RUOLO, a partire dal suo id, col ruolo da cui viene (origine_soggetto_ruolo_id). Legge anagrafiche.vw_indirizzi_resolved_ruolo e l''intestazione del soggetto; la forma la compone script.fn_snapshot_indirizzo_componi, la stessa della gemella script.fn_snapshot_indirizzo_soggetto. L''id deve esistere: se non c''e'' solleva E_INDIRIZZO_SNAPSHOT_NOT_FOUND; NULL o non positivo E_VALIDAZIONE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
