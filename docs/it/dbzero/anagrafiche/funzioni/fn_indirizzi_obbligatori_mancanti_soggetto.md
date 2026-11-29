{% include-markdown "it/dbzero/anagrafiche/manual/fn_indirizzi_obbligatori_mancanti_soggetto.md" %}
# ⚙️ Funzione `fn_indirizzi_obbligatori_mancanti_soggetto`

```sql
CREATE FUNCTION fn_indirizzi_obbligatori_mancanti_soggetto(p_soggetto_id uuid, p_tipo_soggetto_dettaglio_id bigint, p_oggi date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_indirizzi_obbligatori_mancanti_soggetto(p_soggetto_id uuid, p_tipo_soggetto_dettaglio_id bigint, p_oggi date)
 RETURNS TABLE(tipo_indirizzo_id integer, ripiego_tipo_indirizzo_id integer)
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT o.tipo_indirizzo_id,
     o.ripiego_tipo_indirizzo_id
    FROM anagrafiche.fn_indirizzi_obbligatori_natura(fn_indirizzi_obbligatori_mancanti_soggetto.p_tipo_soggetto_dettaglio_id, fn_indirizzi_obbligatori_mancanti_soggetto.p_oggi) o(tipo_indirizzo_id, ripiego_tipo_indirizzo_id)
   WHERE ((EXISTS ( SELECT 1
            FROM anagrafiche.soggetti s
           WHERE (s.id = fn_indirizzi_obbligatori_mancanti_soggetto.p_soggetto_id))) AND (NOT (EXISTS ( SELECT 1
            FROM anagrafiche.indirizzi_soggetti i
           WHERE ((i.soggetto_id = fn_indirizzi_obbligatori_mancanti_soggetto.p_soggetto_id) AND ((i.tipo_indirizzo_id = o.tipo_indirizzo_id) OR (i.tipo_indirizzo_id = o.ripiego_tipo_indirizzo_id)))))))
   ORDER BY o.tipo_indirizzo_id;
END

COMMENT ON FUNCTION anagrafiche.fn_indirizzi_obbligatori_mancanti_soggetto(p_soggetto_id uuid, p_tipo_soggetto_dettaglio_id bigint, p_oggi date)
IS 'Gli indirizzi obbligatori che mancano a un soggetto su una natura data, il giorno dato: i requisiti della natura passata, non di quella del soggetto (anagrafiche.fn_indirizzi_obbligatori_natura, tipo e ripiego), che nessun indirizzo del soggetto in anagrafiche.indirizzi_soggetti soddisfa, ne'' del tipo ne'' del ripiego; col tipo richiesto e il ripiego (NULL se la riga chiede il solo tipo). Ordinate per tipo. Soggetto che non esiste, o natura NULL: nessuna riga. La leggono il guard anagrafiche.fn_guard_indirizzi_obbligatori_soggetto (sulla natura del soggetto), la madre plurale anagrafiche.fn_crea_indirizzi_soggetto (gli obbligatori da copiare) e anagrafiche.fn_indirizzi_obbligatori_mancanti_soggetto_e_ruoli (sulla natura proposta da un cambio). Gemella di anagrafiche.fn_indirizzi_obbligatori_mancanti_ruolo. STABLE, SECURITY INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
