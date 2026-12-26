{% include-markdown "it/dbzero/vendite/manual/fn_assign_numero_fattura.md" %}
# ⚙️ Funzione `fn_assign_numero_fattura`

```sql
CREATE FUNCTION fn_assign_numero_fattura(p_fattura_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_assign_numero_fattura(p_fattura_id bigint)
 RETURNS TABLE(registro_id bigint, anno smallint, serie character varying, numero bigint)
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_registro_id vendite.fatture.registro_id%TYPE;
    v_data        vendite.fatture.data%TYPE;
    v_serie       vendite.fatture.serie%TYPE;
    -- ⭐ rev 2026-08-26: la competenza del DOCUMENTO, che il
    --    cancello usa per il limite di emissione.
    v_competenza  vendite.fatture.competenza_mese%TYPE;
    v_anno        vendite.fatture.anno%TYPE;
    v_numero      vendite.fatture.numero%TYPE;
    v_motivi      TEXT[] := ARRAY[]::TEXT[];
    -- i valori letti dalle condizioni, per il contesto dell'errore
    v_dettaglio   jsonb;
    -- le fatture del cliente da risolvere: l'elenco per la frase e i bersagli
    v_da_risolvere text;
    v_bersagli     jsonb;
BEGIN
    -- ⭐ rev 2026-08-25 (cantiere numerazione-data-documento):
    --    1) si passa p_fattura_id a fn_get_next_progressivo, che
    --       ne ha bisogno per il BERSAGLIO del cancello;
    --    2) `mese` esce dal RETURNS TABLE, e con lui reset_policy.
    -- ⭐ rev 2026-08-26 (cantiere limite-emissione, DB-14):
    --    si legge f.competenza_mese e la si passa al cancello, che
    --    la usa per il LIMITE DI EMISSIONE. Costa una colonna in
    --    una SELECT che c'e' gia'.

    -- Guard: parametro obbligatorio.
    -- ⭐ rev 2026-08-26: era E_PARAMETRO_INVALIDO con dentro
    --    `p_fattura_id obbligatorio e > 0` — un nome di variabile
    --    PL/pgSQL nella frase che legge una persona.
    IF p_fattura_id IS NULL OR p_fattura_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'vendite.fn_assign_numero_fattura',
            'E_VENDITE_CHIAMATA_NON_VALIDA',
            jsonb_build_object(
                'detail', 'fattura_id obbligatorio e maggiore di zero',
                'p_fattura_id', p_fattura_id),
            NULL::uuid,
            'vendite.fn_assign_numero_fattura',
            'p_fattura_id (obbligatorio, maggiore di zero)');
    END IF;

    -- Recupera dati fattura + registro con lock (solo la riga fattura, alias f)
    -- ⛔ Il JOIN sul registro RESTA: porta serie_default, cioe' il
    --    punto in cui la SERIE di un documento si risolve davvero.
    --    E' la stessa risoluzione che usano
    --    fn_get_pavimento_sequenza e il backfill di ultima_data:
    --    se una delle tre diverge, cerca una riga di contatore che
    --    non esiste e risponde «nessun vincolo».
    -- ⭐ rev 2026-08-26: `competenza_mese` entra QUI, non in una
    --    query sua. E la RLS lavora nel verso giusto: se questa
    --    riga non e' visibile non si numera affatto.
    SELECT f.registro_id,
           f.data,
           COALESCE(f.serie, r.serie_default, ''),
           f.competenza_mese
      INTO v_registro_id, v_data, v_serie, v_competenza
      FROM vendite.fatture f
      JOIN vendite.registri_fatturazione r ON r.id = f.registro_id
     WHERE f.id = p_fattura_id
       FOR UPDATE OF f;

    IF v_registro_id IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_assign_numero_fattura', 'E_VALORE_MANCANTE',
            jsonb_build_object('fattura_id', p_fattura_id),
            NULL::uuid, concat('fattura_id ', p_fattura_id)
        );
    END IF;

    -- ----------------------------------------------------
    -- Guard D3: un documento senza righe non si numera.
    -- ⚠️ RETTIFICA 2026-08-02: la motivazione originale diceva
    --    «nextval non fa rollback». Non e' vero qui —
    --    fn_get_next_progressivo e' table-based e transazionale.
    --    Il guard resta PRIMA, ma perche' non si scrive prima di
    --    aver validato e per non entrare in contesa sull'advisory
    --    lock del registro con un documento gia' rotto.
    -- brief-fix-importi-riga-fattura-zero §4.5.
    -- ----------------------------------------------------
    PERFORM 1
       FROM vendite.fatture_righe r
      WHERE r.fattura_id = p_fattura_id
      LIMIT 1;
    IF NOT FOUND THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_assign_numero_fattura', 'E_FATTURA_SENZA_RIGHE',
            jsonb_build_object('fattura_id', p_fattura_id,
                               'registro_id', v_registro_id,
                               -- ⭐ Il bersaglio: questa funzione gira DENTRO il
                               --    giro di lotto, su molte fatture. La frase
                               --    dice quale ha rifiutato, il bersaglio la fa
                               --    aprire. La fattura e' gia' stata letta.
                               'bersaglio', jsonb_build_array(
                                   jsonb_build_object('tipo', 'FATTURA',
                                                      'id', p_fattura_id::text))),
            NULL::uuid, p_fattura_id::text
        );
    END IF;

    -- ----------------------------------------------------
    -- Guard D-K (Fase 4b): coerenza del documento, sempre
    -- PRIMA di consumare il progressivo.
    -- Si guarda il RISULTATO, non chi avrebbe dovuto scriverlo:
    -- cosi' il presidio copre anche il caso piu' probabile, cioe'
    -- un task dello step EMESSA che non ha girato affatto.
    -- Da qui in poi sappiamo gia' che le righe esistono.
    -- ----------------------------------------------------
    -- Le condizioni stanno in una sede sola, la stessa della chiusura
    -- di una correzione.
    SELECT i.motivi, i.dettaglio
      INTO v_motivi, v_dettaglio
      FROM vendite.fn_fattura_incoerenze(p_fattura_id) AS i;

    -- Un errore solo, con TUTTI i motivi: chi lo riceve vede in una
    -- volta cosa manca al documento invece di scoprirlo un giro
    -- alla volta.
    IF array_length(v_motivi, 1) > 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_assign_numero_fattura', 'E_FATTURA_NON_NUMERABILE_INCOERENTE',
            jsonb_build_object(
                'fattura_id',  p_fattura_id,
                'registro_id', v_registro_id,
                'motivi',      to_jsonb(v_motivi)) || v_dettaglio,
            NULL::uuid,
            p_fattura_id::text,
            array_to_string(v_motivi, '; ')
        );
    END IF;

    -- ----------------------------------------------------
    -- Il cliente ha un'altra fattura da risolvere: scartata dallo SDI, o in
    -- correzione. Finche' lo e', una successiva non prende il numero.
    -- ⭐ La fila della sequenza si prende PRIMA di leggere: e' la stessa
    --   dell'apertura di una correzione, e senza le due si leggerebbero a
    --   vicenda com'erano. Il progressivo la riprende qui sotto, ed e' sua.
    -- ----------------------------------------------------
    PERFORM vendite.fn_blocca_sequenza_progressivo(v_registro_id, v_serie);

    SELECT string_agg(d.numero || ' (' || d.motivo || ')', ', ' ORDER BY d.numero, d.fattura_id),
           jsonb_agg(jsonb_build_object('tipo', 'FATTURA', 'id', d.fattura_id::text)
                     ORDER BY d.numero, d.fattura_id)
      INTO v_da_risolvere, v_bersagli
      FROM vendite.fn_fatture_cliente_da_risolvere(p_fattura_id) AS d;

    IF v_da_risolvere IS NOT NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', 'fn_assign_numero_fattura', 'E_FATTURA_CLIENTE_DA_RISOLVERE',
            jsonb_build_object(
                'fattura_id',   p_fattura_id,
                'registro_id',  v_registro_id,
                'da_risolvere', v_da_risolvere,
                'bersaglio',    jsonb_build_array(
                    jsonb_build_object('tipo', 'FATTURA', 'id', p_fattura_id::text)) || v_bersagli),
            NULL::uuid,
            v_da_risolvere);
    END IF;

    -- Non c'e' piu' niente da risolvere: l'avviso nato con la bozza si ritira qui,
    -- perche' il passo di bozza non rigira e resterebbe acceso sulla fattura numerata.
    UPDATE vendite.fatture_log fl
       SET disabilitato = TRUE
     WHERE fl.fattura_id = p_fattura_id
       AND fl.disabilitato IS FALSE
       AND fl.meta ->> 'error_code' = 'W_FATTURA_CLIENTE_DA_RISOLVERE';

    -- Calcolo progressivo
    -- ⭐ rev 2026-08-25: si passa p_fattura_id, che serve SOLO al
    --    bersaglio del cancello. Senza, dentro un giro di lotto
    --    l'errore direbbe da quale data ripartire ma non su quale
    --    documento e' successo.
    -- ⭐ rev 2026-08-26: si passa anche la COMPETENZA, che serve al
    --    limite di emissione. NULL e' ammesso e significa «non la
    --    so»: il cancello ripiega sul mese della data.
    v_anno := vendite.fn_get_anno_registro(v_data);
    v_numero := vendite.fn_get_next_progressivo(
                    v_registro_id, v_data, v_competenza, v_serie, p_fattura_id);

    -- Aggiorna testata fattura
    UPDATE vendite.fatture
       SET anno = v_anno,
           serie = NULLIF(v_serie, ''),
           numero = v_numero,
           data_update = now(),
           user_update = current_user
     WHERE id = p_fattura_id;

    RETURN QUERY SELECT v_registro_id, v_anno, NULLIF(v_serie, '')::VARCHAR, v_numero;
END;
$function$

COMMENT ON FUNCTION vendite.fn_assign_numero_fattura(p_fattura_id bigint)
IS 'Assegna anno, serie e numero a una fattura, dopo aver verificato che il documento meriti un numero. La verifica precede sempre il consumo del progressivo: un numero fiscale valido su un documento invalido si ripara solo con una nota di variazione. Senza righe: E_FATTURA_SENZA_RIGHE. Poi otto condizioni, tutte lette prima di rispondere, e un errore solo coi motivi trovati (E_FATTURA_NON_NUMERABILE_INCOERENTE): 1) i totali sono calcolati; 2) c''e'' il riepilogo IVA; 3) con un totale a pagare diverso da zero c''e'' il piano rate, e la somma delle rate e'' il totale, col segno; 4) con un totale a pagare zero non ci sono rate; 5) i riepiloghi IVA quadrano coi totali di testata; 6) il totale a pagare e'' la somma di totale documento, fondi e arrotondamenti; 7) natura NOTA_CREDITO se e solo se il totale del DOCUMENTO e'' negativo o zero; 8) per ogni codice IVA il riepilogo (imponibile piu'' arrotondamento) e'' la somma degli imponibili delle righe: una riga cambiata dopo il ricalcolo non si numera. Le condizioni stanno in vendite.fn_fattura_incoerenze. La settima non guarda il totale a pagare: un credito riportato piu'' grande della fattura lo porta sotto zero, e il documento resta una fattura. Lo zero e'' ammesso da entrambe le parti. Poi il cliente: con un''altra sua fattura scartata dallo SDI o in correzione (vendite.fn_fatture_cliente_da_risolvere) il numero non si da'', E_FATTURA_CLIENTE_DA_RISOLVERE; la lettura e'' dentro la fila della sequenza, la stessa che prende l''apertura di una correzione; se non c''e'' niente da risolvere, l''avviso W_FATTURA_CLIENTE_DA_RISOLVERE della bozza si ritira. Il progressivo lo da'' vendite.fn_get_next_progressivo, che riceve anche la competenza del documento per il limite di emissione (NULL: ripiega sul mese della data) e la fattura per il bersaglio dei suoi errori. La serie si risolve come COALESCE(fattura, serie_default del registro, ''''), la stessa risoluzione di vendite.fn_get_pavimento_sequenza. Parametro assente o non positivo: E_VENDITE_CHIAMATA_NON_VALIDA.';
```

</div>

---
{% include-markdown "signature-core.md" %}
