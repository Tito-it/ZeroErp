{% include-markdown "it/dbzero/vendite/manual/fn_listino_versione_ferma.md" %}
# ⚙️ Funzione `fn_listino_versione_ferma`

```sql
CREATE FUNCTION fn_listino_versione_ferma(p_versione_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_listino_versione_ferma(p_versione_id bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT (EXISTS ( SELECT 1
            FROM ((vendite.listini_versioni lv
              JOIN vendite.listini_versioni succ ON (((succ.listino_id = lv.listino_id) AND (succ.valido_dal > lv.valido_dal) AND (succ.attivo IS TRUE))))
              JOIN config.stati_doc_listino_versioni s ON (((s.id = succ.stato_doc_listino_versione_id) AND (NOT s.iniziale))))
           WHERE ((lv.id = fn_listino_versione_ferma.p_versione_id) AND script.fn_validita_finita(lv.valido_al)))) AS "exists";
END

COMMENT ON FUNCTION vendite.fn_listino_versione_ferma(p_versione_id bigint)
IS 'La versione di listino e'' FERMA: e'' finita (script.fn_validita_finita della sua fine) e lo stesso listino ha una versione successiva, cioe'' attiva, fuori dalla bozza (non nello stato iniziale del vocabolario config.stati_doc_listino_versioni) e con una decorrenza dopo la sua. Di una ferma non si cambia niente, nemmeno la fine. Una versione finita che e'' l''ultima del listino non e'' ferma: la sua fine si puo'' spostare. Una bozza dopo non conta, una futura si''. Falso anche se la versione non si legge. Non guarda lo stato della versione stessa: chi chiama ha gia'' lasciato passare la bozza. Lettori: script.fn_check_versione_listino_chiudibile e vendite.trgfn_listini_versioni_guard_per_stato. SECURITY INVOKER, STABLE, BEGIN ATOMIC.';
```

</div>

---
{% include-markdown "signature-core.md" %}
