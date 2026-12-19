{% include-markdown "it/dbzero/anagrafiche/manual/fn_crea_reseller.md" %}
# ⚙️ Funzione `fn_crea_reseller`

```sql
CREATE FUNCTION fn_crea_reseller(p_soggetto_id uuid, p_campi jsonb, p_contatto jsonb, p_indirizzi jsonb)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_crea_reseller(p_soggetto_id uuid, p_campi jsonb DEFAULT '{}'::jsonb, p_contatto jsonb DEFAULT NULL::jsonb, p_indirizzi jsonb DEFAULT '[]'::jsonb)
 RETURNS TABLE(reseller_id bigint, soggetto_ruolo_id bigint)
 LANGUAGE plpgsql
 ROWS 1
AS $function$
DECLARE
    -- Le chiavi di p_campi: il ruolo lo decide la madre, lo
    -- stato acceso e' il DEFAULT della colonna, l'azienda e'
    -- quella di chi crea.
    c_ammesse CONSTANT text[] := ARRAY['codice', 'descrizione'];
    v_auth_user_id anagrafiche.identita_digitali.auth_user_id%TYPE;
    v_azienda      anagrafiche.resellers.emittente_soggetto_ruolo_id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Fare di un soggetto un reseller dell'azienda di chi lo
    --   crea: il ruolo RE (lo stesso per tutte le aziende) e la
    --   riga di anagrafiche.resellers per quell'azienda, accesa,
    --   col contatto e gli indirizzi del ruolo, attraverso
    --   anagrafiche.fn_crea_specializzazione_ruolo. Ritorna
    --   (reseller_id, soggetto_ruolo_id).
    --
    -- Regole:
    --   - l'azienda e' quella di lavoro di chi agisce
    --     (script.fn_resolve_emittente_for_user); nessuna:
    --     E_EMITTENTE_NON_RISOLTO. La predefinita
    --     dell'installazione non e' l'azienda di nessuno;
    --   - chiavi ammesse: codice e descrizione; un'altra:
    --     E_CAMPO_NON_AMMESSO;
    --   - il resto e' del building block.
    -- =========================================================
    v_auth_user_id := script.fn_utente_di_sessione('anagrafiche.fn_crea_reseller');
    IF v_auth_user_id IS NOT NULL THEN
        SELECT ef.soggetto_ruolo_id
          INTO v_azienda
          FROM anagrafiche.emittenti_fiscali ef
         WHERE ef.id = script.fn_resolve_emittente_for_user(v_auth_user_id);
    END IF;

    IF v_azienda IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'anagrafiche.fn_crea_reseller',
            'E_EMITTENTE_NON_RISOLTO',
            jsonb_build_object(
                'detail',       'chi crea il reseller non ha un''azienda di lavoro: il reseller e'' di un''azienda',
                'campo',        'emittente_soggetto_ruolo_id',
                'tabella',      'anagrafiche.resellers',
                'auth_user_id', v_auth_user_id),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    RETURN QUERY
    SELECT s.specializzazione_id, s.soggetto_ruolo_id
      FROM anagrafiche.fn_crea_specializzazione_ruolo(
               p_soggetto_id  := p_soggetto_id,
               p_cd_int_ruolo := 'RE',
               p_tabella      := 'anagrafiche.resellers'::regclass,
               p_campi        := p_campi,
               p_ammesse      := c_ammesse,
               p_fissi        := jsonb_build_object('emittente_soggetto_ruolo_id', v_azienda),
               p_contatto     := p_contatto,
               p_indirizzi    := p_indirizzi,
               p_porta        := 'anagrafiche.fn_crea_reseller') AS s;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_crea_reseller(p_soggetto_id uuid, p_campi jsonb, p_contatto jsonb, p_indirizzi jsonb)
IS 'Madre: fa di un soggetto esistente un reseller dell''azienda di chi lo crea, in una sola istruzione, attraverso anagrafiche.fn_crea_specializzazione_ruolo: il ruolo RE (script.fn_get_or_create_soggetto_ruolo, lo stesso per tutte le aziende), la riga di anagrafiche.resellers per l''azienda di lavoro di chi agisce (script.fn_resolve_emittente_for_user), accesa e in uso, il contatto del ruolo (anagrafiche.fn_crea_contatto, se p_contatto non è NULL) e gli indirizzi del ruolo (anagrafiche.fn_crea_indirizzi_ruolo, con l''auto-clone dei tipi obbligatori del requisito del ruolo). Chi non ha un''azienda di lavoro (nessuna sessione, o il super admin senza azienda scelta): E_EMITTENTE_NON_RISOLTO. p_campi: codice (facoltativo: assente, lo genera il trigger) e descrizione (obbligatoria: assente, la rifiuta il NOT NULL); una chiave estranea: E_CAMPO_NON_AMMESSO, col campo. Soggetto mancante o campi non oggetto: E_SCRIPT_CHIAMATA_NON_VALIDA. Una natura che il ruolo non ammette: E_RUOLO_NATURA_NON_AMMESSA. Il soggetto che ha già il reseller per quell''azienda (uq_resellers_ruolo_emittente) e il codice doppio (uq_resellers_codice) escono dai vincoli, che il backend traduce per nome. Non controlla il permesso (dominio anagrafiche). INVOKER. Ritorna (reseller_id, soggetto_ruolo_id).';
```

</div>

---
{% include-markdown "signature-core.md" %}
