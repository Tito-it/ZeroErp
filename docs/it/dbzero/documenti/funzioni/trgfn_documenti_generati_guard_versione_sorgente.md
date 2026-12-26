# ⚙️ Funzione `trgfn_documenti_generati_guard_versione_sorgente`

```sql
CREATE FUNCTION trgfn_documenti_generati_guard_versione_sorgente()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION documenti.trgfn_documenti_generati_guard_versione_sorgente()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: una stampa porta il documento com'e' adesso. Chi stampa ha letto la
--   versione prima di leggere il documento: se nel frattempo e' cambiata, il PDF
--   ha il contenuto vecchio e non si salva.
DECLARE
    v_numero   vendite.fatture.numero%TYPE;
    v_versione documenti.documenti_generati.versione_sorgente%TYPE;
BEGIN
    -- La fattura si blocca PRIMA di rileggere: chi la sta aprendo in correzione,
    -- o ne sta recuperando il numero, finisce prima.
    SELECT f.numero
      INTO v_numero
      FROM vendite.fatture f
     WHERE f.id = NEW.sorgente_id
       AND EXISTS (SELECT 1 FROM config.sorgenti s
                    WHERE s.id = NEW.sorgente_tipo_id
                      AND s.codice_interno = 'FATTURA')
       FOR KEY SHARE OF f;

    IF FOUND THEN
        PERFORM 1
           FROM vendite.correzioni_fatture c
          WHERE c.fattura_id = NEW.sorgente_id
            AND c.chiusa_il IS NULL;

        IF FOUND THEN
            PERFORM script.fn_log_and_raise_error(
                'documenti', 'trgfn_documenti_generati_guard_versione_sorgente',
                'E_CORREZIONE_GIA_APERTA',
                jsonb_build_object(
                    'fattura_id', NEW.sorgente_id,
                    'bersaglio',  jsonb_build_array(
                        jsonb_build_object('tipo', 'FATTURA', 'id', NEW.sorgente_id::text))),
                NULL::uuid,
                v_numero::text);
        END IF;
    END IF;

    v_versione := documenti.fn_versione_sorgente(NEW.sorgente_tipo_id, NEW.sorgente_id);

    IF NEW.versione_sorgente IS DISTINCT FROM v_versione THEN
        PERFORM script.fn_log_and_raise_error(
            'documenti', 'trgfn_documenti_generati_guard_versione_sorgente',
            'E_DOCUMENTI_SORGENTE_CAMBIATA',
            jsonb_build_object(
                'sorgente_tipo_id',  NEW.sorgente_tipo_id,
                'sorgente_id',       NEW.sorgente_id,
                'versione_stampata', NEW.versione_sorgente,
                'versione_attuale',  v_versione),
            NULL::uuid,
            VARIADIC ARRAY[]::text[]);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION documenti.trgfn_documenti_generati_guard_versione_sorgente()
IS 'Guard sull''INSERT di documenti.documenti_generati: la stampa porta il documento com''e'' adesso. Per una fattura blocca la riga (FOR KEY SHARE, in fila con l''apertura di una correzione e col recupero dei numeri), poi rifiuta se ha una correzione aperta (E_CORREZIONE_GIA_APERTA). Per ogni documento versione_sorgente deve essere quella di documenti.fn_versione_sorgente (E_DOCUMENTI_SORGENTE_CAMBIATA): se e'' cambiata, il PDF e'' stato disegnato su un contenuto che non c''e'' piu''. Solo INSERT. SECURITY DEFINER: il lucchetto e la lettura non dipendono dal perimetro di chi stampa.';
```

</div>

---
{% include-markdown "signature-core.md" %}
