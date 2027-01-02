{% include-markdown "it/dbzero/vendite/manual/fn_listino_versione_stato_visibile.md" %}
# ⚙️ Funzione `fn_listino_versione_stato_visibile`

```sql
CREATE FUNCTION fn_listino_versione_stato_visibile(p_stato_id bigint, p_valido_dal date, p_valido_al date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_listino_versione_stato_visibile(p_stato_id bigint, p_valido_dal date, p_valido_al date)
 RETURNS TABLE(codice text, descrizione text, ordine integer)
 LANGUAGE sql
 STABLE ROWS 1
BEGIN ATOMIC
 SELECT v.codice,
     v.descrizione,
     v.ordine
    FROM (( SELECT
                 CASE
                     WHEN ( SELECT s.iniziale
                        FROM config.stati_doc_listino_versioni s
                       WHERE (s.id = fn_listino_versione_stato_visibile.p_stato_id)) THEN 1
                     WHEN script.fn_validita_finita(fn_listino_versione_stato_visibile.p_valido_al) THEN 4
                     WHEN (fn_listino_versione_stato_visibile.p_valido_dal > script.fn_data_operativa()) THEN 2
                     ELSE 3
                 END AS ordine) q
      JOIN ( VALUES ('IN_BOZZA'::text,'in bozza'::text,1), ('FUTURA'::text,'futura'::text,2), ('IN_VIGORE'::text,'in vigore'::text,3), ('FINITA'::text,'finita'::text,4)) v(codice, descrizione, ordine) ON ((v.ordine = q.ordine)));
END

COMMENT ON FUNCTION vendite.fn_listino_versione_stato_visibile(p_stato_id bigint, p_valido_dal date, p_valido_al date)
IS 'Lo stato di una versione di listino come lo vede l''operatore, dai valori della riga (stato, inizio, fine). Una riga sempre: codice, descrizione e ordine. IN_BOZZA (1): lo stato iniziale del vocabolario config.stati_doc_listino_versioni, qualunque siano le date; fuori dalla bozza decidono le date, alla data operativa: FINITA (4, script.fn_validita_finita della fine), FUTURA (2, comincia dopo oggi), IN_VIGORE (3, il resto). ordine serve a ordinare una lista, descrizione a comporre un messaggio; la traduzione a video parte dal codice. Non legge attivo: fuori dalla bozza attivo non si cambia e una bozza spenta non si attiva, quindi una versione spenta e'' in bozza. Si chiama in CROSS JOIN LATERAL sulle righe di vendite.listini_versioni. SECURITY INVOKER, STABLE, ROWS 1, BEGIN ATOMIC.';
```

</div>

---
{% include-markdown "signature-core.md" %}
