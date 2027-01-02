{% include-markdown "it/dbzero/vendite/manual/fn_listino_versione_alla_data.md" %}
# ⚙️ Funzione `fn_listino_versione_alla_data`

```sql
CREATE FUNCTION fn_listino_versione_alla_data(p_listino_id bigint, p_listino_versione_id bigint, p_data date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_listino_versione_alla_data(p_listino_id bigint, p_listino_versione_id bigint, p_data date)
 RETURNS bigint
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: la versione di listino che da' i prezzi di un documento al giorno
--   p_data: la fissata se c'e', altrimenti quella in vigore quel giorno.
--   NULL senza listino, o senza una versione in vigore quel giorno.
-- ⛔ Non STRICT: la versione fissata NULL e' il caso normale.
BEGIN
    IF p_listino_versione_id IS NOT NULL THEN
        RETURN p_listino_versione_id;
    END IF;

    IF p_listino_id IS NULL THEN
        RETURN NULL;
    END IF;

    RETURN vendite.fn_listino_versione_in_vigore(p_listino_id, p_data);
END;
$function$

COMMENT ON FUNCTION vendite.fn_listino_versione_alla_data(p_listino_id bigint, p_listino_versione_id bigint, p_data date)
IS 'La versione di listino che da'' i prezzi di un documento a un giorno: quella fissata sulla testata se c''e'' (contratto a prezzi bloccati, offerta emessa), anche finita; altrimenti quella in vigore quel giorno (vendite.fn_listino_versione_in_vigore). NULL senza listino o senza una versione in vigore. Sui valori della testata, non sull''id. Lettori: vendite.fn_listino_versione_operativa, vendite.fn_contratto_canone_pezzi, vendite.fn_contratto_kit_componenti, vendite.fn_contratto_prezzo_scarto, vendite.fn_contratti_addebiti_maturati_con_provenienza. STABLE, SECURITY INVOKER, non STRICT.';
```

</div>

---
{% include-markdown "signature-core.md" %}
