# ⚙️ Funzione `fn_documento_riga_sposta`

```sql
CREATE FUNCTION fn_documento_riga_sposta(p_documento character varying, p_riga_id bigint, p_posizione integer)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_documento_riga_sposta(p_documento character varying, p_riga_id bigint, p_posizione integer)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi        CONSTANT dbops.error_log.function_name%TYPE := 'vendite.fn_documento_riga_sposta';
    v_utente     config.user_emittenti_fiscali.auth_user_id%TYPE;
    v_righe      regclass;  -- nudo: la tabella delle righe del documento, dall'elenco chiuso
    v_testate    regclass;  -- nudo: la tabella delle testate, dall'elenco chiuso
    v_fk         pg_catalog.pg_attribute.attname%TYPE;
    v_oggetto    config.area_model_overrides.model_name%TYPE;
    v_codice_nt  config.codici_errore.codice%TYPE;
    v_testata_id bigint;    -- nudo: l'id della testata di quattro documenti diversi
    v_emittente  anagrafiche.emittenti_fiscali.id%TYPE;
    v_attuale    integer;   -- nudo: il riga_nr di quattro tabelle diverse
    v_massima    integer;   -- nudo: idem
    v_ids        bigint[];  -- nudo: id di righe di quattro tabelle diverse
    v_posizioni  integer[]; -- nudo: riga_nr di quattro tabelle diverse
BEGIN
    -- 1) Il documento, dall'elenco chiuso: tabelle, FK, oggetto
    --    del permesso e codice della riga che non c'e'.
    SELECT m.righe, m.testate, m.fk, m.oggetto, m.codice
      INTO v_righe, v_testate, v_fk, v_oggetto, v_codice_nt
      FROM (VALUES
              ('PREVENTIVO',     'vendite.preventivi_righe'::regclass, 'vendite.preventivi'::regclass,
               'preventivo_id', 'preventivo', 'E_PREVENTIVO_RIGA_NON_TROVATA'),
              ('ORDINE_VENDITA', 'vendite.ordini_righe'::regclass,     'vendite.ordini'::regclass,
               'ordine_id',     'ordine',     'E_ORDINE_RIGA_NON_TROVATA'),
              ('DDT_VENDITA',    'vendite.ddt_righe'::regclass,        'vendite.ddt'::regclass,
               'ddt_id',        'ddt',        'E_DDT_RIGA_NON_TROVATA'),
              ('RESO_VENDITA',   'vendite.resi_righe'::regclass,       'vendite.resi'::regclass,
               'reso_id',       'reso',       'E_RESO_RIGA_NON_TROVATA')
           ) AS m(documento, righe, testate, fk, oggetto, codice)
     WHERE m.documento = p_documento;

    IF v_righe IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', v_chi, 'E_VALIDAZIONE',
            jsonb_build_object('campo', 'p_documento', 'p_documento', p_documento),
            NULL::uuid,
            format('le righe di %s non si spostano: solo preventivo, ordine, DDT e reso',
                   COALESCE(p_documento, 'NULL')));
    END IF;

    -- Il permesso, prima di ogni lettura: lo stesso livello
    -- dell'endpoint che modifica le righe.
    v_utente := script.fn_utente_di_sessione(v_chi);
    PERFORM script.fn_guard_livello(v_utente, 'vendite', v_oggetto, 'TUTTO');

    IF p_riga_id IS NULL OR p_riga_id <= 0 OR p_posizione IS NULL THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', v_chi, 'E_VALIDAZIONE',
            jsonb_build_object('p_riga_id', p_riga_id, 'p_posizione', p_posizione),
            NULL::uuid,
            'la riga (> 0) e la posizione sono obbligatorie');
    END IF;

    -- 2) La riga e il suo documento, nel perimetro dell'utente.
    EXECUTE format('SELECT r.%1$I, t.emittente_fiscale_id
                      FROM %2$s r
                      JOIN %3$s t ON t.id = r.%1$I
                     WHERE r.id = $1',
                   v_fk, v_righe, v_testate)
       INTO v_testata_id, v_emittente
      USING p_riga_id;

    IF v_testata_id IS NULL
       OR NOT COALESCE(script.fn_check_user_emittente_scope(v_utente, v_emittente), false) THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', v_chi, v_codice_nt,
            jsonb_build_object('riga_id', p_riga_id, 'documento', p_documento,
                               'fuori_perimetro', v_testata_id IS NOT NULL),
            NULL::uuid,
            p_riga_id::text);
    END IF;

    -- 3) Il lucchetto della testata, poi le posizioni di
    --    adesso: due spostamenti sullo stesso documento si
    --    mettono in fila.
    EXECUTE format('SELECT 1 FROM %s WHERE id = $1 FOR NO KEY UPDATE', v_testate)
      USING v_testata_id;

    EXECUTE format('SELECT (SELECT r.riga_nr FROM %1$s r WHERE r.id = $2),
                           (SELECT max(r.riga_nr) FROM %1$s r WHERE r.%2$I = $1)',
                   v_righe, v_fk)
       INTO v_attuale, v_massima
      USING v_testata_id, p_riga_id;

    IF p_posizione < 1 OR p_posizione > v_massima THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', v_chi, 'E_RIGA_POSIZIONE_FUORI_DOCUMENTO',
            jsonb_build_object('campo', 'riga_nr', 'riga_id', p_riga_id,
                               'documento', p_documento, 'testata_id', v_testata_id,
                               'posizione', p_posizione, 'massima', v_massima),
            NULL::uuid,
            p_posizione::text, v_massima::text);
    END IF;

    IF p_posizione = v_attuale THEN
        RETURN v_attuale;
    END IF;

    -- Le righe fra la posizione vecchia e la nuova scalano di
    -- uno verso il posto lasciato libero; la riga va alla nuova.
    EXECUTE format('SELECT array_agg(s.id ORDER BY s.riga_nr), array_agg(s.nuova ORDER BY s.riga_nr)
                      FROM (SELECT r.id, r.riga_nr,
                                   CASE WHEN r.id = $2 THEN $3
                                        WHEN $3 < $4 THEN r.riga_nr + 1
                                        ELSE r.riga_nr - 1
                                   END AS nuova
                              FROM %1$s r
                             WHERE r.%2$I = $1
                               AND (r.id = $2
                                    OR ($3 < $4 AND r.riga_nr >= $3 AND r.riga_nr < $4)
                                    OR ($3 > $4 AND r.riga_nr > $4 AND r.riga_nr <= $3))) s',
                   v_righe, v_fk)
       INTO v_ids, v_posizioni
      USING v_testata_id, p_riga_id, p_posizione, v_attuale;

    PERFORM script.fn_righe_posizioni_applica(v_righe, v_testata_id, v_ids, v_posizioni);

    RETURN p_posizione;
END
$function$

COMMENT ON FUNCTION vendite.fn_documento_riga_sposta(p_documento character varying, p_riga_id bigint, p_posizione integer)
IS 'Verbo: sposta una riga di un documento alla posizione p_posizione (il riga_nr che avrà, fra 1 e il numero più alto del documento) e restituisce la posizione finale. Le righe fra la posizione vecchia e la nuova scalano di uno verso il posto lasciato libero; le altre restano, e i buchi del documento restano dove sono. p_documento è il codice della sorgente, da un elenco chiuso: PREVENTIVO, ORDINE_VENDITA, DDT_VENDITA, RESO_VENDITA (la fattura no: le sue posizioni le decide la generazione). In testa il permesso TUTTO sull''oggetto del documento (script.fn_guard_livello) e il perimetro dell''emittente della testata: una riga fuori perimetro è una riga non trovata. Prende il lucchetto della testata. «Solo in bozza» lo dice il lucchetto delle righe che l''UPDATE attraversa. Scrive con script.fn_righe_posizioni_applica: è l''unica strada, con la rinumerazione dopo una cancellazione, che cambia riga_nr. SECURITY DEFINER, search_path fissato; le tabelle vengono dall''elenco chiuso. Solleva E_VALIDAZIONE, E_PERMESSO_NEGATO, E_PREVENTIVO_RIGA_NON_TROVATA, E_ORDINE_RIGA_NON_TROVATA, E_DDT_RIGA_NON_TROVATA, E_RESO_RIGA_NON_TROVATA, E_RIGA_POSIZIONE_FUORI_DOCUMENTO, e dai trigger delle righe E_RIGA_DOC_NON_BOZZA.';
```

</div>

---
{% include-markdown "signature-core.md" %}
