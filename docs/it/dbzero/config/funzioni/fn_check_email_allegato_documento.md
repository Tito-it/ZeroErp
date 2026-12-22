{% include-markdown "it/dbzero/config/manual/fn_check_email_allegato_documento.md" %}
# ⚙️ Funzione `fn_check_email_allegato_documento`

```sql
CREATE FUNCTION fn_check_email_allegato_documento(p_documento_generato_file_id bigint, p_emittente_fiscale_id bigint, p_soggetto_ruolo_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION config.fn_check_email_allegato_documento(p_documento_generato_file_id bigint, p_emittente_fiscale_id bigint, p_soggetto_ruolo_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_emittente    documenti.documenti_generati.emittente_fiscale_id%TYPE;
    v_tipo         documenti.documenti_generati.sorgente_tipo_id%TYPE;
    v_sorgente_id  documenti.documenti_generati.sorgente_id%TYPE;
    v_sorgente_uid documenti.documenti_generati.sorgente_uid%TYPE;
    v_controparte  anagrafiche.soggetti_ruoli.id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Il file di una stampa si allega a una mail solo se la
    --   stampa e' della stessa azienda della mail, e se la
    --   controparte del documento stampato e' quella della mail
    --   (o il documento non ne ha).
    --
    -- ⚠️ I valori della mail sono PARAMETRI, non una lettura della
    --   mail: il guard della bozza chiama da un BEFORE UPDATE,
    --   dove la tabella porta ancora la riga di prima.
    --
    -- ⚠️ IS DISTINCT FROM, non <>: una mail di sistema non ha
    --   azienda, e un documento ce l'ha sempre. Con <> il
    --   confronto col NULL lascerebbe passare.
    -- =========================================================
    SELECT g.emittente_fiscale_id, g.sorgente_tipo_id, g.sorgente_id, g.sorgente_uid
      INTO v_emittente, v_tipo, v_sorgente_id, v_sorgente_uid
      FROM documenti.documenti_generati_file f
      JOIN documenti.documenti_generati g ON g.id = f.documento_generato_id
     WHERE f.id = p_documento_generato_file_id;

    -- Il file non c'e': lo dice la chiave esterna, non questa funzione.
    IF NOT FOUND THEN
        RETURN '[]'::jsonb;
    END IF;

    IF v_emittente IS DISTINCT FROM p_emittente_fiscale_id THEN
        -- ⛔ Nessun valore: di un documento che chi scrive non vede non
        --   entra niente nella frase.
        RETURN jsonb_build_array(jsonb_build_object(
                   'codice', 'E_EMAIL_ALLEGATO_ALTRA_AZIENDA',
                   'valori', jsonb_build_array()));
    END IF;

    SELECT c.soggetto_ruolo_id INTO v_controparte
      FROM script.fn_get_sorgente_controparte_sr_id(v_tipo, v_sorgente_id, v_sorgente_uid) c;

    -- Il documento senza controparte (un inventario, una distinta) si
    -- allega a qualunque mail della sua azienda.
    IF v_controparte IS NOT NULL
       AND v_controparte IS DISTINCT FROM p_soggetto_ruolo_id THEN
        RETURN jsonb_build_array(jsonb_build_object(
                   'codice', 'E_EMAIL_ALLEGATO_ALTRA_CONTROPARTE',
                   'valori', jsonb_build_array()));
    END IF;

    RETURN '[]'::jsonb;
END;
$function$

COMMENT ON FUNCTION config.fn_check_email_allegato_documento(p_documento_generato_file_id bigint, p_emittente_fiscale_id bigint, p_soggetto_ruolo_id bigint)
IS 'Check: il file di una stampa (documenti.documenti_generati_file) si puo'' allegare a una mail di questa azienda e di questa controparte? Risponde i motivi del no, come array di {codice, valori}, e l''array vuoto se si allega: E_EMAIL_ALLEGATO_ALTRA_AZIENDA quando la stampa e'' di un''altra azienda (o la mail non ha azienda, come quelle di sistema); E_EMAIL_ALLEGATO_ALTRA_CONTROPARTE quando il documento stampato ha una controparte, letta da script.fn_get_sorgente_controparte_sr_id, diversa da quella della mail. Il documento senza controparte passa. Una mail ha una sola controparte: per questo ordine, bolla e fattura della stessa vendita si allegano insieme, e il documento di un altro cliente no. La leggono i due guard che tengono la regola nei due versi: config.trgfn_email_allegato_guard_documento sull''allegato, config.trgfn_email_outbox_guard_allegati_documento sulla bozza che cambia azienda o controparte. I valori della mail entrano come parametri, perche'' il guard della bozza chiama prima che la riga nuova sia scritta. Un file che non esiste -> array vuoto: lo dice la chiave esterna. Al piu'' un motivo per volta: l''azienda si giudica per prima. SECURITY DEFINER: il documento di un''altra azienda e'' il caso da rifiutare, ed e'' quello che chi scrive non vede sotto row level security. I motivi non portano valori: del documento non esce niente. Non solleva di suo; solleva la lettura della controparte se il catalogo delle sorgenti e'' incoerente.';
```

</div>

---
{% include-markdown "signature-core.md" %}
