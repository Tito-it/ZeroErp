{% include-markdown "it/dbzero/vendite/manual/fn_get_documento_progressivo.md" %}
# ⚙️ Funzione `fn_get_documento_progressivo`

```sql
CREATE FUNCTION fn_get_documento_progressivo(p_sorgente_codice_interno character varying, p_documento_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_get_documento_progressivo(p_sorgente_codice_interno character varying, p_documento_id bigint)
 RETURNS TABLE(anno smallint, serie character varying, progressivo bigint)
 LANGUAGE sql
 STABLE ROWS 1
BEGIN ATOMIC
 SELECT o.anno,
     o.serie,
     o.progressivo
    FROM vendite.ordini o
   WHERE (((fn_get_documento_progressivo.p_sorgente_codice_interno)::text = 'ORDINE_VENDITA'::text) AND (o.id = fn_get_documento_progressivo.p_documento_id))
 UNION ALL
  SELECT d.anno,
     d.serie,
     d.progressivo
    FROM vendite.ddt d
   WHERE (((fn_get_documento_progressivo.p_sorgente_codice_interno)::text = 'DDT_VENDITA'::text) AND (d.id = fn_get_documento_progressivo.p_documento_id))
 UNION ALL
  SELECT r.anno,
     NULL::character varying AS "varchar",
     r.progressivo
    FROM vendite.resi r
   WHERE (((fn_get_documento_progressivo.p_sorgente_codice_interno)::text = 'RESO_VENDITA'::text) AND (r.id = fn_get_documento_progressivo.p_documento_id))
 UNION ALL
  SELECT c.anno,
     NULL::character varying AS "varchar",
     c.progressivo
    FROM vendite.commesse c
   WHERE (((fn_get_documento_progressivo.p_sorgente_codice_interno)::text = 'COMMESSA'::text) AND (c.id = fn_get_documento_progressivo.p_documento_id))
 UNION ALL
  SELECT f.anno,
     f.serie,
     f.numero
    FROM vendite.fatture f
   WHERE (((fn_get_documento_progressivo.p_sorgente_codice_interno)::text = 'FATTURA'::text) AND (f.id = fn_get_documento_progressivo.p_documento_id))
 LIMIT 1;
END

COMMENT ON FUNCTION vendite.fn_get_documento_progressivo(p_sorgente_codice_interno character varying, p_documento_id bigint)
IS 'Anno, serie e progressivo di un documento d''origine, dal codice della sua sorgente e dal suo id: cio'' che ne da'' l''ordine, dove la stringa del numero non lo da''. Copre le famiglie numerate su un registro che hanno una pagina (ordine, bolla, reso, commessa, fattura); la fattura ha il progressivo nel suo numero. Zero righe per un tipo senza registro (preventivo, offerta, contratto, consumo), per un documento che non c''e'' o che chi chiede non vede: si chiama in LEFT JOIN LATERAL. Una riga coi valori vuoti se il numero del documento non viene dal registro. STABLE, SECURITY INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
