# ⚙️ Funzione `trgfn_attivita_fatturabili_note_alla_riga_fattura`

```sql
CREATE FUNCTION trgfn_attivita_fatturabili_note_alla_riga_fattura()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_attivita_fatturabili_note_alla_riga_fattura()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_fattura vendite.fatture_righe.fattura_id%TYPE;  -- la fattura della riga
BEGIN
    -- =========================================================
    -- Scopo: quando un'attivita' fatturabile si lega a una riga di
    --   fattura (fattura_riga_id da vuoto a valorizzato), le note
    --   dell'attivita' si copiano sulla riga, col loro flag di
    --   stampa, posizione e stile. Una nota che la riga ha gia'
    --   (stessa posizione, stesso testo) non si ripete: piu' attivita'
    --   raggruppate nella stessa riga portano la stessa nota una
    --   volta sola.
    -- SECURITY DEFINER: scrive dalla porta del guard delle note di riga
    --   della fattura (GUC zeroerp.note_fattura_riga e proprietario).
    -- =========================================================
    IF NEW.fattura_riga_id IS NULL
       OR (TG_OP = 'UPDATE' AND OLD.fattura_riga_id IS NOT NULL) THEN
        RETURN NULL;
    END IF;

    SELECT fr.fattura_id INTO v_fattura
      FROM vendite.fatture_righe fr
     WHERE fr.id = NEW.fattura_riga_id;

    IF v_fattura IS NULL THEN
        RETURN NULL;  -- la riga non c'e': parla la FK
    END IF;

    PERFORM set_config('zeroerp.note_fattura_riga', NEW.fattura_riga_id::text, true);
    BEGIN
        INSERT INTO vendite.note
            (target_tipo, target_id, target_riga_id, anchor_tipo, posizione, seq,
             testo, testo_md, in_stampa, id_stile, id_lingua)
        SELECT 'FATTURA', v_fattura, NEW.fattura_riga_id, 'RIGA', n.posizione,
               COALESCE((SELECT max(f.seq)
                           FROM vendite.note_fatture f
                          WHERE f.target_tipo    = 'FATTURA'
                            AND f.target_id      = v_fattura
                            AND f.target_riga_id = NEW.fattura_riga_id
                            AND f.posizione      = n.posizione), -1)
               + row_number() OVER (PARTITION BY n.posizione ORDER BY n.seq, n.id),
               n.testo, n.testo_md, n.in_stampa, n.id_stile, n.id_lingua
          FROM (SELECT DISTINCT ON (a.posizione, a.testo, a.testo_md) a.*
                  FROM vendite.note_attivita_fatturabili a
                 WHERE a.target_tipo = 'ATTIVITA'
                   AND a.target_id   = NEW.id
                 ORDER BY a.posizione, a.testo, a.testo_md, a.seq, a.id) n
         WHERE NOT EXISTS (
                 SELECT 1
                   FROM vendite.note_fatture f
                  WHERE f.target_tipo    = 'FATTURA'
                    AND f.target_id      = v_fattura
                    AND f.target_riga_id = NEW.fattura_riga_id
                    AND f.posizione      = n.posizione
                    AND f.testo    IS NOT DISTINCT FROM n.testo
                    AND f.testo_md IS NOT DISTINCT FROM n.testo_md);
    EXCEPTION WHEN OTHERS THEN
        PERFORM set_config('zeroerp.note_fattura_riga', '', true);
        RAISE;
    END;
    PERFORM set_config('zeroerp.note_fattura_riga', '', true);

    RETURN NULL;
END
$function$

COMMENT ON FUNCTION vendite.trgfn_attivita_fatturabili_note_alla_riga_fattura()
IS 'Trigger AFTER INSERT OR UPDATE OF fattura_riga_id FOR EACH ROW su vendite.attivita_fatturabili: quando l''attività si lega a una riga di fattura (fattura_riga_id da vuoto a valorizzato, o valorizzato alla nascita), copia sulla riga le note dell''attività (vendite.note_attivita_fatturabili) come note di RIGA della fattura (vendite.note_fatture), con posizione, flag di stampa (in_stampa), stile e lingua; seq in coda a quelle che la riga ha già, nella stessa posizione. Una nota che la riga ha già, stessa posizione e stesso testo, non si ripete: più attività raggruppate nella stessa riga la portano una volta sola. Un cambio di riga (da una riga a un''altra) non copia: l''attività si stacca prima. SECURITY DEFINER del proprietario: scrive dalla porta del guard vendite.trgfn_note_fatture_guard_riga_dalla_generazione (GUC zeroerp.note_fattura_riga uguale alla riga, accesa e spenta qui, anche in errore), ed è l''unica strada per le note di riga della fattura.';
```

</div>

---
{% include-markdown "signature-core.md" %}
