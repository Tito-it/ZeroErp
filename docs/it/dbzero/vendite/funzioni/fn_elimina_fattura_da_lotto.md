{% include-markdown "it/dbzero/vendite/manual/fn_elimina_fattura_da_lotto.md" %}
# ⚙️ Funzione `fn_elimina_fattura_da_lotto`

```sql
CREATE FUNCTION fn_elimina_fattura_da_lotto(p_lotto_id bigint, p_fattura_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_elimina_fattura_da_lotto(p_lotto_id bigint, p_fattura_id bigint)
 RETURNS TABLE(updated_attivita integer, deleted_fatture integer, deleted_righe integer, riemesse_attivita integer)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: toglie UNA fattura da un lotto PRE-FISCALE, cancellandola,
--        senza toccare il lotto ne' le altre fatture.
-- RD-7 (2026-08-04): togliere = CANCELLARE. Il modello «reperto»
--        (fattura staccata e portata ad ANNULLATA) e' caduto: era
--        incoerente che riportare in bozza un lotto INTERO
--        cancellasse le sue fatture EMESSA mentre la stessa
--        operazione su UNA riga lasciasse un documento vuoto.
-- Perimetro: lotto PRE-FISCALE (DRAFT o EMESSA) e fattura
--        PRE-FISCALE. Prima si pretendeva il lotto in DRAFT: era
--        il perimetro sbagliato, e il caso che conta e' proprio la
--        fattura critica dentro un lotto EMESSA.
-- Regole: C-22 — alla primitiva si passa `NULL` come
--         `p_lock_batch_id`. Passando quello del lotto si
--         libererebbero anche le attivita' delle ALTRE fatture.
DECLARE
    v_utente            config.user_override_azioni.auth_user_id%TYPE;
    v_motivi            jsonb;
    -- id di vendite.fatture: la fattura stessa, se non si puo' cancellare
    v_da_conservare     BIGINT[];
    v_updated_attivita  INTEGER := 0;
    v_deleted_fatture   INTEGER := 0;
    v_deleted_righe     INTEGER := 0;
    v_riemesse_attivita INTEGER := 0;
BEGIN
    -- ⭐ rev 2026-11-25 (brief-db-porte-aperte-dalla-sola-guc, giro 1-7): SECURITY DEFINER.
    --   Il permesso in prima riga e' l'azione che l'endpoint controlla
    --   (reset_lotto_fattura_draft, risposta 3d §4.5); il perimetro lo
    --   rimette il verbo su lotto e fattura, prima dei motivi.
    v_utente := script.fn_utente_di_sessione('vendite.fn_elimina_fattura_da_lotto');
    PERFORM script.fn_guard_azione(v_utente, 'reset_lotto_fattura_draft');

    -- Le GUC che dentro un verbo DEFINER aprirebbero una porta si
    -- spengono all'ingresso: quella del reset del lotto (la riaccende
    -- solo la pulizia, e solo mentre lavora) e quella delle righe
    -- contabili del fondo.
    PERFORM set_config('zeroerp.maintenance_reset_lotto_draft', '', true);
    PERFORM set_config('zeroerp.allow_contabile_riga_delete_override', '', true);

    IF p_lotto_id IS NULL OR p_lotto_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error('vendite', 'fn_elimina_fattura_da_lotto', 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('parametro', 'p_lotto_id', 'valore', p_lotto_id), NULL::uuid, 'p_lotto_id obbligatorio e > 0');
    END IF;

    IF p_fattura_id IS NULL OR p_fattura_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error('vendite', 'fn_elimina_fattura_da_lotto', 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('parametro', 'p_fattura_id', 'valore', p_fattura_id), NULL::uuid, 'p_fattura_id obbligatorio e > 0');
    END IF;

    -- Il perimetro, una volta, all'ingresso, sul lotto: la regola della
    -- policy di vendite.fatturazione_lotti, rimessa qui perche' il verbo
    -- legge da proprietario. Fuori perimetro il lotto «non c'e'», come un
    -- lotto che non esiste, e prima di dire qualunque cosa sul suo stato.
    IF NOT script.fn_scope_ef_via(v_utente, 'lotto', p_lotto_id) THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_elimina_fattura_da_lotto', 'E_LOTTO_NON_TROVATO',
            jsonb_build_object('detail', 'lotto inesistente o fuori perimetro', 'lotto_id', p_lotto_id),
            NULL::uuid, p_lotto_id::text);
    END IF;

    -- E la fattura: fuori perimetro «non c'e'», con la risposta del criterio
    -- per la fattura che non esiste.
    IF NOT script.fn_scope_ef_via(v_utente, 'fattura', p_fattura_id) THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_elimina_fattura_da_lotto', 'E_FATTURA_NON_TROVATA',
            jsonb_build_object('detail', 'fattura inesistente o fuori perimetro', 'fattura_id', p_fattura_id),
            NULL::uuid, p_fattura_id::text);
    END IF;

    -- PRECONDIZIONI — sede unica. Il check verifica anche
    -- l'esistenza di lotto e fattura e solleva il codice del
    -- PRIMO motivo; il context porta l'elenco completo, cosi'
    -- il BE puo' mostrarli tutti.
    v_motivi := script.fn_check_fattura_eliminabile_da_lotto(p_lotto_id, p_fattura_id);
    -- ⭐ Il primo motivo lo solleva l'helper, con i suoi `valori`: il
    --   contesto resta quello di sempre (le chiavi qui sotto, poi `motivi`).
    PERFORM script.fn_raise_primo_motivo_se_presente(
        'vendite', 'fn_elimina_fattura_da_lotto', v_motivi,
        p_context_extra => jsonb_build_object('lotto_id', p_lotto_id, 'fattura_id', p_fattura_id));

    -- ⭐ La fattura recuperata con soli PDF superati non si cancella: si
    --   svuota, ed esce dal lotto come dall'annullo.
    v_da_conservare := vendite.fn_fatture_da_conservare(ARRAY[p_fattura_id]);

    -- C-22: NULL, non il lock_batch_id del lotto.
    SELECT c.deleted_fatture, c.deleted_righe, c.updated_attivita, c.riemesse_attivita
      INTO v_deleted_fatture, v_deleted_righe, v_updated_attivita, v_riemesse_attivita
      FROM vendite.fn_cleanup_fatture_conservando(ARRAY[p_fattura_id], NULL::uuid, v_da_conservare) AS c;

    -- Senza fatture conservate non scrive niente.
    PERFORM vendite.fn_lotto_sgancia_fatture(p_lotto_id, v_da_conservare);

    RETURN QUERY SELECT v_updated_attivita, v_deleted_fatture,
                        v_deleted_righe, v_riemesse_attivita;
END;
$function$

COMMENT ON FUNCTION vendite.fn_elimina_fattura_da_lotto(p_lotto_id bigint, p_fattura_id bigint)
IS 'Verbo SECURITY DEFINER di «togli la fattura dal lotto»: in prima riga script.fn_guard_azione con reset_lotto_fattura_draft (l''azione dell''endpoint), poi il perimetro su lotto e fattura (fuori: E_LOTTO_NON_TROVATO o E_FATTURA_NON_TROVATA, come se non esistessero); spegne all''ingresso le GUC delle porte. Toglie UNA fattura da un lotto pre-fiscale (DRAFT o EMESSA) cancellandola, senza toccare il lotto ne'' le altre fatture; del contenuto non resta traccia, resta storicizzata la riga del ponte. Fa eccezione la fattura di vendite.fn_fatture_da_conservare (liberata da un recupero dei numeri, con soli PDF superati): si svuota ed esce dal lotto, bozza coi suoi PDF, con l''evento LOTTO_TESTATE_SGANCIATE (vendite.fn_lotto_sgancia_fatture). Le precondizioni arrivano da script.fn_check_fattura_eliminabile_da_lotto, di cui si solleva il primo motivo. La pulizia e'' vendite.fn_cleanup_fatture_conservando, chiamata senza il marchio del giro: quello del lotto libererebbe anche le attivita'' delle altre fatture. Ritorna attivita'' liberate, fatture cancellate (0 se la fattura e'' uscita senza essere cancellata), righe cancellate, attivita'' di commessa rimesse in coda.';
```

</div>

---
{% include-markdown "signature-core.md" %}
