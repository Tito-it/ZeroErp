{% include-markdown "it/dbzero/anagrafiche/manual/fn_tipo_indirizzo_obbligatorio_per_natura.md" %}
# ⚙️ Funzione `fn_tipo_indirizzo_obbligatorio_per_natura`

```sql
CREATE FUNCTION fn_tipo_indirizzo_obbligatorio_per_natura(p_tipo_soggetto_dettaglio_id bigint, p_tipo_indirizzo_id integer, p_oggi date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_tipo_indirizzo_obbligatorio_per_natura(p_tipo_soggetto_dettaglio_id bigint, p_tipo_indirizzo_id integer, p_oggi date)
 RETURNS boolean
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT (EXISTS ( SELECT 1
            FROM anagrafiche.fn_indirizzi_obbligatori_natura(fn_tipo_indirizzo_obbligatorio_per_natura.p_tipo_soggetto_dettaglio_id, fn_tipo_indirizzo_obbligatorio_per_natura.p_oggi) o(tipo_indirizzo_id, ripiego_tipo_indirizzo_id)
           WHERE (o.tipo_indirizzo_id = fn_tipo_indirizzo_obbligatorio_per_natura.p_tipo_indirizzo_id))) AS "exists";
END

COMMENT ON FUNCTION anagrafiche.fn_tipo_indirizzo_obbligatorio_per_natura(p_tipo_soggetto_dettaglio_id bigint, p_tipo_indirizzo_id integer, p_oggi date)
IS 'Vero se il tipo di indirizzo e'' obbligatorio per la natura, il giorno dato: e'' uno dei tipi che il requisito della natura chiede (anagrafiche.fn_indirizzi_obbligatori_natura: la riga della natura col flag obbligatorio, attiva e valida). Natura NULL: falso. Il ripiego della riga non conta qui: sta nel requisito. Lo leggono la madre plurale anagrafiche.fn_crea_indirizzi_soggetto, i picker anagrafiche.fn_tipi_indirizzo_proponibili_natura e _soggetto, i builder dbops.fn_pgtap_crea_soggetto_pf e _pg e anagrafiche.fn_provisiona_dati_di_sviluppo. Gemella di anagrafiche.fn_tipo_indirizzo_obbligatorio_per_ruolo. STABLE, SECURITY INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
