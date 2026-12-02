{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_soggetti_titoli_iva_movimenti_guard_documento.md" %}
# ⚙️ Funzione `trgfn_soggetti_titoli_iva_movimenti_guard_documento`

```sql
CREATE FUNCTION trgfn_soggetti_titoli_iva_movimenti_guard_documento()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_soggetti_titoli_iva_movimenti_guard_documento()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'anagrafiche', 'vendite', 'config', 'script', 'pg_temp'
AS $function$
-- Scopo: rifiutare un movimento FATTURA o NOTA_CREDITO che non e'
--   coerente col documento che nomina.
--   Uso: BEFORE INSERT FOR EACH ROW WHEN (NEW.fattura_id IS NOT NULL).
--   Brief: brief-db-titoli-iva-restituzione-plafond §4 (D-T10-2, -4),
--   §4-bis (D-T10-9, -10, -11, -13); i due tetti dal building block
--   anagrafiche.fn_plafond_restituibile (§5.3, V-1).
-- ⛔ SECURITY DEFINER: le letture sono di coerenza, e sotto la row
--   level security di chi scrive una riga fuori perimetro sembrerebbe
--   assente. La scrittura resta della policy: il guard non scrive.
-- ⚠️ tx_id NULL negli errori: e' la transazione in corso a parlare
--   (linee-guida-sql §5, regola del 2026-11-29).
DECLARE
    v_titolo       record;
    v_doc          record;
    v_riga         record;
    v_natura_nc    vendite.fatture.natura_doc_id%TYPE;
    v_motivo       text;
    v_altro_titolo anagrafiche.soggetti_titoli_iva_movimenti.titolo_iva_id%TYPE;
    v_consumo      anagrafiche.soggetti_titoli_iva_movimenti.imponibile%TYPE;
    v_gia          anagrafiche.soggetti_titoli_iva_movimenti.imponibile%TYPE;
    v_cons_f       anagrafiche.soggetti_titoli_iva_movimenti.imponibile%TYPE;
    v_gia_f        anagrafiche.soggetti_titoli_iva_movimenti.imponibile%TYPE;
    v_resid        anagrafiche.soggetti_titoli_iva_movimenti.imponibile%TYPE;
BEGIN
    -- ⚠️ Una FORZATURA che nomina una fattura la ferma
    --    chk_stiva_movimenti_documento, che dice la cosa giusta («una
    --    forzatura non nomina documenti»): qui si giudicano solo i
    --    movimenti di documento, e il CHECK resta la sede dell'altro.
    IF NEW.tipo_movimento NOT IN ('FATTURA', 'NOTA_CREDITO') THEN
        RETURN NEW;
    END IF;

    -- ── 1. LA RIGA (D-T10-9). Il movimento di un documento nomina
    --    sempre la sua riga: senza, le regole 3-5 non avrebbero su
    --    che cosa giudicare e tacerebbero.
    SELECT fr.id, fr.fattura_id, fr.riga_rettificata_id, fr.riga_capofila_id
      INTO v_riga
      FROM vendite.fatture_righe fr
     WHERE fr.id = NEW.fattura_riga_id;

    IF v_riga.id IS NULL THEN
        v_motivo := 'il movimento di un documento nomina la sua riga';
    ELSIF v_riga.fattura_id IS DISTINCT FROM NEW.fattura_id THEN
        v_motivo := 'la riga non e'' del documento nominato';
    END IF;

    -- ── 2. L'APPARTENENZA (D-T10-4). Il titolo e' del cliente del
    --    billing account del documento e del suo emittente.
    IF v_motivo IS NULL THEN
        SELECT f.natura_doc_id,
               sr.soggetto_id AS cliente_soggetto_id,
               ef.id          AS emittente_fiscale_id
          INTO v_doc
          FROM vendite.fatture f
          JOIN anagrafiche.billing_account ba ON ba.id = f.billing_account_id
          JOIN anagrafiche.soggetti_ruoli sr  ON sr.id = ba.soggetto_ruolo_id
          JOIN anagrafiche.emittenti_fiscali ef
               ON ef.soggetto_ruolo_id = f.emittente_soggetto_ruolo_id
         WHERE f.id = NEW.fattura_id;

        SELECT t.soggetto_id, t.emittente_fiscale_id
          INTO v_titolo
          FROM anagrafiche.soggetti_titoli_iva t
         WHERE t.id = NEW.titolo_iva_id;

        -- ⚠️ Documento o titolo che non esistono li dice la FK, con la
        --    sua voce: qui non si inventa un secondo errore.
        IF v_doc.cliente_soggetto_id IS NULL OR v_titolo.soggetto_id IS NULL THEN
            RETURN NEW;
        END IF;

        IF v_titolo.soggetto_id IS DISTINCT FROM v_doc.cliente_soggetto_id THEN
            v_motivo := 'il titolo non e'' del cliente del documento';
        ELSIF v_titolo.emittente_fiscale_id IS DISTINCT FROM v_doc.emittente_fiscale_id THEN
            v_motivo := 'il titolo e'' presentato a un emittente diverso da quello del documento';
        END IF;
    END IF;

    -- ── 3. IL TIPO DI DOCUMENTO E DI RIGA (D-T10-4).
    IF v_motivo IS NULL THEN
        v_natura_nc := config.fn_get_natura_doc_fiscale_id('NOTA_CREDITO');

        IF NEW.tipo_movimento = 'FATTURA' THEN
            IF v_doc.natura_doc_id IS NOT DISTINCT FROM v_natura_nc THEN
                v_motivo := 'una nota di credito non consuma plafond: restituisce';
            ELSIF v_riga.riga_rettificata_id IS NOT NULL THEN
                v_motivo := 'una riga di rettifica non consuma plafond';
            ELSIF v_riga.riga_capofila_id IS NOT NULL THEN
                v_motivo := 'il consumo di una riga spezzata sta sulla sua capofila';
            END IF;
        ELSIF NEW.tipo_movimento = 'NOTA_CREDITO' THEN
            IF v_doc.natura_doc_id IS DISTINCT FROM v_natura_nc THEN
                v_motivo := 'una restituzione nomina una nota di credito';
            ELSIF v_riga.riga_rettificata_id IS NULL THEN
                v_motivo := 'una restituzione nomina una riga di rettifica';
            END IF;
        END IF;
    END IF;

    -- ── 4. UN TITOLO PER RIGA (D-T10-10). Il risolutore da' un titolo
    --    per riga, e la restituzione sa cosi' da quale titolo togliere.
    IF v_motivo IS NULL AND NEW.tipo_movimento = 'FATTURA' THEN
        SELECT m.titolo_iva_id
          INTO v_altro_titolo
          FROM anagrafiche.soggetti_titoli_iva_movimenti m
         WHERE m.fattura_riga_id = NEW.fattura_riga_id
           AND m.tipo_movimento  = 'FATTURA'
           AND m.titolo_iva_id  <> NEW.titolo_iva_id
         ORDER BY m.id
         LIMIT 1;

        IF v_altro_titolo IS NOT NULL THEN
            v_motivo := 'la riga ha gia'' consumato un altro titolo';
        END IF;
    END IF;

    IF v_motivo IS NOT NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche', 'trgfn_soggetti_titoli_iva_movimenti_guard_documento',
            'E_TITOLO_IVA_MOVIMENTO_INCOERENTE',
            jsonb_build_object('titolo_iva_id',   NEW.titolo_iva_id,
                               'tipo_movimento',  NEW.tipo_movimento,
                               'fattura_id',      NEW.fattura_id,
                               'fattura_riga_id', NEW.fattura_riga_id,
                               'titolo_altro_id', v_altro_titolo),
            NULL::uuid,
            v_motivo);
    END IF;

    -- ── 5. I DUE TETTI DELLA RESTITUZIONE (D-T10-2, D-T10-13). Le
    --    NOTA_CREDITO di una riga rettificata, sommate, non superano il suo
    --    consumo su questo titolo, e quelle verso le righe della sua fattura
    --    non superano il consumo netto della fattura. Senza consumo il tetto
    --    e' zero (D-T10-12).
    -- ⭐ Il restituibile lo calcola anagrafiche.fn_plafond_restituibile, la
    --   stessa che legge la madre: il guard accetta cio' che la madre scrive.
    --   Qui gira da proprietario (questa funzione e' DEFINER, quella INVOKER).
    IF NEW.tipo_movimento = 'NOTA_CREDITO' THEN
        SELECT pr.consumo_riga, pr.restituito_riga, pr.consumo_fattura,
               pr.restituito_fattura, pr.restituibile
          INTO v_consumo, v_gia, v_cons_f, v_gia_f, v_resid
          FROM anagrafiche.fn_plafond_restituibile(NEW.titolo_iva_id,
                                                  v_riga.riga_rettificata_id) pr;

        IF NEW.imponibile + v_resid < 0 THEN
            PERFORM script.fn_log_and_raise_error(
                'anagrafiche', 'trgfn_soggetti_titoli_iva_movimenti_guard_documento',
                'E_TITOLO_IVA_RESTITUZIONE_OLTRE_CONSUMO',
                jsonb_build_object('titolo_iva_id',       NEW.titolo_iva_id,
                                   'fattura_id',          NEW.fattura_id,
                                   'fattura_riga_id',     NEW.fattura_riga_id,
                                   'riga_rettificata_id', v_riga.riga_rettificata_id,
                                   'imponibile',          NEW.imponibile,
                                   'consumo',             v_consumo,
                                   'gia_restituito',      v_gia,
                                   'consumo_fattura',     v_cons_f,
                                   'gia_restituito_fattura', v_gia_f),
                NULL::uuid,
                to_char(-NEW.imponibile, 'FM999G999G990D00'),
                to_char(v_resid, 'FM999G999G990D00'));
        END IF;
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_soggetti_titoli_iva_movimenti_guard_documento()
IS 'Guard BEFORE INSERT dei movimenti di documento (FATTURA, NOTA_CREDITO) di anagrafiche.soggetti_titoli_iva_movimenti (trg_soggetti_titoli_iva_movimenti_a10_guard_documento_ins, WHEN fattura_id valorizzata). Nell''ordine: la riga c''e'' ed e'' del documento (D-T10-9); il titolo e'' del cliente del billing account del documento e del suo emittente (D-T10-4); FATTURA su un documento che non e'' una nota di credito e su una riga capofila che non e'' una rettifica, NOTA_CREDITO su una nota di credito e su una riga di rettifica; una riga consuma un titolo solo (D-T10-10): E_TITOLO_IVA_MOVIMENTO_INCOERENTE, il motivo nella frase. Poi i due tetti: le NOTA_CREDITO delle righe che rettificano la stessa riga, sommate, non superano il suo consumo FATTURA su quel titolo (D-T10-2; zero se non ha consumato), e quelle verso le righe della stessa fattura non superano il suo consumo netto (D-T10-13): E_TITOLO_IVA_RESTITUZIONE_OLTRE_CONSUMO. Il restituibile lo calcola anagrafiche.fn_plafond_restituibile, la stessa che legge la madre della restituzione. Tutti TECNICO: dalle madri (fn_consuma_plafond_titolo_iva_righe, fn_restituisci_plafond_nota_credito) non si arriva qui, solo da una scrittura diretta. SECURITY DEFINER con search_path fissato: le letture di coerenza non passano dalla row level security di chi scrive; risponde solo con un rifiuto. Una FORZATURA non nomina documenti e non passa di qui.';
```

</div>

---
{% include-markdown "signature-core.md" %}
