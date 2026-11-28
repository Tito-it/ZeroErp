{% include-markdown "it/dbzero/script/manual/fn_get_ba_emittente_sr_id.md" %}
# ⚙️ Funzione `fn_get_ba_emittente_sr_id`

```sql
CREATE FUNCTION fn_get_ba_emittente_sr_id(p_billing_account_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_get_ba_emittente_sr_id(p_billing_account_id bigint)
 RETURNS bigint
 LANGUAGE sql
 STABLE COST 5000
AS $function$
    -- Scopo: «quale emittente fattura questo billing account?» —
    --   il soggetto_ruolo dell'emittente, o NULL se non risolvibile.
    --   1) il collegamento del BA; 2) altrimenti l'azienda a cui
    --   un BA nasce legato (chi agisce, poi la predefinita), da
    --   script.fn_get_ba_nuovo_emittente_sr_id.
    -- ⚠️ Il CASE esterno non e' ridondante. Senza, un BA NULL
    --   cadrebbe nel ramo 2 e si vedrebbe rispondere un emittente:
    --   «nessun billing account» verrebbe letto come «billing
    --   account non ancora collegato», che e' una cosa diversa e
    --   apre invece di chiudere.
    SELECT CASE
             WHEN p_billing_account_id IS NULL THEN NULL
             ELSE COALESCE(
                    -- 1) Collegamento del BA. Al massimo una riga:
                    --    uq_emittenti_fiscali_ba. Vince sempre: il
                    --    COALESCE non valuta il ramo dopo.
                    (SELECT efba.emittente_soggetto_ruolo_id
                       FROM anagrafiche.emittenti_fiscali_billing_account efba
                      WHERE efba.billing_account_id = p_billing_account_id),
                    -- 2) Il BA non ancora collegato: e' l'istante fra
                    --    l'INSERT e il trigger AFTER z90_link_ef, cioe'
                    --    il RETURNING. La riserva dice cio' che il
                    --    trigger sta per scrivere, con la STESSA
                    --    funzione che usa lui.
                    script.fn_get_ba_nuovo_emittente_sr_id('script.fn_get_ba_emittente_sr_id')
                  )
           END;
$function$

COMMENT ON FUNCTION script.fn_get_ba_emittente_sr_id(p_billing_account_id bigint)
IS 'L''azienda (soggetto_ruolo_id dell''emittente) che fattura un billing account, per chi agisce; NULL se non e'' risolvibile. Due livelli: 1) il collegamento del billing account in anagrafiche.emittenti_fiscali_billing_account (al massimo uno, uq_emittenti_fiscali_ba), che vince sempre; 2) senza collegamento, l''azienda a cui un billing account nasce legato, script.fn_get_ba_nuovo_emittente_sr_id (in sessione quella di chi agisce, altrimenti la predefinita): la stessa funzione con cui anagrafiche.trgfn_billing_account_link_ef scrive il collegamento. Ogni billing account nasce collegato e il collegamento non si toglie: il livello 2 risponde nell''istante della nascita, fra l''INSERT e il trigger AFTER che scrive il collegamento (il RETURNING, che la policy del billing account giudica con questa funzione), e a un id che non e'' un billing account. Non solleva, perche'' la chiamano le policy ef_whitelist del billing account: un id sbagliato lo rifiutano gli involucri per chi scrive, anagrafiche.fn_get_emittente_fiscale_id e anagrafiche.fn_get_emittente_fiscale_pk (E_BILLING_ACCOUNT_NOT_FOUND). Input NULL: NULL, perche'' «nessun billing account» non e'' un billing account da collegare. Non risale l''albero dei billing account: l''omogeneita'' di padre e figli la tiene anagrafiche.fn_guard_albero_ba_emittente. Non applica il perimetro: dice chi fattura, non chi puo'' vedere. La risposta che non guarda chi agisce e'' script.fn_get_ba_emittente_sr_id_installazione. STABLE e non PARALLEL SAFE, perche'' la delegata del livello 2 non lo e''; COST 5000, perche'' legge tabelle ed e'' nominata dalle policy.';
```

</div>

---
{% include-markdown "signature-core.md" %}
