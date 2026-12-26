{% include-markdown "it/dbzero/script/manual/fn_check_fatture_recupero_avvisi.md" %}
# ⚙️ Funzione `fn_check_fatture_recupero_avvisi`

```sql
CREATE FUNCTION fn_check_fatture_recupero_avvisi(p_fatture_ids bigint[])
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_fatture_recupero_avvisi(p_fatture_ids bigint[])
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: dire che cosa l'operatore deve SAPERE prima di recuperare
--   queste fatture. Funzione PURA: nessun raise di dominio, nessuna
--   scrittura. Un avviso non ferma: chi ferma e'
--   script.fn_check_fatture_recuperabili.
-- Ritorna: [] oppure un array di {avviso, avviso_key, dettaglio,
--   valori}, piu' `fatture` (gli id) per il PDF e `titoli` per il
--   plafond.
DECLARE
    v_avvisi   jsonb := '[]'::jsonb;
    -- Il gruppo ripulito: senza NULL e senza doppioni.
    v_ids      vendite.fatture.id%TYPE[];
    -- ⚠️ `integer` esplicito: e' un conteggio, non il valore di una colonna.
    v_quanti   integer;
    -- Tipo esplicito: gli id o i dettagli dell'avviso, composti qui.
    v_dettagli jsonb;
BEGIN
    SELECT array_agg(DISTINCT u.id)
      INTO v_ids
      FROM unnest(p_fatture_ids) AS u(id)
     WHERE u.id IS NOT NULL;

    IF v_ids IS NULL THEN
        RETURN v_avvisi;
    END IF;

    -- AVVISO 1 — il PDF e' gia' uscito dal sistema.
    -- Lo dicono gli eventi del documento generato: scaricato, o
    -- spedito per mail con esito buono.
    SELECT count(*), jsonb_agg(x.fattura_id ORDER BY x.fattura_id)
      INTO v_quanti, v_dettagli
      FROM (SELECT DISTINCT dg.sorgente_id AS fattura_id
              FROM documenti.documenti_generati dg
             WHERE dg.sorgente_id = ANY (v_ids)
               AND dg.sorgente_tipo_id = (SELECT so.id
                                            FROM config.sorgenti so
                                           WHERE so.codice_interno = 'FATTURA')
               AND EXISTS (SELECT 1
                             FROM documenti.documenti_generati_eventi e
                            WHERE e.documento_generato_id = dg.id
                              AND e.evento_tipo IN ('SCARICATO', 'INVIATO_EMAIL')
                              AND e.esito <> 'KO')) x;

    IF v_quanti > 0 THEN
        v_avvisi := v_avvisi || jsonb_build_object(
            'avviso',     'PDF_USCITO',
            'avviso_key', 'vendite.fatture.recupero_avviso.pdf_uscito',
            'dettaglio',  v_quanti,
            'valori',     jsonb_build_array(v_quanti::text),
            'fatture',    v_dettagli);
    END IF;

    -- AVVISO 2 — un titolo di plafond resterebbe sopra il tetto.
    -- ⭐ L'utilizzato e' la somma dei movimenti: tolti quelli delle
    --   fatture del gruppo, resta l'utilizzato di dopo. Un consumo
    --   tolto lo abbassa, una restituzione tolta lo alza.
    -- ⚠️ Un titolo senza tetto (plafond NULL) non ha un «sopra».
    SELECT count(*),
           jsonb_agg(jsonb_build_object(
                         'titolo_iva_id',   x.id,
                         'plafond',         x.plafond,
                         'utilizzato',      x.imponibile_utilizzato,
                         'utilizzato_dopo', x.utilizzato_dopo)
                     ORDER BY x.id)
      INTO v_quanti, v_dettagli
      FROM (SELECT t.id, t.plafond, t.imponibile_utilizzato,
                   t.imponibile_utilizzato - sum(m.imponibile) AS utilizzato_dopo
              FROM anagrafiche.soggetti_titoli_iva_movimenti m
              JOIN anagrafiche.soggetti_titoli_iva t ON t.id = m.titolo_iva_id
             WHERE m.fattura_id = ANY (v_ids)
             GROUP BY t.id, t.plafond, t.imponibile_utilizzato) x
     WHERE x.plafond IS NOT NULL
       AND x.utilizzato_dopo > x.plafond;

    IF v_quanti > 0 THEN
        v_avvisi := v_avvisi || jsonb_build_object(
            'avviso',     'PLAFOND_SOPRA_IL_TETTO',
            'avviso_key', 'vendite.fatture.recupero_avviso.plafond_sopra_il_tetto',
            'dettaglio',  v_quanti,
            'valori',     jsonb_build_array(v_quanti::text),
            'titoli',     v_dettagli);
    END IF;

    RETURN v_avvisi;
END;
$function$

COMMENT ON FUNCTION script.fn_check_fatture_recupero_avvisi(p_fatture_ids bigint[])
IS 'Funzione pura: gli avvisi del recupero di un gruppo di fatture, cioe'' cio'' che l''operatore deve sapere prima di confermare e che non ferma la procedura. Ritorna [] oppure un array di {avviso, avviso_key, dettaglio, valori}. Due avvisi: PDF_USCITO, il documento generato di una fattura e'' gia'' uscito dal sistema, perche'' ha un evento SCARICATO o INVIATO_EMAIL con esito diverso da KO in documenti.documenti_generati_eventi (chiave fatture: gli id); PLAFOND_SOPRA_IL_TETTO, un titolo IVA resterebbe sopra il suo plafond una volta tolti i movimenti delle fatture del gruppo, che il recupero cancella tutti, consumi e restituzioni (chiave titoli: titolo, plafond, utilizzato di oggi e di dopo). Un titolo senza plafond non da'' avviso. Non ha codici d''errore: un avviso non si solleva. I motivi che fermano sono di script.fn_check_fatture_recuperabili. Array nullo, vuoto o di soli NULL: []. SECURITY INVOKER: legge sotto la RLS di chi chiama.';
```

</div>

---
{% include-markdown "signature-core.md" %}
