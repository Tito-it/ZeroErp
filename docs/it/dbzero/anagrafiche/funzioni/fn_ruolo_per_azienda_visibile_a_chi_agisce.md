{% include-markdown "it/dbzero/anagrafiche/manual/fn_ruolo_per_azienda_visibile_a_chi_agisce.md" %}
# ⚙️ Funzione `fn_ruolo_per_azienda_visibile_a_chi_agisce`

```sql
CREATE FUNCTION fn_ruolo_per_azienda_visibile_a_chi_agisce(p_soggetto_ruolo_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_ruolo_per_azienda_visibile_a_chi_agisce(p_soggetto_ruolo_id bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE COST 5000
AS $function$
    -- Scopo: il ruolo ha una riga accesa in un'azienda del perimetro di chi
    --   agisce? Senza una veste (un processo, la manutenzione) si': nessuno a
    --   cui nascondere qualcosa.
    SELECT script.fn_ruolo_applicativo_di_sessione('anagrafiche.fn_ruolo_per_azienda_visibile_a_chi_agisce') IS NULL
        OR EXISTS (
            SELECT 1
              FROM (SELECT f.soggetto_ruolo_id, f.emittente_soggetto_ruolo_id
                      FROM anagrafiche.fornitori f
                     WHERE f.attivo
                    UNION ALL
                    SELECT r.soggetto_ruolo_id, r.emittente_soggetto_ruolo_id
                      FROM anagrafiche.resellers r
                     WHERE r.attivo) x
             WHERE x.soggetto_ruolo_id = p_soggetto_ruolo_id
               AND script.fn_scope_ef_via(
                       script.fn_utente_di_sessione('anagrafiche.fn_ruolo_per_azienda_visibile_a_chi_agisce'),
                       'soggetto_ruolo', x.emittente_soggetto_ruolo_id))
$function$

COMMENT ON FUNCTION anagrafiche.fn_ruolo_per_azienda_visibile_a_chi_agisce(p_soggetto_ruolo_id bigint)
IS 'Building block: chi agisce vede il ruolo che ha una riga per azienda (il fornitore, il reseller)? Si'' se una sua riga accesa e'' di un''azienda del perimetro (script.fn_scope_ef_via), oppure senza una veste in sessione (un processo, la manutenzione). Un ruolo di un altro tipo non ha righe qui: con una veste risponde false, e per lui c''e'' script.fn_ruolo_visibile_a_chi_agisce, che dice invece chi vede contatti, indirizzi e conti del ruolo. Serve a decidere se una frase puo'' nominare il ruolo: non e'' un permesso. La chiama anagrafiche.trgfn_soggetti_guard_ruoli_accesi. STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
