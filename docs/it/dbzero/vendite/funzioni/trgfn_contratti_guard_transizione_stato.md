{% include-markdown "it/dbzero/vendite/manual/trgfn_contratti_guard_transizione_stato.md" %}
# ⚙️ Funzione `trgfn_contratti_guard_transizione_stato`

```sql
CREATE FUNCTION trgfn_contratti_guard_transizione_stato()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_contratti_guard_transizione_stato()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: enforcement DB-first del grafo transizioni stato contratto.
--   La transizione (OLD.stato -> NEW.stato) e' ammessa solo se
--   presente e attiva in config.transizioni_stati_contratti (letto
--   dalla matrice, nessun grafo scritto qui: rev 2026-10-26,
--   20261026-04). Poi le condizioni dei passaggi:
--   ->CESSATO: valido_al valorizzata e arrivata (<= data operativa);
--   ->ATTIVO: prezzi autorizzati, indirizzi del cliente, righe
--   ammesse, nessun contratto vincolante sovrapposto.
-- Aggiornato 2026-05-12: check PENDING componenti.
-- Aggiornato 2026-05-14: no-retroattiva su cessazione manuale.
-- Aggiornato 2026-05-20: DRAFT->ANNULLATO ammessa.
-- Aggiornato 2026-09-24: il controllo del prezzo all'attivazione passa
--   dal building block script.fn_check_prezzi_autorizzati — righe E
--   componenti, PENDING E REJECTED (brief-db-preventivi-congelamento-
--   pricing, D-4/D-5).
-- Aggiornato 2026-10-11: ->ATTIVO solleva anche il primo motivo di
--   script.fn_check_indirizzi_documento_cliente — un indirizzo d'anagrafica
--   che non e' del cliente del contratto (brief-db-indirizzi-documento-
--   seguono-il-cliente, D-3).
-- Aggiornato 2026-10-20: ->ATTIVO solleva per ultimo il motivo di
--   script.fn_check_contratto_sovrapposto — un contratto vincolante
--   sovrapposto sulla quintupla dell'EXCLUDE (richiesta BE del 2026-10-19).
-- Aggiornato 2026-10-21: ->ATTIVO solleva, dopo gli indirizzi e prima del
--   sovrapposto, il primo motivo di script.fn_check_righe_documento — una
--   riga che la regola intera non ammette piu' (brief-db-offerta-emissione-
--   ed-erogazione §I.2, H-R4).
-- Aggiornato 2026-10-26 (20261026-04, brief-modello-documento-vendita
--   §11, Y-2): i passaggi dalla matrice; la cessazione chiede una data
--   arrivata a chiunque, la GUC app.cessazione_automatica e' ritirata.
--   La data passata la rifiuta il verbo della cessazione, che e'
--   l'unico a scriverla (vendite.fn_cessa_contratto).
-- rev 2026-11-14 (brief-db-stati-documento-dal-vocabolario, giro 6c): le
--   condizioni sul significato della destinazione, dal vocabolario: la
--   cessazione (colonna cessazione) e l'attivazione (colonna emissione).
--   Dove sopra si legge CESSATO o ATTIVO, vale lo stato che il vocabolario
--   marca.
DECLARE
    v_codice_da config.stati_doc_contratti.codice_interno%TYPE;
    v_codice_a  config.stati_doc_contratti.codice_interno%TYPE;
    -- Il significato della destinazione, dal vocabolario.
    v_emissione_a  config.stati_doc_contratti.emissione%TYPE;
    v_cessazione_a config.stati_doc_contratti.cessazione%TYPE;
    v_ammessa   boolean := false;
BEGIN
    SELECT
        max(CASE WHEN id = OLD.stato_doc_contratto_id THEN codice_interno END),
        max(CASE WHEN id = NEW.stato_doc_contratto_id THEN codice_interno END),
        bool_or(emissione)  FILTER (WHERE id = NEW.stato_doc_contratto_id),
        bool_or(cessazione) FILTER (WHERE id = NEW.stato_doc_contratto_id)
      INTO v_codice_da, v_codice_a, v_emissione_a, v_cessazione_a
      FROM config.stati_doc_contratti
     WHERE id IN (OLD.stato_doc_contratto_id, NEW.stato_doc_contratto_id);

    -- Regola 1: la transizione deve esistere ed essere attiva in matrice.
    SELECT EXISTS (
        SELECT 1
          FROM config.transizioni_stati_contratti t
         WHERE t.stato_da_id = OLD.stato_doc_contratto_id
           AND t.stato_a_id  = NEW.stato_doc_contratto_id
           AND t.attivo IS TRUE
    ) INTO v_ammessa;

    -- La cessazione: la data di fine c'e' ed e' arrivata. Una data
    -- futura e' una cessazione programmata (solo la data, dal verbo
    -- della cessazione): lo stato lo scrivera' il job, quando scade.
    IF v_ammessa AND v_cessazione_a THEN
        v_ammessa := NEW.valido_al IS NOT NULL
                     AND NEW.valido_al <= (SELECT script.fn_data_operativa());
    END IF;

    IF NOT v_ammessa THEN
        PERFORM script.fn_log_and_raise_error(
            'database', TG_NAME::text, 'E_CONTRATTO_STATO_TRANSIZIONE_INVALIDA',
            jsonb_build_object('contratto_id', NEW.id, 'numero', NEW.numero,
                'stato_da', v_codice_da, 'stato_a', v_codice_a,
                'valido_al', NEW.valido_al),
            NULL::uuid, NEW.id::text,
            coalesce(v_codice_da, 'NULL'),
            coalesce(v_codice_a,  'NULL'),
            coalesce(NEW.valido_al::text, 'NULL')
        );
    END IF;

    -- Prezzi non autorizzati (rev 2026-09-24): un contratto con un prezzo
    -- che nessuno ha autorizzato — in attesa o rifiutato, su righe o
    -- componenti BoM attivi — non si attiva (D-1, D-4).
    --
    -- ⭐ Il predicato e' il building block script.fn_check_prezzi_autorizzati,
    --   lo STESSO che fn_available_actions_contratto usa per spegnere
    --   «Attiva»: qui si solleva soltanto.
    -- ⚠️ Fino a questa revisione il controllo guardava i SOLI componenti
    --   PENDING: una riga con un prezzo in attesa, o un prezzo rifiutato,
    --   passavano. E sollevava E_COMPONENTE_PREZZO_PENDENTE, il codice del
    --   guard PER RIGA dei componenti — che resta suo.
    -- ⚠️ Sulla DESTINAZIONE: oggi ci si arriva solo da DRAFT (lo dice la
    --   matrice).
    IF v_emissione_a THEN
        PERFORM script.fn_raise_primo_motivo_se_presente(
            'database', TG_NAME::text,
            script.fn_check_prezzi_autorizzati('vendite.contratti'::regclass, NEW.id),
            NULL,
            NULL::uuid,
            jsonb_build_object(
                'contratto_id', NEW.id,
                'numero',       NEW.numero,
                'stato_da',     v_codice_da,
                'stato_a',      v_codice_a));
    END IF;

    -- Indirizzi del cliente (rev 2026-10-11, brief-db-indirizzi-documento-
    -- seguono-il-cliente, D-3 di Tid): il cliente del contratto (BA/istanza)
    -- si cambia in DRAFT, e un indirizzo d'anagrafica del cliente di prima, o
    -- di una fornitura che il contratto non ha piu', non si attiva.
    -- ⭐ Il predicato e' script.fn_check_indirizzi_documento_cliente, lo
    --   stesso che fn_available_actions_contratto somma per spegnere «Attiva»,
    --   dopo listino e prezzi: lo stesso ordine qui.
    IF v_emissione_a THEN
        PERFORM script.fn_raise_primo_motivo_se_presente(
            'database', TG_NAME::text,
            script.fn_check_indirizzi_documento_cliente('CONTRATTO', NEW.id),
            'tipo_indirizzo_id',
            NULL::uuid,
            jsonb_build_object(
                'contratto_id', NEW.id,
                'numero',       NEW.numero,
                'stato_da',     v_codice_da,
                'stato_a',      v_codice_a));
    END IF;

    -- Le righe (rev 2026-10-21, brief-db-offerta-emissione-ed-erogazione
    -- §I.2, H-R4): la regola di una riga dipende da dati che stanno fuori
    -- dalla riga (il listino operativo, il vocabolario del perimetro), e i
    -- guard di riga la giudicano solo quando la riga si scrive. Le righe gia'
    -- scritte le intercetta l'attivazione (R-6, A-5 di brief-db-articoli-
    -- ammessi-per-documento). In DRAFT le righe si correggono: nessuna uscita
    -- nuova serve.
    -- ⭐ Il predicato e' script.fn_check_righe_documento, lo stesso che
    --   fn_available_actions_contratto somma per spegnere «Attiva», dopo gli
    --   indirizzi: lo stesso ordine qui.
    IF v_emissione_a THEN
        PERFORM script.fn_raise_primo_motivo_se_presente(
            'database', TG_NAME::text,
            script.fn_check_righe_documento('CONTRATTO', NEW.id),
            'articolo_id',
            NULL::uuid,
            jsonb_build_object(
                'contratto_id', NEW.id,
                'numero',       NEW.numero,
                'stato_da',     v_codice_da,
                'stato_a',      v_codice_a));
    END IF;

    -- Contratto vincolante sovrapposto (rev 2026-10-20, richiesta BE del
    -- 2026-10-19): un periodo che si sovrappone a un contratto non in bozza e
    -- non abortito dello stesso cliente, punto di fornitura, utility e ambito
    -- non si attiva. Fin qui lo fermava solo l'EXCLUDE ex_contratti_no_overlap,
    -- con un 23P01 che non nomina il contratto in conflitto: l'EXCLUDE resta la
    -- difesa dura, il codice parlante arriva da qui.
    -- ⭐ Il predicato e' script.fn_check_contratto_sovrapposto, lo stesso che
    --   fn_available_actions_contratto somma per ultimo per spegnere «Attiva»:
    --   lo stesso ordine qui.
    -- ⚠️ La quintupla e' quella di NEW: un UPDATE che porta ad ATTIVO
    --   cambiando le date nella stessa istruzione si giudica sulle date nuove
    --   (la riga salvata e' ancora quella di ieri).
    -- ⚠️ Nessun campo: il rimedio sta nelle date o nell'altro contratto, non
    --   in un input solo.
    IF v_emissione_a THEN
        PERFORM script.fn_raise_primo_motivo_se_presente(
            'database', TG_NAME::text,
            script.fn_check_contratto_sovrapposto(
                NEW.billing_account_id, NEW.istanza_utility_id, NEW.utility_id,
                NEW.ambito, NEW.valido_dal, NEW.valido_al),
            NULL,
            NULL::uuid,
            jsonb_build_object(
                'contratto_id', NEW.id,
                'numero',       NEW.numero,
                'stato_da',     v_codice_da,
                'stato_a',      v_codice_a));
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION vendite.trgfn_contratti_guard_transizione_stato()
IS 'Trigger function (BEFORE UPDATE dello stato di vendite.contratti): giudica il passaggio. Il passaggio esiste attivo in config.transizioni_stati_contratti; verso lo stato di cessazione (la colonna cessazione del vocabolario) la data di fine c''e'' ed e'' arrivata (valido_al <= data operativa); altrimenti E_CONTRATTO_STATO_TRANSIZIONE_INVALIDA. Una data futura e'' una cessazione programmata: la scrive il verbo vendite.fn_cessa_contratto, e lo stato lo porta il job quando scade. Verso lo stato di emissione (l''attivazione, la colonna emissione) solleva il primo motivo, in quest''ordine: script.fn_check_prezzi_autorizzati (righe e componenti BoM attivi col prezzo in attesa o rifiutato), script.fn_check_indirizzi_documento_cliente (un indirizzo d''anagrafica che non e'' del cliente), script.fn_check_righe_documento (una riga che la regola intera non ammette piu''), script.fn_check_contratto_sovrapposto (un contratto vincolante sovrapposto sulla quintupla dell''EXCLUDE ex_contratti_no_overlap, giudicata sui valori di NEW). I codici degli stati vanno nel contesto degli errori. Sono gli stessi predicati, nello stesso ordine, che script.fn_available_actions_contratto somma per spegnere i pulsanti; il listino all''attivazione lo giudica vendite.trgfn_contratti_freeze_listino_versione.';
```

</div>

---
{% include-markdown "signature-core.md" %}
