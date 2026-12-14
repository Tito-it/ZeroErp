{% include-markdown "it/dbzero/pagamenti/manual/fn_crea_sistemazione.md" %}
# ⚙️ Funzione `fn_crea_sistemazione`

```sql
CREATE FUNCTION fn_crea_sistemazione(p_fattura_origine_id bigint, p_destinazione character varying, p_importo numeric, p_fattura_destinazione_id bigint, p_motivo text)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_crea_sistemazione(p_fattura_origine_id bigint, p_destinazione character varying, p_importo numeric, p_fattura_destinazione_id bigint DEFAULT NULL::bigint, p_motivo text DEFAULT NULL::text)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: il gesto «nuovo atto di sistemazione» su un'eccedenza. L'atto
--   nasce in BOZZA: e' una decisione, il denaro lo muove la conferma.
-- ⭐ Emittente e cliente non si ricevono: sono quelli della fattura
--   d'origine (script.fn_get_fattura_intestazione), la regola che
--   trgfn_sistemazioni_guard_dati gia' pretende.
-- ⚠️ La coerenza fra destinazione e documenti, il motivo obbligatorio,
--   il documento di destinazione con un'altra intestazione li dicono i
--   guard e i CHECK della tabella, coi loro codici: non si ripetono qui.
DECLARE
    v_utente    config.user_override_aree.auth_user_id%TYPE;
    v_emittente pagamenti.sistemazioni.emittente_soggetto_ruolo_id%TYPE;
    v_cliente   pagamenti.sistemazioni.cliente_soggetto_ruolo_id%TYPE;
    v_id        pagamenti.sistemazioni.id%TYPE;
BEGIN
    -- 0) Il permesso, lo stesso della conferma e dell'annullo: il livello
    --    TUTTO sull'AREA pagamenti, senza oggetto.
    v_utente := script.fn_utente_di_sessione('pagamenti.fn_crea_sistemazione');
    PERFORM script.fn_guard_livello_area(v_utente, 'pagamenti', 'TUTTO');

    -- 1) Un id nullo o non positivo lo produce solo un chiamante rotto.
    IF p_fattura_origine_id IS NULL OR p_fattura_origine_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_crea_sistemazione',
            'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
            jsonb_build_object('parametro', 'p_fattura_origine_id', 'valore', p_fattura_origine_id),
            NULL::uuid,
            'pagamenti.fn_crea_sistemazione',
            'la fattura di partenza e'' obbligatoria');
    END IF;

    IF p_fattura_destinazione_id IS NOT NULL AND p_fattura_destinazione_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_crea_sistemazione',
            'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
            jsonb_build_object('parametro', 'p_fattura_destinazione_id', 'valore', p_fattura_destinazione_id),
            NULL::uuid,
            'pagamenti.fn_crea_sistemazione',
            'identificativo del documento di destinazione non valido');
    END IF;

    -- 2) La fattura d'origine, nel perimetro di chi agisce. Il verbo legge
    --    da proprietario: «non esiste» e «non e' tua» danno la stessa
    --    risposta, come la policy delle fatture faceva sotto l'app.
    SELECT i.emittente_soggetto_ruolo_id, i.cliente_soggetto_ruolo_id
      INTO v_emittente, v_cliente
      FROM script.fn_get_fattura_intestazione(p_fattura_origine_id) i;

    IF v_emittente IS NULL
       OR NOT COALESCE(script.fn_check_user_emittente_scope(
              v_utente,
              script.fn_resolve_emittente_fiscale_id('fattura', p_fattura_origine_id)),
              false) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_crea_sistemazione',
            'E_FATTURA_NON_TROVATA',
            jsonb_build_object('detail', 'fattura inesistente o fuori perimetro',
                               'campo', 'fattura_origine_id',
                               'fattura_id', p_fattura_origine_id),
            NULL::uuid,
            p_fattura_origine_id::text);
    END IF;

    -- 3) L'atto. La fattura di destinazione la giudicano il guard di
    --    scope e guard_dati (stessa intestazione dell'origine).
    INSERT INTO pagamenti.sistemazioni (
        destinazione, importo, motivo,
        cliente_soggetto_ruolo_id, emittente_soggetto_ruolo_id,
        fattura_origine_id, fattura_destinazione_id
    ) VALUES (
        p_destinazione, p_importo, NULLIF(btrim(p_motivo), ''),
        v_cliente, v_emittente,
        p_fattura_origine_id, p_fattura_destinazione_id
    )
    RETURNING id INTO v_id;

    RETURN v_id;
END;
$function$

COMMENT ON FUNCTION pagamenti.fn_crea_sistemazione(p_fattura_origine_id bigint, p_destinazione character varying, p_importo numeric, p_fattura_destinazione_id bigint, p_motivo text)
IS 'VERBO: il gesto «nuovo atto di sistemazione» su un''eccedenza. Prima riga script.fn_guard_livello_area(utente, pagamenti, TUTTO), lo stesso di conferma e annullo: sotto il livello, o senza utente, E_PERMESSO_NEGATO. Riceve la decisione: la fattura d''origine, la destinazione (RIPORTO, RIMBORSO, COMPENSAZIONE), l''importo, il documento di destinazione (per riporto e compensazione) e il motivo. Emittente e cliente non si ricevono: li ricava dalla fattura d''origine (script.fn_get_fattura_intestazione). La fattura d''origine inesistente o fuori perimetro risponde E_FATTURA_NON_TROVATA; un id nullo o non positivo E_PAGAMENTI_CHIAMATA_NON_VALIDA. Il motivo vuoto o di soli spazi diventa NULL. Nasce in BOZZA. La coerenza fra destinazione e documenti, il motivo obbligatorio sul riporto e il documento di destinazione con un''altra intestazione li dicono i guard e i CHECK della tabella. Non misura l''eccedenza: lo fa la conferma, adesso e non prima. Ritorna l''id dell''atto. SECURITY DEFINER del proprietario, search_path bloccato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
