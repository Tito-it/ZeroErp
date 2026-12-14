{% include-markdown "it/dbzero/pagamenti/manual/fn_cambia_stato_distinta.md" %}
# ⚙️ Funzione `fn_cambia_stato_distinta`

```sql
CREATE FUNCTION fn_cambia_stato_distinta(p_contabile_id bigint, p_stato text)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_cambia_stato_distinta(p_contabile_id bigint, p_stato text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: i gesti «valida», «riapri» e «annulla» della distinta. Lo stato
--   voluto arriva per codice_interno; il passaggio lo giudicano matrice e
--   guard della tabella.
DECLARE
    v_utente  config.user_override_aree.auth_user_id%TYPE;
    v_stato_a pagamenti.vendite_contabili_stati.id%TYPE;
    v_trovata boolean;
BEGIN
    -- 0) Il permesso, lo stesso degli altri verbi della distinta.
    v_utente := script.fn_utente_di_sessione('pagamenti.fn_cambia_stato_distinta');
    PERFORM script.fn_guard_livello_area(v_utente, 'pagamenti', 'TUTTO');

    -- 1) Lo stato voluto. CHIUSA non si chiede: la distinta si chiude
    --    registrandola. Uno stato che il catalogo non ha, o spento, lo
    --    produce solo un chiamante rotto.
    IF p_stato = 'CHIUSA' THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_cambia_stato_distinta',
            'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
            jsonb_build_object('parametro', 'p_stato', 'valore', p_stato),
            NULL::uuid,
            'pagamenti.fn_cambia_stato_distinta',
            'p_stato: una distinta si chiude registrandola (pagamenti.fn_posta_contabile)');
    END IF;

    SELECT s.id INTO v_stato_a
      FROM pagamenti.vendite_contabili_stati s
     WHERE s.codice_interno = p_stato
       AND s.attivo IS TRUE;

    IF v_stato_a IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_cambia_stato_distinta',
            'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
            jsonb_build_object('parametro', 'p_stato', 'valore', p_stato),
            NULL::uuid,
            'pagamenti.fn_cambia_stato_distinta',
            'p_stato (codice_interno di uno stato attivo della distinta)');
    END IF;

    -- 2) La distinta, bloccata, nel perimetro di chi agisce: «non esiste»
    --    e «non e' tua» rispondono uguale.
    PERFORM 1
       FROM pagamenti.vendite_contabili c
      WHERE c.id = p_contabile_id
        FOR UPDATE;
    v_trovata := FOUND;

    IF NOT v_trovata
       OR NOT COALESCE(script.fn_check_user_emittente_scope(
              v_utente,
              script.fn_resolve_emittente_fiscale_id('contabile', p_contabile_id)),
              false) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_cambia_stato_distinta',
            'E_CONTABILE_NON_TROVATA',
            jsonb_build_object('contabile_id', p_contabile_id),
            NULL::uuid,
            COALESCE(p_contabile_id::text, '(nessuna)'));
    END IF;

    -- 3) Il passaggio: matrice, validazione, specie e distinta ferma li
    --    giudicano i trigger della tabella, coi loro codici.
    UPDATE pagamenti.vendite_contabili c
       SET stato_id = v_stato_a
     WHERE c.id = p_contabile_id;
END;
$function$

COMMENT ON FUNCTION pagamenti.fn_cambia_stato_distinta(p_contabile_id bigint, p_stato text)
IS 'VERBO: i gesti «valida», «riapri» e «annulla» della distinta contabile. Prima riga script.fn_guard_livello_area(utente, pagamenti, TUTTO): sotto il livello, o senza utente, E_PERMESSO_NEGATO. Riceve lo stato voluto per codice_interno (VALIDATA, BOZZA, ANNULLATA). CHIUSA non si chiede, perche'' una distinta si chiude registrandola (pagamenti.fn_posta_contabile): chiederla, o chiedere uno stato che il catalogo non ha attivo, e'' E_PAGAMENTI_CHIAMATA_NON_VALIDA. La distinta inesistente o fuori perimetro risponde E_CONTABILE_NON_TROVATA. Il passaggio lo giudicano i trigger della tabella: la matrice (E_CONTABILE_TRANSIZIONE_NON_AMMESSA), la validazione (i motivi di script.fn_check_contabile_validabile), la riapertura e l''annullo riservati alla manuale, la distinta ferma in uno stato finale. Chiedere lo stato che la distinta ha gia'' non e'' un passaggio: nessun guard lo giudica, e la riga resta com''e'' (si aggiornano solo le colonne d''audit). SECURITY DEFINER del proprietario, search_path bloccato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
