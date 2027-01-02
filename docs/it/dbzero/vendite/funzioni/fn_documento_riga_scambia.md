{% include-markdown "it/dbzero/vendite/manual/fn_documento_riga_scambia.md" %}
# ⚙️ Funzione `fn_documento_riga_scambia`

```sql
CREATE FUNCTION fn_documento_riga_scambia(p_documento character varying, p_riga_id bigint, p_direzione text)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_documento_riga_scambia(p_documento character varying, p_riga_id bigint, p_direzione text)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
DECLARE
    v_chi        CONSTANT dbops.error_log.function_name%TYPE := 'vendite.fn_documento_riga_scambia';
    v_utente     config.user_emittenti_fiscali.auth_user_id%TYPE;
    v_righe      regclass;  -- nudo: la tabella delle righe del documento, dall'elenco chiuso
    v_testate    regclass;  -- nudo: la tabella delle testate, dall'elenco chiuso
    v_fk         pg_catalog.pg_attribute.attname%TYPE;
    v_oggetto    config.area_model_overrides.model_name%TYPE;
    v_codice_nt  config.codici_errore.codice%TYPE;
    v_testata_id bigint;    -- nudo: l'id della testata di quattro documenti diversi
    v_emittente  anagrafiche.emittenti_fiscali.id%TYPE;
    v_attuale    integer;   -- nudo: il riga_nr di quattro tabelle diverse
    v_sezione    smallint;  -- nudo: la sezione, calcolata
    v_motivi     jsonb;
    v_vicina     bigint;    -- nudo: l'id di una riga di quattro tabelle diverse
    v_nr_vicina  integer;   -- nudo: come v_attuale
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

    IF p_riga_id IS NULL OR p_riga_id <= 0 THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', v_chi, 'E_VALIDAZIONE',
            jsonb_build_object('campo', 'riga_id', 'p_riga_id', p_riga_id),
            NULL::uuid,
            'la riga (> 0) e'' obbligatoria');
    END IF;

    IF p_direzione IS NULL OR p_direzione NOT IN ('SU', 'GIU') THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite', v_chi, 'E_VALIDAZIONE',
            jsonb_build_object('campo', 'direzione', 'p_direzione', p_direzione),
            NULL::uuid,
            format('la direzione e'' SU o GIU, non %s', COALESCE(p_direzione, 'NULL')));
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

    -- 3) Il lucchetto della testata, poi la riga e la sua
    --    sezione: due scambi sullo stesso documento si mettono
    --    in fila, e la vicina si cerca sulle posizioni di adesso.
    EXECUTE format('SELECT 1 FROM %s WHERE id = $1 FOR NO KEY UPDATE', v_testate)
      USING v_testata_id;

    EXECUTE format('SELECT r.riga_nr, script.fn_riga_sezione_documento(r.articolo_id)
                      FROM %s r WHERE r.id = $1',
                   v_righe)
       INTO v_attuale, v_sezione
      USING p_riga_id;

    -- La capability: la stessa funzione che spegne la freccia.
    v_motivi := script.fn_check_documento_riga_scambiabile(
                    p_documento, v_testata_id, v_attuale, v_sezione, p_direzione);
    PERFORM script.fn_raise_primo_motivo_se_presente(
        'vendite', v_chi, v_motivi, NULL::text, NULL::uuid,
        jsonb_build_object('riga_id', p_riga_id));

    -- 4) La vicina e il suo posto; i due numeri si scambiano.
    v_vicina := script.fn_documento_riga_vicina(
                    p_documento, v_testata_id, v_attuale, v_sezione, p_direzione);

    EXECUTE format('SELECT r.riga_nr FROM %s r WHERE r.id = $1', v_righe)
       INTO v_nr_vicina
      USING v_vicina;

    PERFORM script.fn_righe_posizioni_applica(
        v_righe, v_testata_id,
        ARRAY[p_riga_id, v_vicina],
        ARRAY[v_nr_vicina, v_attuale]);

    RETURN v_nr_vicina;
END
$function$

COMMENT ON FUNCTION vendite.fn_documento_riga_scambia(p_documento character varying, p_riga_id bigint, p_direzione text)
IS 'Verbo: scambia una riga di un documento con la vicina sopra (p_direzione SU) o sotto (GIU) nell''ordine in cui il documento si mostra e si stampa, e restituisce il riga_nr finale della riga. La vicina e'' script.fn_documento_riga_vicina: stessa sezione (script.fn_riga_sezione_documento, gli oneri dopo gli articoli), riga_nr precedente o successivo, fra tutte le righe attive o no. I due riga_nr si scambiano, gli altri restano: i buchi della numerazione restano dove sono. p_documento e'' il codice della sorgente, da un elenco chiuso: PREVENTIVO, ORDINE_VENDITA, DDT_VENDITA, RESO_VENDITA. In testa il permesso TUTTO sull''oggetto del documento (script.fn_guard_livello) e il perimetro dell''emittente della testata: una riga fuori perimetro e'' una riga non trovata. Prende il lucchetto della testata, poi chiama script.fn_check_documento_riga_scambiabile, la stessa check che spegne le frecce nelle viste di dettaglio delle righe, e ne solleva il primo motivo: al bordo della sezione E_RIGA_SPOSTAMENTO_AL_BORDO. «Solo in bozza» lo dice il lucchetto delle righe che l''UPDATE attraversa. Scrive con script.fn_righe_posizioni_applica. SECURITY DEFINER, search_path fissato; le tabelle vengono dall''elenco chiuso. Solleva E_VALIDAZIONE, E_PERMESSO_NEGATO, E_PREVENTIVO_RIGA_NON_TROVATA, E_ORDINE_RIGA_NON_TROVATA, E_DDT_RIGA_NON_TROVATA, E_RESO_RIGA_NON_TROVATA, E_RIGA_SPOSTAMENTO_AL_BORDO, e dai trigger delle righe E_RIGA_DOC_NON_BOZZA.';
```

</div>

---
{% include-markdown "signature-core.md" %}
