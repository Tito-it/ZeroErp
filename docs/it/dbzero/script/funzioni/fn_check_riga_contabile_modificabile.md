{% include-markdown "it/dbzero/script/manual/fn_check_riga_contabile_modificabile.md" %}
# ⚙️ Funzione `fn_check_riga_contabile_modificabile`

```sql
CREATE FUNCTION fn_check_riga_contabile_modificabile(p_contabile_riga_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_riga_contabile_modificabile(p_contabile_riga_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: un operatore puo' correggere i FATTI di questa riga (importo, date,
--   riferimento)? '[]' se si', altrimenti i motivi. La chiamano
--   pagamenti.fn_modifica_riga_contabile, che ne solleva il primo, e la
--   superficie vw_vendite_contabili_righe_azioni.
-- ⭐ Due domande gia' scritte, in ordine: la riga si lavora? E il contenuto
--    della sua distinta si tocca? La seconda e' la stessa di chi elimina:
--    solo una distinta compilata a mano, e in bozza.
DECLARE
    -- NUDO di proposito: l'array dei motivi non riflette nessuna colonna.
    v_motivi    jsonb;
    v_contabile pagamenti.vendite_contabili%ROWTYPE;
BEGIN
    -- La riga mancante la rifiuta la prima check.
    v_motivi := script.fn_check_riga_contabile_lavorabile(p_contabile_riga_id);
    IF v_motivi <> '[]'::jsonb THEN
        RETURN v_motivi;
    END IF;

    SELECT c.* INTO v_contabile
      FROM pagamenti.vendite_contabili_righe cr
      JOIN pagamenti.vendite_contabili c ON c.id = cr.contabile_id
     WHERE cr.id = p_contabile_riga_id;

    IF NOT FOUND THEN
        RETURN '[]'::jsonb;   -- riga inesistente o invisibile: decide il chiamante
    END IF;

    -- Stesso predicato, stesso codice; la chiave e' di questo gesto, perche' la
    -- frase sul pulsante parla di correggere.
    SELECT COALESCE(jsonb_agg(
               m.motivo || jsonb_build_object(
                   'reason_key', 'pagamenti.righe.modifica_reason.' || lower(m.motivo ->> 'reason'))
               ORDER BY m.posto), '[]'::jsonb)
      INTO v_motivi
      FROM jsonb_array_elements(
               script.fn_check_riga_contabile_eliminabile_su_distinta(v_contabile))
           WITH ORDINALITY AS m(motivo, posto);

    RETURN v_motivi;
END;
$function$

COMMENT ON FUNCTION script.fn_check_riga_contabile_modificabile(p_contabile_riga_id bigint)
IS 'Un operatore puo'' correggere i fatti di questa riga contabile (importo, date, riferimento)? [] se si'', altrimenti un array ordinato di {codice, reason, reason_key, dettaglio, valori}. Prima i motivi di script.fn_check_riga_contabile_lavorabile (DISTINTA_REGISTRATA, DISTINTA_ANNULLATA, NON_ATTIVA, DISTINTA_GENERATA), con le loro chiavi; se la riga si lavora, quelli di script.fn_check_riga_contabile_eliminabile_su_distinta, perche'' il contenuto di una distinta si tocca, per correggere come per eliminare, solo se e'' compilata a mano e in bozza: DISTINTA_NON_MANUALE (la distinta arrivata da un file: un importo corretto a mano non sarebbe piu'' quello del file) e DISTINTA_VALIDATA (il contenuto e'' fermo: si riporta in bozza), con chiave pagamenti.righe.modifica_reason.<reason in minuscolo>. Abbinare, sospendere e scartare restano possibili in entrambi i casi. La chiamano pagamenti.fn_modifica_riga_contabile, che ne solleva il primo motivo, e la superficie pagamenti.vw_vendite_contabili_righe_azioni. Una riga inesistente o invisibile da'' []: decide chi chiama.';
```

</div>

---
{% include-markdown "signature-core.md" %}
