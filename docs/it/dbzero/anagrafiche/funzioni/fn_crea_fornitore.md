{% include-markdown "it/dbzero/anagrafiche/manual/fn_crea_fornitore.md" %}
# ⚙️ Funzione `fn_crea_fornitore`

```sql
CREATE FUNCTION fn_crea_fornitore(p_soggetto_id uuid, p_campi jsonb, p_contatto jsonb, p_indirizzi jsonb)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_crea_fornitore(p_soggetto_id uuid, p_campi jsonb DEFAULT '{}'::jsonb, p_contatto jsonb DEFAULT NULL::jsonb, p_indirizzi jsonb DEFAULT '[]'::jsonb)
 RETURNS TABLE(fornitore_id bigint, soggetto_ruolo_id bigint)
 LANGUAGE plpgsql
 ROWS 1
AS $function$
DECLARE
    -- Le chiavi opzionali: quelle del backend (_CREATE_ALLOWED),
    -- meno il ruolo e lo stato, che decide la madre, e l'azienda,
    -- che e' quella di chi crea.
    c_ammesse  CONSTANT text[] := ARRAY[
        'codice', 'valuta_id', 'modalita_pagamento_id', 'termine_pagamento_id',
        'ritenuta_acconto', 'ritenuta_aliquota', 'regime_fiscale_rf',
        'rating', 'qualifica_scadenza', 'note'];
    v_azienda  anagrafiche.fornitori.emittente_soggetto_ruolo_id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Fare di un soggetto un fornitore dell'azienda di chi lo
    --   crea: il ruolo FO (lo stesso per tutte le aziende) e la
    --   riga di fornitori per quell'azienda, nello stato iniziale
    --   VE, col contatto e gli indirizzi del ruolo, attraverso
    --   anagrafiche.fn_crea_specializzazione_ruolo. Ritorna
    --   (fornitore_id, soggetto_ruolo_id).
    --
    -- Regole:
    --   - l'azienda e' quella di lavoro di chi agisce
    --     (script.fn_guard_azienda_di_lavoro); nessuna:
    --     E_EMITTENTE_NON_RISOLTO. La predefinita
    --     dell'installazione non e' l'azienda di nessuno;
    --   - una chiave fuori elenco si rifiuta: E_CAMPO_NON_AMMESSO. Fuori
    --     elenco anche split payment e instradamento FE, che sono del
    --     soggetto, e le condizioni di pagamento, che sono del termine;
    --   - lo stato iniziale VE, «in verifica», lo decide la madre;
    --   - il resto e' del building block.
    -- =========================================================
    v_azienda := script.fn_guard_azienda_di_lavoro('anagrafiche.fn_crea_fornitore', 'anagrafiche.fornitori');

    RETURN QUERY
    SELECT s.specializzazione_id, s.soggetto_ruolo_id
      FROM anagrafiche.fn_crea_specializzazione_ruolo(
               p_soggetto_id  := p_soggetto_id,
               p_cd_int_ruolo := 'FO',
               p_tabella      := 'anagrafiche.fornitori'::regclass,
               p_campi        := p_campi,
               p_ammesse      := c_ammesse,
               p_fissi        := jsonb_build_object(
                                     'stato_fornitore_id', (SELECT sf.id
                                                              FROM config.stati_fornitore sf
                                                             WHERE sf.codice_interno = 'VE'),
                                     'emittente_soggetto_ruolo_id', v_azienda),
               p_contatto     := p_contatto,
               p_indirizzi    := p_indirizzi,
               p_porta        := 'anagrafiche.fn_crea_fornitore') AS s;
END;
$function$

COMMENT ON FUNCTION anagrafiche.fn_crea_fornitore(p_soggetto_id uuid, p_campi jsonb, p_contatto jsonb, p_indirizzi jsonb)
IS 'Madre: fa di un soggetto un fornitore dell''azienda di chi lo crea, in una sola istruzione, attraverso anagrafiche.fn_crea_specializzazione_ruolo: il ruolo FO (script.fn_get_or_create_soggetto_ruolo, lo stesso per tutte le aziende), la riga di anagrafiche.fornitori per l''azienda di lavoro di chi agisce (script.fn_guard_azienda_di_lavoro), nello stato iniziale VE, il contatto del ruolo (anagrafiche.fn_crea_contatto, se p_contatto non è NULL) e gli indirizzi del ruolo (anagrafiche.fn_crea_indirizzi_ruolo, con l''auto-clone dei tipi obbligatori; quelli che il ruolo ha già, perché il soggetto è fornitore di un''altra azienda, restano). Chi non ha un''azienda di lavoro (nessuna sessione, o il super admin senza azienda scelta): E_EMITTENTE_NON_RISOLTO. p_campi: le chiavi opzionali codice, valuta_id, modalita_pagamento_id, termine_pagamento_id, ritenuta_acconto, ritenuta_aliquota, regime_fiscale_rf, rating, qualifica_scadenza, note; le assenti e le null al DEFAULT (il codice lo genera il trigger); una chiave estranea: E_CAMPO_NON_AMMESSO, col campo. Split payment e instradamento FE non sono chiavi: sono del soggetto (anagrafiche.soggetti, anagrafiche.dati_societari); le condizioni di pagamento sono del termine. Lo stato non è un campo: un altro stato è un UPDATE dopo. Soggetto mancante o campi non oggetto: E_SCRIPT_CHIAMATA_NON_VALIDA. Contatto e indirizzi rifiutano con i codici dei loro BB; i tipi obbligatori li pretende il guard differito al commit. Il soggetto che è già fornitore di quell''azienda (uq_fornitori_ruolo_emittente), il codice doppio (uq_fornitori_codice) e FK (fk_fornitori_regimi_fiscali compresa) escono dai vincoli, che il backend traduce per nome. Non controlla il permesso (dominio anagrafiche). INVOKER. Ritorna (fornitore_id, soggetto_ruolo_id).';
```

</div>

---
{% include-markdown "signature-core.md" %}
