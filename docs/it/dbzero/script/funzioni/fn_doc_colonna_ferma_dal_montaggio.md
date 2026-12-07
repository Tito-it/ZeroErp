{% include-markdown "it/dbzero/script/manual/fn_doc_colonna_ferma_dal_montaggio.md" %}
# ⚙️ Funzione `fn_doc_colonna_ferma_dal_montaggio`

```sql
CREATE FUNCTION fn_doc_colonna_ferma_dal_montaggio(p_tabella regclass, p_colonna name, p_stato text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_doc_colonna_ferma_dal_montaggio(p_tabella regclass, p_colonna name, p_stato text)
 RETURNS boolean
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT (EXISTS ( SELECT 1
            FROM script.fn_doc_lock_montaggi(fn_doc_colonna_ferma_dal_montaggio.p_tabella) m(trigger_nome, regola)
           WHERE (script.fn_doc_lock_colonna_bloccata(m.regola, fn_doc_colonna_ferma_dal_montaggio.p_stato, ARRAY[(fn_doc_colonna_ferma_dal_montaggio.p_colonna)::text]) IS NOT NULL))) AS "exists";
END

COMMENT ON FUNCTION script.fn_doc_colonna_ferma_dal_montaggio(p_tabella regclass, p_colonna name, p_stato text)
IS 'Building block: con il documento in p_stato (codice_interno; per un nipote a livello RIGA lo stato della testata), un montaggio «si tocca solo in bozza» di p_tabella ferma p_colonna? true se uno dei montaggi (script.fn_doc_lock_montaggi) la ferma in quello stato, con la decisione del trigger (script.fn_doc_lock_colonna_bloccata); false altrimenti, e una tabella senza montaggi risponde false. Non guarda il lucchetto di colonna (dbops.fn_lucchetto_colonne): risponde per lo stato, uguale per ogni riga; chi chiede se una colonna si cambia su una riga chiede anche quello. La chiama script.fn_check_ordine_data_consegna_confermata (il lucchetto lo chiede da se'', per origine).';
```

</div>

---
{% include-markdown "signature-core.md" %}
