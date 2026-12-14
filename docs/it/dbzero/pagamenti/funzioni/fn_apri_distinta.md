{% include-markdown "it/dbzero/pagamenti/manual/fn_apri_distinta.md" %}
# ⚙️ Funzione `fn_apri_distinta`

```sql
CREATE FUNCTION fn_apri_distinta(p_centro_riscossione_id bigint, p_data_contabile date, p_ente_incasso_id bigint, p_importo_dichiarato numeric, p_data_registrazione date, p_emittente_fiscale_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_apri_distinta(p_centro_riscossione_id bigint, p_data_contabile date, p_ente_incasso_id bigint DEFAULT NULL::bigint, p_importo_dichiarato numeric DEFAULT NULL::numeric, p_data_registrazione date DEFAULT NULL::date, p_emittente_fiscale_id bigint DEFAULT NULL::bigint)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: il gesto «apri distinta» dell'operatore. La distinta e' MANUALE e
--   nasce in BOZZA: specie e stato non si scelgono. Se l'operatore ne ha
--   gia' una con gli stessi dati la ritrova (D12-a), e il totale dichiarato
--   passato diventa il suo.
DECLARE
    v_utente config.user_override_aree.auth_user_id%TYPE;
    v_id     pagamenti.vendite_contabili.id%TYPE;
BEGIN
    -- 0) Il permesso: il livello TUTTO sull'area pagamenti, lo stesso dei
    --    verbi delle sistemazioni e degli altri verbi della distinta.
    v_utente := script.fn_utente_di_sessione('pagamenti.fn_apri_distinta');
    PERFORM script.fn_guard_livello_area(v_utente, 'pagamenti', 'TUTTO');

    -- 1) La nascita (o il riuso) dal building block: centro e data mancanti
    --    sono E_CONTABILE_DATI_OBBLIGATORI, la nascita la giudica
    --    trgfn_vendite_contabili_guard_nascita, il perimetro il guard di
    --    scope della tabella.
    v_id := pagamenti.fn_get_or_create_vendite_contabile(
        p_centro_riscossione_id => p_centro_riscossione_id,
        p_data_contabile        => p_data_contabile,
        p_data_registrazione    => COALESCE(p_data_registrazione, script.fn_data_operativa()),
        p_ente_incasso_id       => p_ente_incasso_id,
        p_lotto_id              => NULL,
        p_codice_stato_interno  => 'BOZZA',
        p_meta                  => '{}'::jsonb,
        p_origine               => 'MANUALE',
        p_emittente_fiscale_id  => p_emittente_fiscale_id);

    -- 2) Il totale dichiarato. Sulla distinta ritrovata si scrive solo se
    --    cambia: un salvataggio identico non tocca la riga.
    UPDATE pagamenti.vendite_contabili c
       SET importo_dichiarato = p_importo_dichiarato
     WHERE c.id = v_id
       AND c.importo_dichiarato IS DISTINCT FROM p_importo_dichiarato;

    RETURN v_id;
END;
$function$

COMMENT ON FUNCTION pagamenti.fn_apri_distinta(p_centro_riscossione_id bigint, p_data_contabile date, p_ente_incasso_id bigint, p_importo_dichiarato numeric, p_data_registrazione date, p_emittente_fiscale_id bigint)
IS 'VERBO: il gesto «apri distinta» dell''operatore. Prima riga script.fn_guard_livello_area(utente, pagamenti, TUTTO): sotto il livello, o senza utente, E_PERMESSO_NEGATO. Riceve centro, data contabile, canale, totale dichiarato, data di lavoro (di default il giorno operativo) e, facoltativa, l''azienda. La distinta e'' MANUALE e nasce in BOZZA: specie e stato non si scelgono. Se l''operatore ha gia'' una distinta con gli stessi dati la ritrova (pagamenti.fn_get_or_create_vendite_contabile, che non riusa mai una correzione ne'' la distinta di un atto), e il totale dichiarato passato diventa il suo. Centro o data mancanti sono E_CONTABILE_DATI_OBBLIGATORI; l''azienda la risolve il building block e la giudica il guard di perimetro della tabella; canale e centro devono coincidere (E_CONTABILE_CENTRO_ENTE_INCOERENTE). Ritorna l''id della distinta. SECURITY DEFINER del proprietario, search_path bloccato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
