{% include-markdown "it/dbzero/pagamenti/manual/fn_modifica_distinta.md" %}
# ⚙️ Funzione `fn_modifica_distinta`

```sql
CREATE FUNCTION fn_modifica_distinta(p_contabile_id bigint, p_dati jsonb)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pagamenti.fn_modifica_distinta(p_contabile_id bigint, p_dati jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'pg_temp'
AS $function$
-- Scopo: il gesto «modifica la testata» dell'operatore, dentro il suo
--   perimetro: il delta p_dati sulle colonne che compila. Ritorna la riga
--   (l'id e le colonne modificabili).
DECLARE
    v_utente       config.user_override_aree.auth_user_id%TYPE;
    -- NUDO di proposito: nomi di colonna, nessuna colonna di cui sia il riflesso.
    v_ammesse      text[] := ARRAY['data_contabile', 'data_registrazione',
                                   'ente_incasso_id', 'importo_dichiarato'];
    v_codice       pagamenti.vendite_contabili.codice%TYPE;
    v_origine      pagamenti.vendite_contabili.origine%TYPE;
    v_stato        pagamenti.vendite_contabili_stati.descrizione%TYPE;
    v_finale       pagamenti.vendite_contabili_stati.is_final%TYPE;
    v_registrabile pagamenti.vendite_contabili_stati.is_registrabile%TYPE;
    v_trovata      boolean;
    v_riga         jsonb;
BEGIN
    -- 0) Il permesso, lo stesso degli altri verbi della distinta.
    v_utente := script.fn_utente_di_sessione('pagamenti.fn_modifica_distinta');
    PERFORM script.fn_guard_livello_area(v_utente, 'pagamenti', 'TUTTO');

    -- 1) Le colonne: solo quelle che l'operatore compila.
    PERFORM script.fn_guard_campi_ammessi(
        p_dati, v_ammesse,
        'database', 'pagamenti.fn_modifica_distinta',
        jsonb_build_object('contabile_id', p_contabile_id));

    -- 2) La distinta, bloccata, nel perimetro di chi agisce: «non esiste»
    --    e «non e' tua» rispondono uguale.
    -- La riga si blocca da sola, poi si legge lo stato: in una frase sola, dopo
    -- un'attesa, il join cercherebbe ancora lo stato di prima e non troverebbe
    -- piu' la riga («non esiste» al posto del motivo vero).
    PERFORM 1
       FROM pagamenti.vendite_contabili c
      WHERE c.id = p_contabile_id
        FOR UPDATE;
    v_trovata := FOUND;

    IF NOT v_trovata
       OR NOT COALESCE(script.fn_check_user_emittente_scope(
              v_utente,
              script.fn_resolve_emittente_fiscale_id('contabile', p_contabile_id)),
              false) THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_modifica_distinta',
            'E_CONTABILE_NON_TROVATA',
            jsonb_build_object('contabile_id', p_contabile_id),
            NULL::uuid,
            COALESCE(p_contabile_id::text, '(nessuna)'));
    END IF;

    SELECT c.codice, c.origine, s.descrizione, s.is_final, s.is_registrabile
      INTO v_codice, v_origine, v_stato, v_finale, v_registrabile
      FROM pagamenti.vendite_contabili c
      JOIN pagamenti.vendite_contabili_stati s ON s.id = c.stato_id
     WHERE c.id = p_contabile_id;

    -- 3) Si modifica la bozza di una distinta manuale: ne' finale ne'
    --    registrabile. Lo dice il catalogo, non il letterale dello stato.
    IF v_origine IS DISTINCT FROM 'MANUALE'
       OR v_finale IS TRUE
       OR v_registrabile IS TRUE THEN
        PERFORM script.fn_log_and_raise_error(
            'database', 'pagamenti.fn_modifica_distinta',
            'E_CONTABILE_NON_MODIFICABILE',
            jsonb_build_object(
                'contabile_id', p_contabile_id,
                'codice',       v_codice,
                'origine',      v_origine,
                'stato',        v_stato),
            NULL::uuid,
            v_codice,
            CASE WHEN v_origine IS DISTINCT FROM 'MANUALE'
                 THEN 'non e'' compilata a mano'
                 ELSE 'e'' ' || lower(v_stato)
            END);
    END IF;

    -- 4) Il delta. Lucchetti, anno, canale e perimetro li giudicano i
    --    trigger della tabella.
    v_riga := script.fn_scrivi_riga_da_jsonb(
                  'pagamenti.vendite_contabili'::regclass, p_dati,
                  jsonb_build_object('id', p_contabile_id));

    RETURN (SELECT jsonb_object_agg(e.key, e.value)
              FROM jsonb_each(v_riga) AS e
             WHERE e.key = 'id' OR e.key = ANY (v_ammesse));
END;
$function$

COMMENT ON FUNCTION pagamenti.fn_modifica_distinta(p_contabile_id bigint, p_dati jsonb)
IS 'VERBO: il gesto «modifica la testata della distinta». Prima riga script.fn_guard_livello_area(utente, pagamenti, TUTTO): sotto il livello, o senza utente, E_PERMESSO_NEGATO. In p_dati il delta sulle colonne che l''operatore compila: data_contabile, data_registrazione (la data di lavoro), ente_incasso_id, importo_dichiarato; una colonna diversa e'' E_CAMPO_NON_AMMESSO (script.fn_guard_campi_ammessi), le assenti restano. La distinta inesistente o fuori perimetro risponde E_CONTABILE_NON_TROVATA. Si modifica solo una distinta MANUALE in uno stato ne'' finale ne'' registrabile (la bozza), altrimenti E_CONTABILE_NON_MODIFICABILE. La data contabile resta nell''anno del registro (E_CONTABILE_ANNO_IMMUTABILE), il canale deve appartenere al centro e all''azienda della distinta: lo dicono i trigger della tabella. Ritorna l''id e le colonne modificabili della riga scritta. SECURITY DEFINER del proprietario, search_path bloccato.';
```

</div>

---
{% include-markdown "signature-core.md" %}
