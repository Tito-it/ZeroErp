{% include-markdown "it/dbzero/script/manual/trgfn_righe_guard_pending.md" %}
# ⚙️ Funzione `trgfn_righe_guard_pending`

```sql
CREATE FUNCTION trgfn_righe_guard_pending()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.trgfn_righe_guard_pending()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    -- Scopo:
    --   Guard L3 generico BEFORE UPDATE per le tabelle RIGA-LEVEL del
    --   sotto-sistema approvazione prezzo (preventivi_righe,
    --   contratti_righe, offerte_commerciali_eccezioni).
    --   Quando la riga era in stato_approvazione_prezzo = 'PENDING'
    --   (richiesta L3 out-of-policy in attesa di esito), blocca le
    --   modifiche ai campi struttura: l'approvatore deve decidere
    --   sulla riga ESATTA proposta.
    --
    --   Strategia ALLOWLIST (non denylist): si confronta to_jsonb(OLD)
    --   vs to_jsonb(NEW) dopo aver rimosso i campi ammessi in PENDING.
    --   Qualsiasi residuo diverso -> raise. Robusto all'aggiunta di
    --   nuove colonne; uniforme tra tabelle con strutture diverse.
    --
    --   Allowlist (modificabili in PENDING):
    --     stato_approvazione_prezzo, pratica_approvazione_prezzo_id,
    --     meta, data_update, user_update (audit framework), tx_id.
    --     riga_nr: la posizione della riga nel documento. La
    --     cambiano lo spostamento di un'altra riga e la
    --     rinumerazione dopo una cancellazione: l'approvatore
    --     giudica il prezzo, non il punto in cui la riga sta.
    --     Sulle tabelle senza riga_nr la voce non toglie niente.
    --     Fuori dal confronto anche le colonne generate, vuote in NEW
    --     (script.fn_colonne_fuori_confronto).
    --
    --   TG_ARGV[0]: nome colonna FK padre (es. 'preventivo_id',
    --     'contratto_id', 'offerta_id') — solo per contesto errore.
    v_col_fk_padre  text := TG_ARGV[0];
    v_allow         CONSTANT text[] := ARRAY[
        'stato_approvazione_prezzo',
        'pratica_approvazione_prezzo_id',
        'meta',
        'riga_nr'
    ]::text[] || script.fn_colonne_fuori_confronto(TG_RELID);
    v_old_struct    jsonb;
    v_new_struct    jsonb;
    v_campi_mod     text[];
    v_fk_value      text;
BEGIN
    -- Attivo solo se la riga era gia' PENDING prima dell'UPDATE.
    IF OLD.stato_approvazione_prezzo IS DISTINCT FROM
       'PENDING'::config.stato_approvazione_prezzo THEN
        RETURN NEW;
    END IF;

    -- Rimuove i campi workflow/audit e confronta il resto della riga.
    v_old_struct := to_jsonb(OLD) - v_allow;
    v_new_struct := to_jsonb(NEW) - v_allow;

    IF v_old_struct IS DISTINCT FROM v_new_struct THEN
        -- Raccoglie i campi struttura modificati per il contesto errore.
        SELECT array_agg(k ORDER BY k)
          INTO v_campi_mod
          FROM jsonb_object_keys(v_old_struct) AS k
         WHERE (v_old_struct -> k) IS DISTINCT FROM (v_new_struct -> k);

        v_fk_value := to_jsonb(NEW) ->> v_col_fk_padre;

        PERFORM script.fn_log_and_raise_error(
            'database',
            TG_NAME,
            'E_RIGA_PREZZO_PENDENTE',
            jsonb_build_object(
                'riga_id',          OLD.id,
                v_col_fk_padre,     v_fk_value,
                'campi_modificati', v_campi_mod,
                'hint', 'Attendi esito approvazione (APPROVED/REJECTED) '
                     || 'o rifiuta la richiesta prima di modificare la riga.'
            ),
            NULL::uuid,
            OLD.id::text
        );
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION script.trgfn_righe_guard_pending()
IS 'Guard generico BEFORE UPDATE per le righe con approvazione del prezzo (vendite.preventivi_righe, vendite.contratti_righe, vendite.offerte_commerciali_eccezioni). Quando la riga era in stato_approvazione_prezzo = PENDING blocca le modifiche ai campi di struttura: l''approvatore decide sulla riga esatta proposta. Allowlist su to_jsonb: passano stato_approvazione_prezzo, pratica_approvazione_prezzo_id, meta, riga_nr (la posizione nel documento, che cambiano lo spostamento di un''altra riga e la rinumerazione dopo una cancellazione) e le colonne fuori dal confronto (script.fn_colonne_fuori_confronto: le tecniche e le generate della tabella); ogni altra colonna, anche una nuova, è bloccata, descrizione compresa. TG_ARGV[0] = nome della colonna FK del padre, per il contesto dell''errore. Solleva E_RIGA_PREZZO_PENDENTE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
