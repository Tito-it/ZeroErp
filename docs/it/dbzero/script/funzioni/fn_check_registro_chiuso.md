{% include-markdown "it/dbzero/script/manual/fn_check_registro_chiuso.md" %}
# ⚙️ Funzione `fn_check_registro_chiuso`

```sql
CREATE FUNCTION fn_check_registro_chiuso(p_magazzino_id bigint, p_articolo_id uuid, p_giorno date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_check_registro_chiuso(p_magazzino_id bigint, p_articolo_id uuid, p_giorno date)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
-- Scopo: il motivo per cui l'articolo, nel magazzino, non accetta piu' un
--   movimento del giorno p_giorno: un inventario REGISTRATO lo ha contato
--   alla chiusura di quel giorno, o di uno successivo. Funzione PURA: non
--   scrive, non solleva (tranne il guard di parametro).
-- Consumatori: magazzino.fn_scrivi_movimento, dentro i lucchetti, e le
--   check dei documenti che scrivono il registro con la loro data
--   (script.fn_check_documento_interno_registrabile, fn_check_ddt_merce,
--   fn_check_reso_merce).
-- Ritorna: [] se il giorno e' aperto, altrimenti un array con UN motivo
--   {codice, reason, reason_key, dettaglio, valori}.
-- ⚠️ Il giorno e' quello dell'azienda (script.fn_giorno_operativo): chi ha
--   un istante lo converte prima.
DECLARE
    v_inventario_id magazzino.inventari.id%TYPE;
    v_contato_al    magazzino.inventari.data%TYPE;
    v_articolo      catalogo.articoli.codice%TYPE;
    v_magazzino     magazzino.magazzini.codice%TYPE;
BEGIN
    -- Un parametro assente darebbe [] («aperto») su una domanda non fatta.
    IF num_nulls(p_magazzino_id, p_articolo_id, p_giorno) > 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'script.fn_check_registro_chiuso',
            'E_MAG_CHIAMATA_NON_VALIDA',
            jsonb_build_object('detail', 'magazzino, articolo e giorno obbligatori',
                               'p_magazzino_id', p_magazzino_id,
                               'p_articolo_id', p_articolo_id,
                               'p_giorno', p_giorno),
            NULL::uuid,
            'script.fn_check_registro_chiuso',
            'p_magazzino_id, p_articolo_id, p_giorno (tutti obbligatori)');
    END IF;

    -- L'ULTIMO conteggio: e' il giorno fino a cui l'articolo e' chiuso, e
    -- quello che la frase deve nominare.
    SELECT i.id, i.data
      INTO v_inventario_id, v_contato_al
      FROM magazzino.inventari i
     WHERE i.magazzino_id = p_magazzino_id
       AND i.stato_mag_inventario = 'POSTED'
       AND i.data >= p_giorno
       AND EXISTS (SELECT 1
                     FROM magazzino.inventari_righe r
                    WHERE r.inventario_id = i.id
                      AND r.articolo_id   = p_articolo_id)
     ORDER BY i.data DESC, i.id DESC
     LIMIT 1;
    IF NOT FOUND THEN
        RETURN '[]'::jsonb;
    END IF;

    -- I codici per la frase, non per decidere.
    SELECT a.codice INTO v_articolo  FROM catalogo.articoli a   WHERE a.id = p_articolo_id;
    SELECT m.codice INTO v_magazzino FROM magazzino.magazzini m WHERE m.id = p_magazzino_id;

    RETURN jsonb_build_array(jsonb_build_object(
        'codice',     'E_MAG_REGISTRO_CHIUSO',
        'reason',     'REGISTRO_CHIUSO',
        'reason_key', 'magazzino.registro.blocco.registro_chiuso',
        'dettaglio',  jsonb_build_object('magazzino_id', p_magazzino_id,
                                         'articolo_id', p_articolo_id,
                                         'giorno', p_giorno,
                                         'inventario_id', v_inventario_id,
                                         'contato_al', v_contato_al),
        -- «L'articolo %s nel magazzino %s e' stato contato con l'inventario del %s: ... con data %s.»
        'valori',     jsonb_build_array(COALESCE(v_articolo,  p_articolo_id::text),
                                        COALESCE(v_magazzino, p_magazzino_id::text),
                                        to_char(v_contato_al, 'DD/MM/YYYY'),
                                        to_char(p_giorno, 'DD/MM/YYYY'))));
END;
$function$

COMMENT ON FUNCTION script.fn_check_registro_chiuso(p_magazzino_id bigint, p_articolo_id uuid, p_giorno date)
IS 'Il motivo per cui un articolo, in un magazzino, non accetta più un movimento del giorno p_giorno: un inventario registrato (POSTED) lo ha contato alla chiusura di quel giorno o di uno successivo, e un movimento scritto adesso cambierebbe la giacenza da cui la sua differenza è partita. Funzione PURA: torna [] se il giorno è aperto, altrimenti un array con un motivo {codice, reason, reason_key, dettaglio, valori}: E_MAG_REGISTRO_CHIUSO, reason REGISTRO_CHIUSO, reason_key magazzino.registro.blocco.registro_chiuso. Il dettaglio porta l''ultimo inventario che chiude l''articolo (inventario_id) e il suo giorno (contato_al). La chiusura vale per gli articoli contati, non per il magazzino intero, e conta le righe dell''inventario: un articolo contato senza differenze è chiuso anche se non ha movimenti. Vale per l''articolo intero, anche quando il conteggio ne ha guardato un lotto o un''ubicazione. Il giorno è quello dell''azienda (script.fn_giorno_operativo). Un parametro assente solleva E_MAG_CHIAMATA_NON_VALIDA. La chiamano magazzino.fn_scrivi_movimento, dentro i lucchetti, e le check che spengono i pulsanti: script.fn_check_documento_interno_registrabile, fn_check_ddt_merce, fn_check_reso_merce. INVOKER: sotto RLS vede gli inventari del perimetro di chi chiede.';
```

</div>

---
{% include-markdown "signature-core.md" %}
