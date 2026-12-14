{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_identita_digitali_guard_conto_azienda.md" %}
# ⚙️ Funzione `trgfn_identita_digitali_guard_conto_azienda`

```sql
CREATE FUNCTION trgfn_identita_digitali_guard_conto_azienda()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_identita_digitali_guard_conto_azienda()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_soggetto_ruolo_id anagrafiche.identita_digitali.soggetto_ruolo_id%TYPE;
    v_ruolo             anagrafiche.identita_digitali.ruolo_applicativo%TYPE;
    v_azienda           anagrafiche.identita_digitali.emittente_soggetto_ruolo_id%TYPE;
    v_attivo            anagrafiche.identita_digitali.attivo%TYPE;
BEGIN
    -- Differito: la riga si rilegge com'e' a fine transazione.
    SELECT idg.soggetto_ruolo_id, idg.ruolo_applicativo, idg.emittente_soggetto_ruolo_id,
           idg.attivo
      INTO v_soggetto_ruolo_id, v_ruolo, v_azienda, v_attivo
      FROM anagrafiche.identita_digitali idg
     WHERE idg.id = NEW.id;

    IF NOT FOUND OR v_ruolo <> 'CLIENTE' THEN
        RETURN NULL;
    END IF;

    -- Un cambio che lascia la chiave e trova la veste spenta (la
    --   revoca, lo spegnimento) passa sempre: la veste spenta si
    --   giudica alla nascita, a un cambio della chiave e quando
    --   si riaccende.
    IF TG_OP = 'UPDATE'
       AND NOT v_attivo
       AND OLD.soggetto_ruolo_id = NEW.soggetto_ruolo_id
       AND OLD.ruolo_applicativo = NEW.ruolo_applicativo
       AND OLD.emittente_soggetto_ruolo_id IS NOT DISTINCT FROM NEW.emittente_soggetto_ruolo_id THEN
        RETURN NULL;
    END IF;

    IF cardinality(script.fn_conti_soggetto_ruolo_azienda(v_soggetto_ruolo_id, v_azienda)) = 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database',
            TG_NAME,
            'E_VESTE_AZIENDA_SENZA_CONTO',
            jsonb_build_object(
                'campo', 'emittente_soggetto_ruolo_id',
                'table', TG_TABLE_NAME,
                'identita_id', NEW.id,
                'soggetto_ruolo_id', v_soggetto_ruolo_id,
                'emittente_soggetto_ruolo_id', v_azienda
            ),
            NULL::uuid,
            v_soggetto_ruolo_id::text,
            v_azienda::text
        );
    END IF;

    RETURN NULL;
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_identita_digitali_guard_conto_azienda()
IS 'Guard differito di anagrafiche.identita_digitali: alla fine della transazione una veste CLIENTE ha almeno un conto del suo soggetto-ruolo con la sua azienda (script.fn_conti_soggetto_ruolo_azienda), altrimenti E_VESTE_AZIENDA_SENZA_CONTO col campo emittente_soggetto_ruolo_id. Controlla alla nascita, a ogni cambio della chiave (soggetto-ruolo, tipo, azienda), anche sulla veste spenta, e all''accensione: il link dell''invito o la conferma di un''iscrizione su un''azienda dove il conto non c''e'' piu'' si fermano qui. Un cambio che lascia la chiave e trova la veste spenta (la revoca) passa sempre. Il collegamento del conto che cambia azienda sotto una veste accesa lo ferma anagrafiche.trgfn_efba_guard_vesti_accese_conto. Differito perche'' il conto e la veste possono nascere nella stessa transazione, in qualunque ordine. Rilegge la riga per id: una veste cancellata o che non e'' piu'' CLIENTE non si controlla. SECURITY DEFINER: scatta al COMMIT coi diritti della sessione, e la veste sotto la row level security potrebbe non vedersi (la conferma anonima di un''iscrizione): non vederla vorrebbe dire tacere.';
```

</div>

---
{% include-markdown "signature-core.md" %}
