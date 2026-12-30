{% include-markdown "it/dbzero/script/manual/fn_motivo_stampa_non_spedibile.md" %}
# ⚙️ Funzione `fn_motivo_stampa_non_spedibile`

```sql
CREATE FUNCTION fn_motivo_stampa_non_spedibile(p_documento_generato_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_motivo_stampa_non_spedibile(p_documento_generato_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: dire perche' la stampa non si spedisce per email, per cio'
--   che la STAMPA e': superata, oppure di una fattura che lo SDI non
--   ha ancora ricevuto. Chi guarda e la mail non c'entrano: quelli
--   sono motivi delle check che chiamano.
--   Funzione PURA: nessun raise di dominio, nessuna scrittura.
-- Ritorna: NULL se la stampa si puo' spedire; altrimenti UN oggetto
--   {codice, reason, reason_key, dettaglio, valori}.
DECLARE
    v_chi         text := 'script.fn_motivo_stampa_non_spedibile';  -- un nome: nessuna colonna
    v_titolo      documenti.documenti_generati.titolo%TYPE;
    v_sorgente_id documenti.documenti_generati.sorgente_id%TYPE;
    v_sorgente    config.sorgenti.codice_interno%TYPE;
BEGIN
    IF p_documento_generato_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', v_chi, 'E_SCRIPT_CHIAMATA_NON_VALIDA',
            jsonb_build_object('documento_generato_id', p_documento_generato_id),
            NULL::uuid,
            v_chi,
            'documento mancante');
    END IF;

    SELECT d.titolo, d.sorgente_id, s.codice_interno
      INTO v_titolo, v_sorgente_id, v_sorgente
      FROM documenti.documenti_generati d
      LEFT JOIN config.sorgenti s ON s.id = d.sorgente_tipo_id
     WHERE d.id = p_documento_generato_id;

    -- Documento inesistente o invisibile: nessun motivo, decide chi chiama.
    IF NOT FOUND THEN
        RETURN NULL;
    END IF;

    -- ══ 1. La stampa superata ═══════════════════════════════════
    -- ⭐ Prima dello SDI: una stampa superata non si spedira' mai,
    --   e «aspetta l'invio» sarebbe il consiglio sbagliato.
    IF documenti.fn_documento_generato_superato(p_documento_generato_id) THEN
        RETURN jsonb_build_object(
            'codice',     'E_EMAIL_DOCUMENTO_SUPERATO',
            'reason',     'SUPERATO',
            'reason_key', 'documenti.generati.invia_email_reason.superato',
            'dettaglio',  jsonb_build_object('documento_generato_id', p_documento_generato_id),
            'valori',     jsonb_build_array(v_titolo));
    END IF;

    -- ══ 2. La fattura che lo SDI non ha ancora ricevuto ══════════
    -- Finche' la fattura non e' inviata il suo numero si puo'
    -- liberare: il PDF che lo porta non esce dall'azienda.
    -- ⚠️ Solo le stampe di sorgente FATTURA: gli altri documenti
    --   non passano dallo SDI.
    IF v_sorgente = 'FATTURA'
       AND NOT vendite.fn_fattura_inviata_sdi(v_sorgente_id) THEN
        RETURN jsonb_build_object(
            'codice',     'E_EMAIL_FATTURA_NON_INVIATA_SDI',
            'reason',     'FATTURA_NON_INVIATA_SDI',
            'reason_key', 'documenti.generati.invia_email_reason.fattura_non_inviata_sdi',
            'dettaglio',  jsonb_build_object('documento_generato_id', p_documento_generato_id,
                                             'fattura_id',            v_sorgente_id),
            'valori',     jsonb_build_array(v_titolo));
    END IF;

    RETURN NULL;
END;
$function$

COMMENT ON FUNCTION script.fn_motivo_stampa_non_spedibile(p_documento_generato_id bigint)
IS 'Il motivo per cui un documento generato non esce dall''azienda, per cio'' che la stampa e'': NULL se puo'' uscire, altrimenti un oggetto {codice, reason, reason_key, dettaglio, valori}. La leggono la mail e lo scarico del cliente dall''area clienti. Primo: SUPERATO (E_EMAIL_DOCUMENTO_SUPERATO), la stampa porta un dato che il documento non ha piu'' (documenti.fn_documento_generato_superato); non uscira'' mai, e il documento si stampa di nuovo. Secondo: FATTURA_NON_INVIATA_SDI (E_EMAIL_FATTURA_NON_INVIATA_SDI), la stampa e'' di una fattura (sorgente FATTURA) che non e'' ancora inviata allo SDI (vendite.fn_fattura_inviata_sdi): finche'' il suo numero si puo'' liberare, il PDF non esce dall''azienda. Il valore della frase e'' il titolo del documento. Codici e frasi sono quelli della mail; lo scarico guarda solo se il motivo c''e''. I motivi di chi guarda e della mail (azienda, controparte, file mancante) restano delle check che la chiamano: script.fn_check_invia_email_documento, per il gesto sulla riga della stampa, e config.fn_check_email_allegato_documento, per l''allegato di una bozza e per la conferma. Lo scarico la chiama da shop.fn_stampa_scaricabile, e di chi e'' il documento lo decidono shop.fn_ordine_pdf e shop.fn_fattura_pdf. Documento che non esiste o che chi chiama non vede: NULL. Documento nullo: E_SCRIPT_CHIAMATA_NON_VALIDA. Funzione pura, STABLE, SECURITY INVOKER: legge sotto la RLS di chi chiama, e da una funzione SECURITY DEFINER legge da proprietario.';
```

</div>

---
{% include-markdown "signature-core.md" %}
