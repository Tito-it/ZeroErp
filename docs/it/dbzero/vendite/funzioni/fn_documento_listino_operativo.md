{% include-markdown "it/dbzero/vendite/manual/fn_documento_listino_operativo.md" %}
# ⚙️ Funzione `fn_documento_listino_operativo`

```sql
CREATE FUNCTION fn_documento_listino_operativo(p_documento character varying, p_documento_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_documento_listino_operativo(p_documento character varying, p_documento_id bigint)
 RETURNS TABLE(listino_id bigint, listino_versione_id bigint, tipo_variazione_globale character varying, valore_variazione_globale numeric)
 LANGUAGE plpgsql
 STABLE
AS $function$

-- Scopo: la versione di listino che governa le righe di un
--   contratto o di un'offerta, con la variazione globale.
--   Versione fissata se c'e'; altrimenti quella in vigore oggi, o
--   all'inizio del contratto se deve ancora cominciare;
--   NULL senza listino. La regola e' vendite.fn_listino_versione_operativa
--   (rev 2026-10-07, la stessa che congela all'emissione e all'attivazione).
-- Ritorna: zero righe se il documento non c'e' (o non si vede).
-- ⚠️ p_documento e' il codice della sorgente (CONTRATTO |
--   OFFERTA_COMMERCIALE), ancorato a config.sorgenti.codice_interno
--   (grammatica unica dei tipi di documento, lotto 1). p_documento_id
--   nudo DICHIARATO: un id polimorfo (due testate).
BEGIN
    IF p_documento = 'CONTRATTO' THEN
        RETURN QUERY
        SELECT c.listino_id,
               vendite.fn_listino_versione_operativa(c.listino_id, c.listino_versione_id, c.valido_dal),
               c.tipo_variazione_globale,
               c.valore_variazione_globale
          FROM vendite.contratti c
         WHERE c.id = p_documento_id;

    ELSIF p_documento = 'OFFERTA_COMMERCIALE' THEN
        RETURN QUERY
        SELECT o.listino_id,
               vendite.fn_listino_versione_operativa(o.listino_id, o.listino_versione_id),
               o.tipo_variazione_globale,
               o.valore_variazione_globale
          FROM vendite.offerte_commerciali o
         WHERE o.id = p_documento_id;

    ELSE
        -- Errore di CHIAMANTE, non di dato (stesso codice del
        -- lettore di stato delle testate).
        PERFORM script.fn_log_and_raise_error(
            'vendite',
            'fn_documento_listino_operativo',
            'E_DOC_TIPO_NON_GESTITO',
            jsonb_build_object('documento',    p_documento,
                               'documento_id', p_documento_id),
            NULL::uuid,
            COALESCE(p_documento, '<null>'));
    END IF;

    RETURN;
END;
$function$

COMMENT ON FUNCTION vendite.fn_documento_listino_operativo(p_documento character varying, p_documento_id bigint)
IS 'La versione di listino che governa adesso le righe di un documento di vendita con eccezioni (p_documento = CONTRATTO o OFFERTA_COMMERCIALE, il codice della sorgente in config.sorgenti), da vendite.fn_listino_versione_operativa: listino_versione_id della testata se fissata (contratto a prezzi bloccati, offerta emessa), anche finita; altrimenti quella in vigore oggi, o per un contratto che deve ancora cominciare quella in vigore al suo inizio; NULL senza listino. Serve a comporre il documento e a mostrarne le righe: non e'' la versione di un addebito, che si chiede alla data dell''addebito (vendite.fn_listino_versione_alla_data). Porta anche la variazione globale della testata. Zero righe se il documento non c''e'' o non si vede (INVOKER, testate in RLS). Altro p_documento: E_DOC_TIPO_NON_GESTITO.';
```

</div>

---
{% include-markdown "signature-core.md" %}
