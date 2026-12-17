{% include-markdown "it/dbzero/vendite/manual/fn_cancella_fondo_fattura.md" %}
# ⚙️ Funzione `fn_cancella_fondo_fattura`

```sql
CREATE FUNCTION fn_cancella_fondo_fattura(p_source_id bigint)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_cancella_fondo_fattura(p_source_id bigint)
 RETURNS TABLE(deleted_righe integer, deleted_fondi integer, deleted_source integer)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_utente    config.user_override_azioni.auth_user_id%TYPE;
    v_figlia_id vendite.fatture_fondi_fattura_source.fattura_figlia_id%TYPE;
    v_figlia_riletta vendite.fatture_fondi_fattura_source.fattura_figlia_id%TYPE;
BEGIN
    -- =========================================================
    -- Scopo: il gesto «cancella il fondo» dell'endpoint DELETE
    --   /api/v1/vendite/fondi-fattura/{id}/. Il permesso in prima
    --   riga, poi la primitiva, che fa tutto il resto (perimetro
    --   sull'atto, criterio, tre DELETE).
    -- ⭐ L'azione e' quella che l'endpoint controlla gia'
    --   (governa_fondo_fattura, risposta 3d §4.5): chi arriva dal
    --   backend non riceve un rifiuto nuovo.
    -- ⚠️ Le due GUC che dentro un verbo DEFINER aprirebbero una porta
    --   si spengono all'ingresso: quella delle righe contabili, e
    --   quella del reset del lotto, che col proprietario aprirebbe le
    --   porte dei guard della fattura.
    -- =========================================================
    v_utente := script.fn_utente_di_sessione('vendite.fn_cancella_fondo_fattura');
    PERFORM script.fn_guard_azione(v_utente, 'governa_fondo_fattura');

    PERFORM set_config('zeroerp.allow_contabile_riga_delete_override', '', true);
    PERFORM set_config('zeroerp.maintenance_reset_lotto_draft', '', true);

    -- La figlia si legge prima che l'atto sparisca, e si blocca prima di
    -- lui: e' l'ordine del ricalcolo (la fattura, poi i suoi fondi). Se
    -- l'atto non c'e' o non e' di chi chiede lo dice la primitiva.
    SELECT s.fattura_figlia_id INTO v_figlia_id
      FROM vendite.fatture_fondi_fattura_source s
     WHERE s.id = p_source_id;

    PERFORM 1 FROM vendite.fatture f WHERE f.id = v_figlia_id FOR NO KEY UPDATE;

    -- ⚠️ La prima lettura non ha aspettato nessuno: se un lotto stava assegnando
    --   il fondo, diceva «nessuna figlia». Si blocca l'atto e la si rilegge da
    --   lui. Se e' cambiata si blocca quella vera, qui dopo l'atto: al peggio
    --   PostgreSQL ferma uno dei due gesti, che si ripete.
    SELECT s.fattura_figlia_id INTO v_figlia_riletta
      FROM vendite.fatture_fondi_fattura_source s
     WHERE s.id = p_source_id
       FOR UPDATE;

    IF v_figlia_riletta IS DISTINCT FROM v_figlia_id THEN
        v_figlia_id := v_figlia_riletta;
        PERFORM 1 FROM vendite.fatture f WHERE f.id = v_figlia_id FOR NO KEY UPDATE;
    END IF;

    RETURN QUERY
    SELECT p.deleted_righe, p.deleted_fondi, p.deleted_source
      FROM vendite.fn_applica_cancellazione_fondo_fattura(p_source_id) AS p;

    -- La fattura che lo aveva ricevuto: totali e rate senza quel fondo.
    IF v_figlia_id IS NOT NULL THEN
        PERFORM vendite.fn_riallinea_figlia_fondo(v_figlia_id);
    END IF;
END;
$function$

COMMENT ON FUNCTION vendite.fn_cancella_fondo_fattura(p_source_id bigint)
IS 'Il verbo del gesto «cancella il fondo» (endpoint DELETE /api/v1/vendite/fondi-fattura/{id}/): SECURITY DEFINER, in prima riga script.fn_guard_azione con governa_fondo_fattura, la stessa azione dell''endpoint. Spegne all''ingresso la GUC delle righe contabili e quella del reset del lotto, poi chiama la primitiva vendite.fn_applica_cancellazione_fondo_fattura, che rimette il perimetro sull''atto (fuori: E_FONDO_NON_TROVATO), legge il criterio e fa i tre DELETE, oppure rifiuta dicendo perche''. Alla fine riallinea la fattura che aveva ricevuto il fondo, totali e piano rate (vendite.fn_riallinea_figlia_fondo): se una sua rata ha gia'' un incasso rifiuta con E_SCADENZE_RATE_IMPEGNATE, e il fondo resta. Ritorna quante righe contabili, righe applicate e atti ha tolto.';
```

</div>

---
{% include-markdown "signature-core.md" %}
