{% include-markdown "it/dbzero/magazzino/manual/trgfn_magazzini_guard_usa_ubicazioni.md" %}
# ⚙️ Funzione `trgfn_magazzini_guard_usa_ubicazioni`

```sql
CREATE FUNCTION trgfn_magazzini_guard_usa_ubicazioni()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION magazzino.trgfn_magazzini_guard_usa_ubicazioni()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
  v_codice        magazzino.magazzini.codice%TYPE;
  -- text: l'etichetta composta da script.fn_magazzino_documenti_aperti
  v_bolla         text;
  v_trasferimento text;
BEGIN
  -- Scopo: la grana del registro (con o senza ubicazioni) si decide alla
  --   nascita del magazzino, prima del primo movimento (D-L2-m). Con merce
  --   a registro il flag non si cambia: la strada e' un magazzino nuovo e
  --   un trasferimento.
  -- Regole:
  --   - stesso valore riscritto: non e' un cambio (RETURN NEW);
  --   - esiste un movimento del magazzino: E_MAG_MAGAZZINO_CON_GIACENZA
  --     (CONFLITTO_STATO, campo = usa_ubicazioni); contano i movimenti,
  --     non il saldo, e non gli attesi (una promessa non e' merce);
  --   - una bolla di trasferimento e' partita e deve ancora arrivare qui:
  --     E_MAG_MAGAZZINO_CON_ARRIVO_IN_VIAGGIO. I suoi prelievi dicono gia'
  --     dove va la merce, con la grana di oggi, e non si cambiano piu'.
  --   - spegnendo le ubicazioni, un trasferimento aperto da qui a qui:
  --     E_MAG_MAGAZZINO_CON_SPOSTAMENTO_FRA_SCAFFALI. I suoi magazzini non
  --     cambiano, e senza ubicazioni non si registrerebbe piu'.
  --     Le altre bozze non contano: si correggono.
  IF NEW.usa_ubicazioni IS NOT DISTINCT FROM OLD.usa_ubicazioni THEN
    RETURN NEW;
  END IF;

  IF EXISTS (SELECT 1
               FROM magazzino.movimenti m
              WHERE m.magazzino_id = NEW.id) THEN
    v_codice := NEW.codice;
    PERFORM script.fn_log_and_raise_error(
      'magazzino',
      'magazzino.trgfn_magazzini_guard_usa_ubicazioni',
      'E_MAG_MAGAZZINO_CON_GIACENZA',
      jsonb_build_object(
        'campo',          'usa_ubicazioni',
        'magazzino_id',   NEW.id,
        'usa_ubicazioni', NEW.usa_ubicazioni,
        'detail',         'cambio di usa_ubicazioni su un magazzino con movimenti a registro'
      ),
      NULL::uuid,
      v_codice
    );
  END IF;

  SELECT d.etichetta INTO v_bolla
    FROM script.fn_magazzino_documenti_aperti(NEW.id) d
   WHERE d.lato = 'ARRIVO'
     AND d.merce_in_viaggio
   ORDER BY d.documento_id
   LIMIT 1;
  IF FOUND THEN
    PERFORM script.fn_log_and_raise_error(
      'magazzino',
      'magazzino.trgfn_magazzini_guard_usa_ubicazioni',
      'E_MAG_MAGAZZINO_CON_ARRIVO_IN_VIAGGIO',
      jsonb_build_object(
        'campo',          'usa_ubicazioni',
        'magazzino_id',   NEW.id,
        'usa_ubicazioni', NEW.usa_ubicazioni
      ),
      NULL::uuid,
      NEW.codice::text,
      v_bolla
    );
  END IF;

  -- Da qui a qui: lo stesso trasferimento e' aperto in partenza e in arrivo.
  IF NOT NEW.usa_ubicazioni THEN
    SELECT d.etichetta INTO v_trasferimento
      FROM script.fn_magazzino_documenti_aperti(NEW.id) d
     WHERE d.famiglia = 'TRASFERIMENTO'
     GROUP BY d.documento_id, d.etichetta
    HAVING count(DISTINCT d.lato) = 2
     ORDER BY d.documento_id
     LIMIT 1;
    IF FOUND THEN
      PERFORM script.fn_log_and_raise_error(
        'magazzino',
        'magazzino.trgfn_magazzini_guard_usa_ubicazioni',
        'E_MAG_MAGAZZINO_CON_SPOSTAMENTO_FRA_SCAFFALI',
        jsonb_build_object(
          'campo',          'usa_ubicazioni',
          'magazzino_id',   NEW.id,
          'usa_ubicazioni', NEW.usa_ubicazioni
        ),
        NULL::uuid,
        NEW.codice::text,
        v_trasferimento
      );
    END IF;
  END IF;

  RETURN NEW;
END;
$function$

COMMENT ON FUNCTION magazzino.trgfn_magazzini_guard_usa_ubicazioni()
IS 'Guard di magazzini.usa_ubicazioni: si cambia solo prima del primo carico. Un movimento del magazzino: E_MAG_MAGAZZINO_CON_GIACENZA (la grana del registro, ogni movimento con un''ubicazione o nessuno, non si mescola; contano i movimenti, non il saldo). Una bolla di trasferimento partita e non ancora arrivata qui: E_MAG_MAGAZZINO_CON_ARRIVO_IN_VIAGGIO (i suoi prelievi sono congelati con la grana di oggi). Spegnendo le ubicazioni, un trasferimento aperto da questo magazzino a se'' stesso: E_MAG_MAGAZZINO_CON_SPOSTAMENTO_FRA_SCAFFALI (i suoi magazzini non cambiano, e senza ubicazioni non si registrerebbe piu''; si registra o si annulla prima). Le altre bozze e i blocchi non contano: si correggono. I documenti aperti li dice script.fn_magazzino_documenti_aperti. Riscrivere lo stesso valore non e'' un cambio. INVOKER. Montata BEFORE UPDATE OF usa_ubicazioni.';
```

</div>

---
{% include-markdown "signature-core.md" %}
