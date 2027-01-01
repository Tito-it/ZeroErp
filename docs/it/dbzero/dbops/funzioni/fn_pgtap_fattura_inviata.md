# ⚙️ Funzione `fn_pgtap_fattura_inviata`

```sql
CREATE FUNCTION fn_pgtap_fattura_inviata(p_fattura_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.fn_pgtap_fattura_inviata(p_fattura_id bigint)
 RETURNS bigint
 LANGUAGE plpgsql
AS $function$
-- Scopo: rendere INVIATA una fattura di fixture, cioe' fra quelle che la
--   veste CLIENTE legge e il cui PDF esce. Le da' il numero se non l'ha
--   (dal contatore del suo registro, come la numerazione), poi porta a
--   «inviata» il suo ultimo tentativo se e' da inviare, o ne apre uno
--   nuovo gia' inviato.
-- Uso:
--   SELECT dbops.fn_pgtap_fattura_inviata(f.fattura_id) FROM _f f;
-- Ritorna: il numero della fattura.
DECLARE
    v_numero  vendite.fatture.numero%TYPE;
    v_inviata config.stati_sdi.id%TYPE;
    v_ultimo  vendite.fatture_sdi.id%TYPE;
    v_stato   config.stati_sdi.codice_interno%TYPE;
    v_num     vendite.fatture_sdi.tentativo_num%TYPE;
BEGIN
    SELECT f.numero INTO v_numero
      FROM vendite.fatture f
     WHERE f.id = p_fattura_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'fn_pgtap_fattura_inviata: la fattura % non esiste', p_fattura_id;
    END IF;

    IF v_numero IS NULL THEN
        SELECT vendite.fn_get_next_progressivo(f.registro_id, f.data, NULL, '', NULL, 'FATTURA')
          INTO v_numero
          FROM vendite.fatture f
         WHERE f.id = p_fattura_id;

        UPDATE vendite.fatture f
           SET anno = EXTRACT(YEAR FROM f.data)::smallint, numero = v_numero
         WHERE f.id = p_fattura_id;
    END IF;

    SELECT s.id INTO STRICT v_inviata
      FROM config.stati_sdi s
     WHERE s.codice_interno = 'INVIATA';

    SELECT t.id, s.codice_interno, t.tentativo_num
      INTO v_ultimo, v_stato, v_num
      FROM vendite.fatture_sdi t
      JOIN config.stati_sdi s ON s.id = t.stato_sdi_id
     WHERE t.fattura_id = p_fattura_id
     ORDER BY t.tentativo_num DESC
     LIMIT 1;

    IF v_stato = 'DA_INVIARE' THEN
        UPDATE vendite.fatture_sdi t
           SET stato_sdi_id = v_inviata
         WHERE t.id = v_ultimo;
    ELSE
        INSERT INTO vendite.fatture_sdi (fattura_id, tentativo_num, stato_sdi_id)
        VALUES (p_fattura_id, COALESCE(v_num, 0) + 1, v_inviata);
    END IF;

    IF NOT vendite.fn_fattura_inviata_sdi(p_fattura_id) THEN
        RAISE EXCEPTION 'fn_pgtap_fattura_inviata: la fattura % non risulta inviata', p_fattura_id;
    END IF;

    RETURN v_numero;
END
$function$

COMMENT ON FUNCTION dbops.fn_pgtap_fattura_inviata(p_fattura_id bigint)
IS 'Fixture pgTAP: rende inviata una fattura di fixture, cioe'' fra quelle che la veste CLIENTE legge (script.fn_scope_fattura_letta_dal_cliente) e il cui PDF esce. Se la fattura non ha il numero glielo da'', dal contatore del suo registro (vendite.fn_get_next_progressivo) con l''anno della sua data; poi porta a «inviata» il suo ultimo tentativo di invio (vendite.fatture_sdi) se e'' da inviare, altrimenti ne apre uno nuovo gia'' inviato, col numero successivo. Passa dai guard veri dei tentativi. Rende il numero della fattura. Fattura inesistente, o che alla fine non risulta inviata (vendite.fn_fattura_inviata_sdi): eccezione, col nome della fixture. Non e'' il verbo dell''operatore (vendite.fn_dichiara_fatture_inviate): non chiede permessi e non lascia la traccia della dichiarazione.';
```

</div>

---
{% include-markdown "signature-core.md" %}
