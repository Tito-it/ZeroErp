{% include-markdown "it/dbzero/script/manual/fn_scope_ef_whitelist_via_efba.md" %}
# ⚙️ Funzione `fn_scope_ef_whitelist_via_efba`

```sql
CREATE FUNCTION fn_scope_ef_whitelist_via_efba(p_auth_user_id integer, p_billing_account_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_scope_ef_whitelist_via_efba(p_auth_user_id integer, p_billing_account_id bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE COST 5000
AS $function$
    -- Scopo: il billing account e' visibile all'utente? Un BA ha UN emittente,
    --   ma quale lo dice script.fn_get_ba_emittente_sr_id, che non e' un fatto
    --   della riga: legame esplicito, altrimenti l'emittente dell'utente in
    --   sessione, altrimenti quello di default. Per questo non e' un modo di
    --   fn_resolve_emittente_fiscale_id (la domanda di FATTO).
    -- ⭐ Rev 2026-10-18 (20261018-49, D-3b-2 ondata 2): la stessa composizione
    --   delle policy (20261018-50), in convenzione SOGGETTO_RUOLO: il perimetro
    --   (fn_get_emittenti_scope_sr_ids) e l'emittente del BA interrogati con
    --   fn_scope_ef_perimetro. Prima era plpgsql con la stessa logica scritta
    --   a mano: NULL = tutti, '{}' = nessuno, BA senza emittente = false.
    --   Stesse risposte; utente NULL -> perimetro '{}' -> false.
    SELECT script.fn_scope_ef_perimetro(
        script.fn_get_emittenti_scope_sr_ids(p_auth_user_id),
        script.fn_get_ba_emittente_sr_id(p_billing_account_id))
$function$

COMMENT ON FUNCTION script.fn_scope_ef_whitelist_via_efba(p_auth_user_id integer, p_billing_account_id bigint)
IS 'Il conto (anagrafiche.billing_account) e'' visibile all''utente? Un conto ha un emittente solo, e quale lo dice script.fn_get_ba_emittente_sr_id: il legame esplicito, altrimenti l''emittente dell''utente in sessione, altrimenti quello di default. Per questo non e'' un modo di script.fn_resolve_emittente_fiscale_id: l''emittente del conto non e'' un fatto della riga. La risposta e'' il confronto di script.fn_scope_ef_perimetro fra il perimetro dell''utente in convenzione soggetto-ruolo (script.fn_get_emittenti_scope_sr_ids: NULL = tutti, vuoto = nessuno) e quell''emittente: la stessa composizione delle policy del conto, per chi non sta in una policy (script.trgfn_doc_guard_emittente_ba). Utente NULL -> false; super admin senza azienda attiva -> true; nessuna veste OPERATORE utilizzabile, nessun emittente assegnato o emittente del conto fuori dal perimetro -> false; conto senza emittente -> false, salvo per chi vede tutte le aziende. STABLE, COST 5000.';
```

</div>

---
{% include-markdown "signature-core.md" %}
