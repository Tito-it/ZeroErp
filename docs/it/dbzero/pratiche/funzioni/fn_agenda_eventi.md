{% include-markdown "it/dbzero/pratiche/manual/fn_agenda_eventi.md" %}
# ⚙️ Funzione `fn_agenda_eventi`

```sql
CREATE FUNCTION fn_agenda_eventi(p_dal date, p_al date, p_vista text)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION pratiche.fn_agenda_eventi(p_dal date, p_al date, p_vista text DEFAULT 'PERSONALE'::text)
 RETURNS TABLE(evento_uid uuid, giorno date, titolo text, note text, giornata_intera boolean, inizio timestamp with time zone, fine timestamp with time zone, giorno_dal date, giorno_al date, mio boolean, proprietario text, visibilita text, reparto text, emittente_fiscale_id bigint, emittente_ragione_sociale text, collegato_tipo text, collegato_leggibile boolean, collegato_id bigint, collegato_codice text, collegato_descrizione text, collegato_soggetto_id uuid, ripeti_unita text, ripeti_ogni integer, ripeti_giorni integer[], ripeti_fino_al date, serie_inizio timestamp with time zone, serie_fine timestamp with time zone, serie_giorno_dal date, serie_giorno_al date)
 LANGUAGE plpgsql
 STABLE ROWS 50
AS $function$
DECLARE
    v_chi CONSTANT text := 'pratiche.fn_agenda_eventi';
    v_max_giorni CONSTANT integer := 366;  -- un anno di calendario: nessuna colonna
    v_ctx           record;
    v_legge_clienti boolean;  -- un permesso risolto: nessuna colonna
BEGIN
    -- Scopo: gli eventi che chi guarda puo' leggere e che toccano almeno un
    --   giorno fra p_dal e p_al, una riga per occorrenza, in ordine.
    SELECT * INTO STRICT v_ctx FROM pratiche.fn_agenda_contesto(p_vista);

    IF (p_al >= p_dal AND p_dal >= DATE '0002-01-01' AND p_al < DATE '9999-12-31'
        AND p_al - p_dal < v_max_giorni) IS NOT TRUE THEN
        PERFORM script.fn_log_and_raise_error(
            'pratiche', v_chi, 'E_PARAMETRO_INVALIDO',
            jsonb_build_object('campo', 'al', 'dal', p_dal, 'al', p_al, 'max_giorni', v_max_giorni),
            NULL::uuid,
            'il periodo degli eventi: dal primo all''ultimo giorno, al massimo un anno');
    END IF;

    v_legge_clienti := script.fn_livello_arriva_al_minimo(
        script.fn_resolve_livello_oggetto(v_ctx.auth_user_id, 'anagrafiche', 'cliente', 'anagrafiche'),
        'LETTURA'::config.livello_accesso);

    RETURN QUERY
    WITH ev AS MATERIALIZED (
        SELECT e.*,
               e.proprietario_auth_user_id = v_ctx.auth_user_id AS e_mio,
               e.inizio AT TIME ZONE e.fuso                     AS ora_inizio,
               e.fine AT TIME ZONE e.fuso                       AS ora_fine,
               coalesce(e.giorno_dal, (e.inizio AT TIME ZONE e.fuso)::date) AS primo,
               -- La fine e' esclusa: chi finisce a mezzanotte non tocca il giorno dopo.
               coalesce(e.giorno_al,
                        ((e.fine AT TIME ZONE e.fuso) - interval '1 microsecond')::date) AS ultimo
          FROM pratiche.eventi_agenda e
         WHERE NOT v_ctx.di_reparto OR e.visibilita = 'REPARTO'
    ),
    occ AS MATERIALIZED (
        SELECT ev.*, o.giorno AS o_giorno,
               -- La prima occorrenza ha gli istanti scritti; le altre la stessa ora sull'orologio.
               CASE WHEN o.giorno = ev.primo THEN ev.inizio
                    ELSE (o.giorno + ev.ora_inizio::time) AT TIME ZONE ev.fuso END AS o_inizio,
               CASE WHEN o.giorno = ev.primo THEN ev.fine
                    ELSE (o.giorno + ev.ora_inizio::time + (ev.ora_fine - ev.ora_inizio)) AT TIME ZONE ev.fuso
               END AS o_fine
          FROM ev
         CROSS JOIN LATERAL pratiche.fn_evento_occorrenze(
                   ev.primo, ev.ripeti_unita, ev.ripeti_ogni, ev.ripeti_giorni, ev.ripeti_fino_al,
                   p_dal - (ev.ultimo - ev.primo), p_al) o
         WHERE o.giorno <> ALL (ev.date_saltate)
    ),
    prat AS MATERIALIZED (
        SELECT p.id, p.codice, p.descrizione, p.soggetto_id
          FROM pratiche.pratiche p
         WHERE v_ctx.legge_attivita
           AND p.id = ANY (ARRAY(SELECT occ.pratica_id FROM occ))
    ),
    conti AS MATERIALIZED (
        SELECT ba.id, ba.codice, ba.soggetto_ruolo_id
          FROM anagrafiche.billing_account ba
         WHERE v_legge_clienti
           AND ba.id = ANY (ARRAY(SELECT occ.billing_account_id FROM occ))
    )
    SELECT o.uid, o.o_giorno, o.titolo, o.note,
           o.giorno_dal IS NOT NULL,
           o.o_inizio,
           -- Nella notte del cambio dell'ora la fine calcolata puo' cadere prima dell'inizio.
           greatest(o.o_fine, o.o_inizio),
           CASE WHEN o.giorno_dal IS NOT NULL THEN o.o_giorno END,
           CASE WHEN o.giorno_dal IS NOT NULL THEN o.o_giorno + (o.giorno_al - o.giorno_dal) END,
           o.e_mio,
           script.fn_denominazione_della_credenziale(o.proprietario_auth_user_id),
           o.visibilita, uo.descrizione,
           ef.id, se.ragione_sociale_completa,
           CASE WHEN o.billing_account_id IS NOT NULL THEN 'CLIENTE'
                WHEN o.pratica_id IS NOT NULL THEN 'PRATICA' END,
           CASE WHEN num_nonnulls(o.billing_account_id, o.pratica_id) > 0
                THEN num_nonnulls(c.id, p.id) > 0 END,
           -- Il proprietario riceve sempre l'id: salvando l'evento lo rimanda, e senza lo perderebbe.
           CASE WHEN o.e_mio THEN coalesce(o.billing_account_id, o.pratica_id)
                ELSE coalesce(c.id, p.id) END,
           coalesce(c.codice::text, p.codice),
           CASE WHEN c.id IS NOT NULL THEN sc.ragione_sociale_completa ELSE p.descrizione END,
           coalesce(sc.id, p.soggetto_id),
           o.ripeti_unita, o.ripeti_ogni, o.ripeti_giorni, o.ripeti_fino_al,
           o.inizio, o.fine, o.giorno_dal, o.giorno_al
      FROM occ o
      LEFT JOIN config.unita_organizzative uo ON uo.id = o.unita_organizzativa_id
      LEFT JOIN anagrafiche.emittenti_fiscali ef ON ef.soggetto_ruolo_id = o.emittente_soggetto_ruolo_id
      LEFT JOIN anagrafiche.soggetti_ruoli sre ON sre.id = ef.soggetto_ruolo_id
      LEFT JOIN anagrafiche.soggetti se ON se.id = sre.soggetto_id
      LEFT JOIN prat p ON p.id = o.pratica_id
      LEFT JOIN conti c ON c.id = o.billing_account_id
      LEFT JOIN anagrafiche.soggetti_ruoli src ON src.id = c.soggetto_ruolo_id
      LEFT JOIN anagrafiche.soggetti sc ON sc.id = src.soggetto_id
     ORDER BY o.o_giorno, o.o_inizio NULLS FIRST, o.titolo, o.id;
END;
$function$

COMMENT ON FUNCTION pratiche.fn_agenda_eventi(p_dal date, p_al date, p_vista text)
IS 'Gli eventi dell''agenda che toccano almeno un giorno fra p_dal e p_al, compresi, al massimo un anno: una riga per occorrenza, senza le date saltate, in ordine di giorno, prima quelli a giornata intera e poi per ora. p_vista PERSONALE: i propri e quelli condivisi con chi guarda. REPARTO: i soli condivisi che chi guarda puo'' leggere; chiede l''azione vedi_agenda_reparto. giorno e'' quello in cui l''occorrenza comincia, e la chiave per saltarla (pratiche.fn_salta_data_evento_agenda). inizio e fine, o giorno_dal e giorno_al, sono dell''occorrenza; serie_* sono quelli scritti sull''evento, da rimandare a pratiche.fn_salva_evento_agenda. Le occorrenze tengono la stessa ora sull''orologio nel fuso dell''evento. mio: l''ha creato chi guarda, il solo che lo cambia. collegato_tipo: CLIENTE (il conto cliente) o PRATICA. collegato_leggibile falso: il collegamento c''e'' ma chi guarda non puo'' leggerlo (permesso, azienda o pratica riservata), e codice e descrizione restano vuoti; l''id lo riceve solo il proprietario. Rifiuti: E_PARAMETRO_INVALIDO sul periodo, piu'' quelli di pratiche.fn_agenda_contesto. Non entra nei conteggi: un evento non scade. Non chiede l''area pratiche. STABLE, INVOKER: quali eventi si leggono lo decide la row level security.';
```

</div>

---
{% include-markdown "signature-core.md" %}
