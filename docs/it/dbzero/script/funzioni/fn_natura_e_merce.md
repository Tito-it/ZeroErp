{% include-markdown "it/dbzero/script/manual/fn_natura_e_merce.md" %}
# ⚙️ Funzione `fn_natura_e_merce`

```sql
CREATE FUNCTION fn_natura_e_merce(p_natura_vendita_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_natura_e_merce(p_natura_vendita_id bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE PARALLEL SAFE
BEGIN ATOMIC
 SELECT ((nv.destinazione_tipo)::text = 'ORDINE_VENDITA'::text)
    FROM config.nature_vendita nv
   WHERE (nv.id = fn_natura_e_merce.p_natura_vendita_id);
END

COMMENT ON FUNCTION script.fn_natura_e_merce(p_natura_vendita_id bigint)
IS 'Building block: la natura di vendita e'' merce, cioe'' va all''ordine (config.nature_vendita.destinazione_tipo = ''ORDINE_VENDITA'')? NULL se la natura e'' NULL o non esiste: decide il chiamante. Si chiede sulla natura scritta sulla riga, non su quella dell''articolo di oggi. Su ordine e bolla «non merce» vuol dire onere: l''ammissione (script.fn_check_articolo_riga_su_contesto) lascia entrare solo merce e articoli-onere. ⚠️ Se ne entrasse un altro servizio, chi filtra con questa funzione va rivisto. Sede unica del predicato per l''ammissione, i guard dell''onere, le check di ordine, bolla e reso e i lettori delle quantita''. BEGIN ATOMIC, STABLE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
