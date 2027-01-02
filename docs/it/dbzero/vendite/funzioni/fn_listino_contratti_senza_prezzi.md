{% include-markdown "it/dbzero/vendite/manual/fn_listino_contratti_senza_prezzi.md" %}
# ⚙️ Funzione `fn_listino_contratti_senza_prezzi`

```sql
CREATE FUNCTION fn_listino_contratti_senza_prezzi(p_versione_id bigint, p_valido_al date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_listino_contratti_senza_prezzi(p_versione_id bigint, p_valido_al date)
 RETURNS TABLE(contratti integer, dal date)
 LANGUAGE sql
 STABLE ROWS 1
BEGIN ATOMIC
 SELECT (count(*))::integer AS count,
     min(x.giorno) AS min
    FROM (((vendite.listini_versioni lv
      JOIN vendite.contratti c ON (((c.listino_id = lv.listino_id) AND (NOT c.listino_versione_bloccata))))
      JOIN config.stati_doc_contratti sc ON (((sc.id = c.stato_doc_contratto_id) AND sc.emissione)))
      CROSS JOIN LATERAL ( SELECT GREATEST((fn_listino_contratti_senza_prezzi.p_valido_al + 1), c.valido_dal) AS giorno) x)
   WHERE ((lv.id = fn_listino_contratti_senza_prezzi.p_versione_id) AND (fn_listino_contratti_senza_prezzi.p_valido_al IS NOT NULL) AND ((c.valido_al IS NULL) OR (c.valido_al >= x.giorno)) AND (NOT (EXISTS ( SELECT 1
            FROM (vendite.listini_versioni succ
              JOIN config.stati_doc_listino_versioni ss ON (((ss.id = succ.stato_doc_listino_versione_id) AND (NOT ss.iniziale))))
           WHERE ((succ.listino_id = lv.listino_id) AND (succ.attivo IS TRUE) AND (succ.valido_dal > lv.valido_dal) AND (succ.validita @> x.giorno))))));
END

COMMENT ON FUNCTION vendite.fn_listino_contratti_senza_prezzi(p_versione_id bigint, p_valido_al date)
IS 'Quanti contratti restano senza prezzi se la versione di listino finisce il giorno p_valido_al, e il primo giorno in cui succede: per avvisare prima di «Chiudi» e prima di attivare una bozza che ha una fine. Sempre una riga: 0 e NULL se non ne resta nessuno, o se p_valido_al e'' NULL (nessuna fine). Conta i contratti nello stato di emissione (config.stati_doc_contratti.emissione) che seguono quel listino e durano oltre la fine; non quelli a prezzi bloccati, che tengono la loro versione. Un contratto e'' coperto se al giorno dopo la fine, o al suo inizio se viene dopo, vale un''altra versione attivata che comincia dopo questa; una bozza non conta, perche'' non da'' prezzi. Dice il primo vuoto, non quelli dopo. Conta cio'' che chi chiede vede: SECURITY INVOKER, la sicurezza per riga dei contratti si applica. Non vieta e non scrive. STABLE, BEGIN ATOMIC.';
```

</div>

---
{% include-markdown "signature-core.md" %}
