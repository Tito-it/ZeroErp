{% include-markdown "it/dbzero/vendite/manual/trgfn_resi_accrediti_guard.md" %}
# ⚙️ Funzione `trgfn_resi_accrediti_guard`

```sql
CREATE FUNCTION trgfn_resi_accrediti_guard()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_resi_accrediti_guard()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: il tetto del DOCUMENTO sul ponte accrediti.
--   Sigma qta per riga di FATTURA <= qta della riga.
--   E' il limite che parla la lingua del documento: «questa riga
--   di fattura ha fatturato 10 pezzi, non se ne possono
--   accreditare 11». Prima non esisteva: l'unico limite
--   all'accredito era il conto della merce.
-- ⚠️ Il tetto della MERCE non sta qui, e non e' una dimenticanza:
--   si misura in unita' PADRE, e su un articolo composito tre
--   righe di ponte valgono UNA unita' di merce. Sommarle riga per
--   riga direbbe «3» dove la merce dice «1» e rifiuterebbe il
--   secondo componente. Lo tiene vendite.fn_accredita_riga_reso,
--   come uguaglianza (D-NC-6), che e' anche piu' forte.
-- Mirror di trgfn_resi_riconsegne_guard e trgfn_resi_rinunce_guard.
DECLARE
    -- %TYPE anche nel DECLARE (linee-guida-sql §5b): la variabile
    -- segue la colonna che la riempie.
    v_qta_riga   vendite.fatture_righe.qta%TYPE;
    v_gia_riga   vendite.resi_righe_accrediti.qta%TYPE;
    v_righe      vendite.fatture_righe.id%TYPE[];
BEGIN
    -- 0) qta > 0 (difesa oltre al CHECK).
    IF NEW.qta IS NULL OR NEW.qta <= 0 THEN
      PERFORM script.fn_log_and_raise_error(
        'database','trgfn_resi_accrediti_guard','E_QTA_NON_POSITIVA',
        jsonb_build_object('campo', 'qta', 'qta', NEW.qta), NULL::uuid, NEW.qta::text);
    END IF;

    IF NEW.qta_partita IS NULL OR NEW.qta_partita <= 0 THEN
      PERFORM script.fn_log_and_raise_error(
        'database','trgfn_resi_accrediti_guard','E_QTA_NON_POSITIVA',
        jsonb_build_object('campo', 'qta_partita', 'qta_partita', NEW.qta_partita),
        NULL::uuid, NEW.qta_partita::text);
    END IF;

    -- 1) Lock sulla riga di reso padre.
    PERFORM 1 FROM vendite.resi_righe WHERE id = NEW.resi_riga_id FOR UPDATE;

    -- 2) Il tetto, letto sopra la RLS (vedi nota in testa), con le
    --    righe di fattura che lo compongono: una riga spezzata dal
    --    plafond ha due parti, e i pezzi sono la somma.
    SELECT t.qta_riga_fattura, t.righe_fattura
      INTO v_qta_riga, v_righe
      FROM vendite.fn_resi_riga_tetti_accredito(
               NEW.resi_riga_id, NEW.fattura_riga_rettificata_id) t;

    --    Lock sugli accrediti delle stesse righe di fattura. Serializza
    --    due resi DIVERSI che accreditano la stessa riga in momenti
    --    diversi — che e' il caso che il tetto del documento esiste per
    --    fermare. Nessun advisory lock: il FOR UPDATE basta, come nelle
    --    due sorelle.
    PERFORM 1 FROM vendite.resi_righe_accrediti a
      WHERE a.fattura_riga_rettificata_id = ANY (v_righe)
      ORDER BY a.id
      FOR UPDATE;

    -- 3) TETTO DEL DOCUMENTO. La stessa riga di fattura puo'
    --    essere accreditata da RESI DIVERSI in momenti diversi:
    --    la somma e' per riga di fattura, non per riga di reso.
    --    Esclude la riga corrente in UPDATE.
    SELECT COALESCE(SUM(a.qta), 0)
      INTO v_gia_riga
      FROM vendite.resi_righe_accrediti a
     WHERE a.fattura_riga_rettificata_id = ANY (v_righe)
       AND (TG_OP <> 'UPDATE' OR a.id <> NEW.id);

    IF v_gia_riga + NEW.qta > v_qta_riga THEN
      PERFORM script.fn_log_and_raise_error(
        'database','trgfn_resi_accrediti_guard','E_RESO_ACCREDITO_SUPERA_RIGA_FATTURA',
        jsonb_build_object('resi_riga_id',     NEW.resi_riga_id,
                           'fattura_riga_id',  NEW.fattura_riga_rettificata_id,
                           'qta_riga_fattura', v_qta_riga,
                           'gia_accreditato',  v_gia_riga,
                           'qta_nuova',        NEW.qta),
        NULL::uuid,
        NEW.fattura_riga_rettificata_id::text, v_qta_riga::text,
        v_gia_riga::text, NEW.qta::text);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION vendite.trgfn_resi_accrediti_guard()
IS 'Guard del ponte accrediti: il tetto del DOCUMENTO. La somma degli accrediti di una riga di fattura non supera i pezzi che ha fatturato (E_RESO_ACCREDITO_SUPERA_RIGA_FATTURA); una riga che il plafond ha coperto in parte conta insieme alla sua altra parte. Tetto e righe li dice vendite.fn_resi_riga_tetti_accredito, SECURITY DEFINER perche'' sotto RLS una riga fuori perimetro si legge come assente. Il tetto della MERCE non sta qui: si misura in unita'' padre, e su un articolo composito tre righe di ponte valgono una unita'' di merce; lo tiene vendite.fn_accredita_riga_reso come uguaglianza. Lock: FOR UPDATE sulla riga di reso e sugli accrediti delle stesse righe di fattura.';
```

</div>

---
{% include-markdown "signature-core.md" %}
