{% include-markdown "it/dbzero/script/manual/fn_ruolo_visibile_a_chi_agisce.md" %}
# ⚙️ Funzione `fn_ruolo_visibile_a_chi_agisce`

```sql
CREATE FUNCTION fn_ruolo_visibile_a_chi_agisce(p_soggetto_ruolo_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_ruolo_visibile_a_chi_agisce(p_soggetto_ruolo_id bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE COST 5000
AS $function$
    -- Scopo: una regola che giudica i ruoli di un soggetto guarda anche questo?
    --   Senza una veste (un processo, la manutenzione) si': nessuno a cui
    --   nascondere qualcosa. Con una veste, solo se la sessione vede il ruolo.
    SELECT script.fn_ruolo_applicativo_di_sessione('script.fn_ruolo_visibile_a_chi_agisce') IS NULL
        OR script.fn_ruolo_in_perimetro(p_soggetto_ruolo_id)
$function$

COMMENT ON FUNCTION script.fn_ruolo_visibile_a_chi_agisce(p_soggetto_ruolo_id bigint)
IS 'Chi agisce vede il soggetto-ruolo? Come script.fn_ruolo_in_perimetro, con una differenza: senza una veste in sessione (un processo, la manutenzione) risponde sempre true. È per le regole che giudicano i ruoli di un soggetto: a un operatore non parlano dei clienti di un''azienda che non vede, a un processo non saltano nessun controllo. Non è un permesso di lettura: quello è di script.fn_ruolo_in_perimetro e delle policy. La leggono anagrafiche.fn_indirizzi_obbligatori_mancanti_soggetto_e_ruoli, anagrafiche.trgfn_soggetti_guard_obbligatori_ruoli e anagrafiche.fn_indirizzi_ruoli_non_ammessi_conta.';
```

</div>

---
{% include-markdown "signature-core.md" %}
