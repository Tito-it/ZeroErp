{% include-markdown "it/dbzero/script/manual/fn_id_fiscale_univoco_cf_piva.md" %}
# ⚙️ Funzione `fn_id_fiscale_univoco_cf_piva`

```sql
CREATE FUNCTION fn_id_fiscale_univoco_cf_piva(p_codice_fiscale text, p_partita_iva text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_id_fiscale_univoco_cf_piva(p_codice_fiscale text, p_partita_iva text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
BEGIN ATOMIC
 SELECT
         CASE
             WHEN ((p_codice_fiscale IS NOT NULL) AND (p_partita_iva IS NOT NULL) AND (p_codice_fiscale <> p_partita_iva)) THEN ((p_codice_fiscale || ' '::text) || p_partita_iva)
             ELSE COALESCE(p_codice_fiscale, p_partita_iva)
         END AS "coalesce";
END

COMMENT ON FUNCTION script.fn_id_fiscale_univoco_cf_piva(p_codice_fiscale text, p_partita_iva text)
IS 'La chiave fiscale del soggetto, che con lo stato fa l''indice unico uq_soggetto_idstato_id_fiscale_univoco: codice fiscale e partita IVA uniti da uno spazio, se ci sono tutti e due e sono diversi; altrimenti quello che c''e''. Il privato (CF) e la sua ditta individuale (CF P.IVA) hanno chiavi diverse: sono due soggetti. Compone e non normalizza: i valori entrano nella forma del soggetto. La usano la colonna generata anagrafiche.soggetti.id_fiscale_univoco_cf_piva e la conferma dell''iscrizione, che cerca il soggetto con la stessa chiave. IMMUTABLE: lo pretende la colonna generata.';
```

</div>

---
{% include-markdown "signature-core.md" %}
