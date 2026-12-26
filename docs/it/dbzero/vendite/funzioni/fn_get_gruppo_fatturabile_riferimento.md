{% include-markdown "it/dbzero/vendite/manual/fn_get_gruppo_fatturabile_riferimento.md" %}
# ⚙️ Funzione `fn_get_gruppo_fatturabile_riferimento`

```sql
CREATE FUNCTION fn_get_gruppo_fatturabile_riferimento(p_gruppo_key text, p_commessa_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_get_gruppo_fatturabile_riferimento(p_gruppo_key text, p_commessa_id bigint DEFAULT NULL::bigint)
 RETURNS TABLE(riferimento text, tipo_gruppo character varying, anno smallint, serie character varying, progressivo bigint)
 LANGUAGE plpgsql
 STABLE ROWS 1
AS $function$
-- Scopo: come si chiama, per una persona, il gruppo fatturabile di una chiave, e
--        cio' che ne da' l'ordine. 'ORDINE_VENDITA:01a06ce4-…' -> 'ORD0036004',
--        ORDINE_VENDITA, 2026, '', 36004.
-- Ritorna: SEMPRE una riga. Il riferimento e' il numero del documento; se non c'e',
--        il codice della commessa; se non c'e' nemmeno quello, la CHIAVE GREZZA.
--        Anno, serie e progressivo sono dello stesso oggetto che il riferimento nomina.
-- p_commessa_id: la commessa che il chiamante conosce per QUESTO contesto (la
--        scheda Critiche: la commessa del documento in quel lotto). Vince sulla
--        commessa aperta del documento, che risponde a un'altra domanda («dove il
--        documento si riusa oggi»).
-- ⚠️ NON SOLLEVA MAI: la chiama una lista.
DECLARE
    v_key         vendite.fatturazione_lotti_log.gruppo_key%TYPE := NULLIF(btrim(COALESCE(p_gruppo_key, '')), '');
    v_src         record;
    v_documento   vendite.commesse_sorgenti.sorgente_id%TYPE;
    -- il numero di un documento qualunque: nessuna colonna sola dietro
    v_numero      text;
    v_commessa_id vendite.commesse.id%TYPE;
    v_codice      vendite.commesse.codice%TYPE;
BEGIN
    -- ⚠️ Chiave assente, riga vuota: la segnalazione e' del GIRO, e li' non c'e'
    --    nessun documento da nominare.
    IF v_key IS NULL THEN
        RETURN NEXT;
        RETURN;
    END IF;

    SELECT * INTO v_src
      FROM vendite.fn_split_gruppo_fatturabile_key(v_key);

    -- Stesso vocabolario di vw_dash_competenza_gruppi.tipo_gruppo. Una chiave che
    -- non si riconosce resta senza tipo.
    tipo_gruppo := CASE WHEN v_src.commessa_id IS NOT NULL THEN 'ONERI_COMMESSA'
                        ELSE (SELECT s.codice_interno FROM config.sorgenti s
                               WHERE s.id = v_src.sorgente_tipo_id) END;

    -- Il documento e il suo numero, dalla sede unica della risoluzione polimorfa.
    SELECT d.documento_id, NULLIF(btrim(COALESCE(d.documento_numero, '')), '')
      INTO v_documento, v_numero
      FROM vendite.fn_get_sorgente_documento_ref(
               v_src.sorgente_tipo_id, v_src.sorgente_uid) d;

    IF v_numero IS NOT NULL THEN
        riferimento := v_numero;
        SELECT n.anno, n.serie, n.progressivo
          INTO anno, serie, progressivo
          FROM vendite.fn_get_documento_progressivo(tipo_gruppo, v_documento) n;
        RETURN NEXT;
        RETURN;
    END IF;

    -- Il contenitore, quando il numero manca.
    -- * Forma sourceless ('MAN:<commessa_id>'): un documento non c'e' per progetto,
    --   la commessa e' nella chiave.
    -- * Documento senza numero (un consumo): la commessa del contesto, altrimenti
    --   quella APERTA in cui il documento sta. Il BB della chiave da' NULL, non
    --   solleva, su un uid fuori forma.
    IF v_src.commessa_id IS NOT NULL THEN
        v_commessa_id := v_src.commessa_id;
    ELSIF v_src.sorgente_tipo_id IS NOT NULL THEN
        v_commessa_id := COALESCE(
            p_commessa_id,
            vendite.fn_commessa_viva_di_sorgente(
                v_src.sorgente_tipo_id,
                v_documento,
                script.fn_sorgente_chiave_uuid(v_src.sorgente_uid)));
    END IF;

    SELECT NULLIF(btrim(COALESCE(c.codice, '')), '') INTO v_codice
      FROM vendite.commesse c WHERE c.id = v_commessa_id;

    IF v_codice IS NOT NULL THEN
        riferimento := v_codice;
        SELECT n.anno, n.serie, n.progressivo
          INTO anno, serie, progressivo
          FROM vendite.fn_get_documento_progressivo('COMMESSA', v_commessa_id) n;
    ELSE
        riferimento := v_key;
    END IF;

    -- ⚠️ Stessa scala di vw_dash_competenza_gruppi, che non chiama questa funzione
    --    per non risolvere due volte per riga: che le due dicano la stessa cosa lo
    --    prova test-riferimento-gruppo-fatturabile-v1.
    RETURN NEXT;
    RETURN;
END;
$function$

COMMENT ON FUNCTION vendite.fn_get_gruppo_fatturabile_riferimento(p_gruppo_key text, p_commessa_id bigint)
IS 'Come si chiama, per una persona, il gruppo fatturabile di una chiave, e cio'' che ne da'' l''ordine: riferimento, tipo, anno, serie e progressivo. Il riferimento ha tre livelli: il numero del documento; il codice della commessa, che per la forma MAN:<commessa> sta nella chiave e per un documento senza numero (un consumo) e'' quella che il chiamante dichiara in p_commessa_id, altrimenti la commessa aperta in cui il documento sta; la chiave grezza. Anno, serie e progressivo vengono da vendite.fn_get_documento_progressivo e sono dello stesso oggetto che il riferimento nomina; vuoti se quel numero non viene da un registro. tipo_gruppo ha il vocabolario di vendite.vw_dash_competenza_gruppi (la sorgente, o ONERI_COMMESSA) ed e'' vuoto per una chiave che non si riconosce. Restituisce sempre una riga, tutta vuota per una chiave assente: la segnalazione e'' del giro e non ha un documento. Non solleva. STABLE, SECURITY INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
