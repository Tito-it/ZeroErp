{% include-markdown "it/dbzero/vendite/manual/fn_listino_versione_operativa.md" %}
# ⚙️ Funzione `fn_listino_versione_operativa`

```sql
CREATE FUNCTION fn_listino_versione_operativa(p_listino_id bigint, p_listino_versione_id bigint, p_decorrenza date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_listino_versione_operativa(p_listino_id bigint, p_listino_versione_id bigint, p_decorrenza date DEFAULT NULL::date)
 RETURNS bigint
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: la versione di listino su cui si lavora a un documento adesso, dai
--   VALORI della sua testata: quella che gli da' i prezzi
--   (vendite.fn_listino_versione_alla_data) oggi, o all'inizio del
--   documento se deve ancora cominciare.
-- ⭐ Sui valori e non sull'id: la chiamano anche i guard BEFORE ROW di
--   emissione e attivazione, che hanno in mano NEW. Una funzione per id
--   leggerebbe la riga di prima.
BEGIN
    -- greatest ignora il NULL: senza decorrenza, oggi.
    RETURN vendite.fn_listino_versione_alla_data(
        p_listino_id, p_listino_versione_id,
        greatest(script.fn_data_operativa(), p_decorrenza));
END;
$function$

COMMENT ON FUNCTION vendite.fn_listino_versione_operativa(p_listino_id bigint, p_listino_versione_id bigint, p_decorrenza date)
IS 'La versione di listino su cui si lavora a un documento adesso (righe, pulsanti, congelamento): vendite.fn_listino_versione_alla_data alla piu'' tarda fra oggi e p_decorrenza, cioe'' la fissata se c''e'', altrimenti quella in vigore quel giorno; NULL senza listino o senza versione. p_decorrenza e'' l''inizio del contratto (valido_dal); l''offerta non la passa e vale oggi. Non e'' la versione di un addebito: quella si chiede alla data dell''addebito. Sui valori e non sull''id: la chiamano anche i guard BEFORE ROW. Lettori: vendite.fn_documento_listino_operativo, script.fn_check_listino_congelabile, vendite.trgfn_offerte_commerciali_guard_transizione, vendite.trgfn_contratti_freeze_listino_versione. STABLE, SECURITY INVOKER, non STRICT.';
```

</div>

---
{% include-markdown "signature-core.md" %}
