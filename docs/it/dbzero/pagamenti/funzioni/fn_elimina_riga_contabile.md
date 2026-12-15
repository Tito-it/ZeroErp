{% include-markdown "it/dbzero/pagamenti/manual/fn_elimina_riga_contabile.md" %}
# ⚙️ Funzione `fn_elimina_riga_contabile`

```sql
CREATE FUNCTION fn_elimina_riga_contabile(p_contabile_riga_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_elimina_riga_contabile(p_contabile_riga_id bigint)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: il gesto «togli la riga» dell'operatore. Ritorna l'id.
-- ⭐ Se si elimina lo dice script.fn_check_riga_contabile_eliminabile, che il
--    guard del contenuto chiama su ogni disattivazione: qui non si ripete.
DECLARE
    v_utente config.user_emittenti_fiscali.auth_user_id%TYPE;
    v_riga   pagamenti.vendite_contabili_righe%ROWTYPE;
BEGIN
    -- 0) Il permesso, lo stesso dei verbi della distinta, e le GUC delle porte
    --    «GUC + proprietario» spente.
    v_utente := script.fn_utente_di_sessione('pagamenti.fn_elimina_riga_contabile');
    PERFORM script.fn_guard_livello_area(v_utente, 'pagamenti', 'TUTTO');

    PERFORM set_config('zeroerp.allow_contabile_riga_delete_override', '', true);
    PERFORM set_config('zeroerp.maintenance_reset_lotto_draft', '', true);

    v_riga := pagamenti.fn_prendi_riga_contabile(
                  v_utente, p_contabile_riga_id, 'pagamenti.fn_elimina_riga_contabile');

    UPDATE pagamenti.vendite_contabili_righe cr
       SET attivo = false
     WHERE cr.id = v_riga.id;

    RETURN v_riga.id;
END;
$function$

COMMENT ON FUNCTION pagamenti.fn_elimina_riga_contabile(p_contabile_riga_id bigint)
IS 'VERBO: il gesto «togli la riga» da una distinta contabile. Prima riga script.fn_guard_livello_area(utente, pagamenti, TUTTO). La riga resta, spenta (attivo = false), e nessun conto la legge piu''. Si toglie solo da una distinta compilata a mano e in bozza: lo dice script.fn_check_riga_contabile_eliminabile, che pagamenti.trgfn_vendite_contabili_righe_guard_contenuto chiama su ogni disattivazione sollevandone il primo motivo. La riga inesistente, gia'' eliminata o fuori perimetro risponde E_RIGA_CONTABILE_NON_TROVATA. Ritorna l''id. SECURITY DEFINER del proprietario, search_path bloccato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
