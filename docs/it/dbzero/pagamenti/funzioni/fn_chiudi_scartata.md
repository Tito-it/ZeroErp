{% include-markdown "it/dbzero/pagamenti/manual/fn_chiudi_scartata.md" %}
# ⚙️ Funzione `fn_chiudi_scartata`

```sql
CREATE FUNCTION fn_chiudi_scartata(p_contabile_riga_id bigint, p_esito text, p_nota text)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_chiudi_scartata(p_contabile_riga_id bigint, p_esito text, p_nota text DEFAULT NULL::text)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: il VERBO che chiude lo scarto di una riga sotto una distinta
--   registrata. Ritorna l'id della riga.
-- ⭐ Se lo scarto si chiude lo dice script.fn_check_scarto_chiudibile,
--    la stessa che leggono il guard delle colonne e la superficie
--    (vw_vendite_contabili_righe_azioni, vw_incassi_da_risolvere).
-- ⚠️ I valori di p_esito li dice il CHECK della colonna
--    (RESTITUITA, SPIEGATA): un valore diverso e' il suo errore.
DECLARE
    v_utente       config.user_emittenti_fiscali.auth_user_id%TYPE;
    v_riga         pagamenti.vendite_contabili_righe%ROWTYPE;
    -- NUDO di proposito: i motivi della check, non una colonna.
    v_motivi       jsonb;
BEGIN
    v_utente := script.fn_utente_di_sessione('pagamenti.fn_chiudi_scartata');
    PERFORM script.fn_guard_azione(v_utente, 'registra_distinta');

    PERFORM set_config('zeroerp.allow_contabile_riga_delete_override', '', true);
    PERFORM set_config('zeroerp.maintenance_reset_lotto_draft', '', true);

    IF p_contabile_riga_id IS NULL OR p_contabile_riga_id <= 0
       OR NULLIF(btrim(p_esito), '') IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_chiudi_scartata',
            'E_PAGAMENTI_CHIAMATA_NON_VALIDA',
            jsonb_build_object('p_contabile_riga_id', p_contabile_riga_id,
                               'p_esito',             p_esito),
            NULL::uuid,
            'pagamenti.fn_chiudi_scartata',
            'servono la riga e l''esito');
    END IF;

    -- La riga, sotto lucchetto, e il perimetro sulla sua distinta:
    -- fuori perimetro la riga «non c'e'».
    SELECT cr.* INTO v_riga
      FROM pagamenti.vendite_contabili_righe cr
     WHERE cr.id = p_contabile_riga_id
       FOR UPDATE;

    IF v_riga.id IS NULL
       OR NOT COALESCE(script.fn_check_user_emittente_scope(
              v_utente,
              script.fn_resolve_emittente_fiscale_id('contabile', v_riga.contabile_id)),
              false) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_chiudi_scartata',
            'E_RIGA_CONTABILE_NON_TROVATA',
            jsonb_build_object('contabile_riga_id', p_contabile_riga_id),
            NULL::uuid,
            p_contabile_riga_id::text);
    END IF;

    -- Dopo il lucchetto: lo stato che la check legge e' quello vero.
    v_motivi := script.fn_check_scarto_chiudibile(v_riga.id);
    PERFORM script.fn_raise_primo_motivo_se_presente(
        'database', 'pagamenti.fn_chiudi_scartata',
        v_motivi,
        NULL,
        NULL::uuid,
        jsonb_build_object(
            'contabile_id', v_riga.contabile_id,
            'reason',       v_motivi -> 0 ->> 'reason'));

    UPDATE pagamenti.vendite_contabili_righe cr
       SET esito_scarto      = btrim(p_esito),
           nota_esito_scarto = NULLIF(btrim(p_nota), ''),
           data_esito_scarto = now(),
           user_esito_scarto = script.fn_nome_utente_di_sessione()
     WHERE cr.id = v_riga.id;

    RETURN v_riga.id;
END;
$function$

COMMENT ON FUNCTION pagamenti.fn_chiudi_scartata(p_contabile_riga_id bigint, p_esito text, p_nota text)
IS 'VERBO che chiude lo scarto di una riga contabile sotto una distinta registrata: dice com''e'' finito il denaro che non era nostro, RESTITUITA o SPIEGATA (i valori del CHECK di esito_scarto), con una nota facoltativa. Prima riga script.fn_guard_azione(utente, registra_distinta), poi le GUC delle porte «GUC + proprietario» spente, la riga sotto lucchetto e il perimetro sulla sua distinta (fuori perimetro: E_RIGA_CONTABILE_NON_TROVATA). Se lo scarto si chiude lo dice script.fn_check_scarto_chiudibile, chiamata dopo il lucchetto, di cui il verbo solleva il primo motivo con script.fn_raise_primo_motivo_se_presente (E_RIGA_CONTABILE_SCARTO_NON_CHIUDIBILE, reason nel contesto): e'' la stessa regola che legge il guard pagamenti.trgfn_vendite_contabili_righe_guard_colonne_verbo e che mostrano spenta pagamenti.vw_vendite_contabili_righe_azioni e pagamenti.vw_incassi_da_risolvere. Scrive esito_scarto, nota_esito_scarto, data_esito_scarto e user_esito_scarto (l''operatore di sessione), una volta: e'' l''unica scrittura che la porta di pagamenti.trgfn_vendite_contabili_righe_guard_distinta_finale ammette sotto una distinta registrata. Ritorna l''id della riga. SECURITY DEFINER del proprietario, search_path bloccato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
