{% include-markdown "it/dbzero/anagrafiche/manual/fn_ha_livello_correzione_id_fiscale.md" %}
# ⚙️ Funzione `fn_ha_livello_correzione_id_fiscale`

```sql
CREATE FUNCTION fn_ha_livello_correzione_id_fiscale(p_utente integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_ha_livello_correzione_id_fiscale(p_utente integer)
 RETURNS boolean
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT ((p_utente IS NOT NULL) AND COALESCE((script.fn_resolve_livello_oggetto(p_utente, 'anagrafiche'::character varying, 'soggetto'::character varying, NULL::character varying) = 'TUTTO'::config.livello_accesso), false));
END

COMMENT ON FUNCTION anagrafiche.fn_ha_livello_correzione_id_fiscale(p_utente integer)
IS 'Vero se l''utente ha il livello TUTTO sull''oggetto anagrafiche.soggetto (script.fn_resolve_livello_oggetto): e'' la condizione per correggere codice fiscale, partita IVA e stato del soggetto dentro la finestra di correzione. Utente NULL: falso. La leggono anagrafiche.fn_id_fiscale_bloccato (dentro la finestra corregge solo chi ha il livello) e anagrafiche.trgfn_soggetti_guard_id_fiscale_immutabile (il motivo della finestra chiusa lo dice solo a chi ha il livello). STABLE, INVOKER: legge i permessi di chi agisce.';
```

</div>

---
{% include-markdown "signature-core.md" %}
