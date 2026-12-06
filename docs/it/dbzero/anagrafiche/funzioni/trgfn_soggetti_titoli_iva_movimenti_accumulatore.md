{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_soggetti_titoli_iva_movimenti_accumulatore.md" %}
# ⚙️ Funzione `trgfn_soggetti_titoli_iva_movimenti_accumulatore`

```sql
CREATE FUNCTION trgfn_soggetti_titoli_iva_movimenti_accumulatore()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_soggetti_titoli_iva_movimenti_accumulatore()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: riportare anagrafiche.soggetti_titoli_iva.imponibile_utilizzato
--   alla SOMMA del registro dei movimenti, dopo ogni scrittura sul
--   registro. E' cio' che rende vera la promessa di D5 — il valore
--   e' memorizzato (P3) ma non puo' mentire, perche' nessuno lo
--   scrive a mano. Rifiuta il conto sotto zero, che nessuna lettura
--   del dominio ammette.
--   Brief: brief-db-be-iva-risolutore-e-regime-cliente, I7 / D5;
--   il lucchetto: brief-db-titoli-iva-restituzione-plafond §5.3 (V-2).
DECLARE
    -- ⚠️ Array e non due scalari: un UPDATE che sposta un movimento
    --   da un titolo a un altro deve ricalcolarli ENTRAMBI, o il
    --   titolo abbandonato resta con la somma di prima — un plafond
    --   consumato da un movimento che non e' piu' suo.
    v_titoli    anagrafiche.soggetti_titoli_iva_movimenti.titolo_iva_id%TYPE[] := '{}';
    v_titolo_id anagrafiche.soggetti_titoli_iva_movimenti.titolo_iva_id%TYPE;
    v_somma     anagrafiche.soggetti_titoli_iva.imponibile_utilizzato%TYPE;
    v_tipo_descr config.tipi_titolo_iva.descrizione%TYPE;
BEGIN
    IF TG_OP <> 'INSERT' THEN
        v_titoli := v_titoli || OLD.titolo_iva_id;
    END IF;
    IF TG_OP <> 'DELETE' THEN
        v_titoli := v_titoli || NEW.titolo_iva_id;
    END IF;

    -- Un UPDATE che NON cambia il titolo mette due volte lo stesso
    -- id: senza questa riga il ricalcolo girerebbe due volte con
    -- lo stesso esito, che non e' un errore ma e' lavoro buttato.
    -- ⚠️ In ordine di id: i titoli si prendono sotto lucchetto qui
    --   sotto, e due transazioni che ne toccano due li prendono nello
    --   stesso ordine, come le madri.
    v_titoli := ARRAY(SELECT DISTINCT x.id
                        FROM unnest(v_titoli) AS x(id)
                       ORDER BY x.id);

    FOREACH v_titolo_id IN ARRAY v_titoli
    LOOP
        -- ⭐ IL LUCCHETTO sul titolo, PRIMA di sommare (D15-bis, lo
        --   stesso delle madri). Senza, chi scrive il registro fuori dalle
        --   madri (una forzatura, un annullo) e corre accanto a un'altra
        --   scrittura sullo stesso titolo somma senza le righe dell'altra,
        --   aspetta la riga del titolo e poi ci scrive una somma vecchia.
        --   Preso il lucchetto, la SELECT qui sotto e' un'istruzione nuova
        --   e vede le righe di chi ha appena chiuso.
        PERFORM 1
           FROM anagrafiche.soggetti_titoli_iva t
          WHERE t.id = v_titolo_id
            FOR UPDATE;

        -- ⚠️ COALESCE: senza movimenti la somma e' NULL, e la
        --   colonna e' NOT NULL. L'ultimo movimento cancellato
        --   deve riportare il titolo a zero, non farlo esplodere.
        SELECT COALESCE(SUM(m.imponibile), 0)
          INTO v_somma
          FROM anagrafiche.soggetti_titoli_iva_movimenti m
         WHERE m.titolo_iva_id = v_titolo_id;

        IF v_somma < 0 THEN
            SELECT tt.descrizione
              INTO v_tipo_descr
              FROM anagrafiche.soggetti_titoli_iva t
              JOIN config.tipi_titolo_iva tt ON tt.id = t.tipo_titolo_iva_id
             WHERE t.id = v_titolo_id;

            PERFORM script.fn_log_and_raise_error(
                'anagrafiche', 'trgfn_soggetti_titoli_iva_movimenti_accumulatore',
                'E_TITOLO_IVA_UTILIZZATO_NEGATIVO',
                jsonb_build_object('campo', 'imponibile',
                                   'titolo_iva_id', v_titolo_id,
                                   'somma', v_somma),
                -- ⚠️ tx_id NULL: e' la transazione in corso a parlare. Il
                --   tx_id della riga e' la sua scrittura, non l'errore
                --   (linee-guida-sql §5).
                NULL::uuid,
                -- ⚠️ Nel VARIADIC il tipo di titolo e l'importo che
                --   una persona legge, mai il nome della colonna.
                COALESCE(v_tipo_descr, ''),
                to_char(v_somma, 'FM999G999G990D00'));
        END IF;

        UPDATE anagrafiche.soggetti_titoli_iva t
           SET imponibile_utilizzato = v_somma
         WHERE t.id = v_titolo_id
           AND t.imponibile_utilizzato IS DISTINCT FROM v_somma;
    END LOOP;

    RETURN NULL;   -- AFTER trigger: il valore di ritorno e' ignorato
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_soggetti_titoli_iva_movimenti_accumulatore()
IS 'Riporta anagrafiche.soggetti_titoli_iva.imponibile_utilizzato alla SOMMA del registro dei movimenti dopo ogni scrittura sul registro. ⭐ Il valore e'' memorizzato ma non puo'' mentire: nessuno lo scrive a mano (lo vieta trg_soggetti_titoli_iva_a10_guard_utilizzato_ins_upd, che lascia passare solo la somma), e una correzione e'' una FORZATURA, cioe'' una riga con motivo, autore e data. ⭐ Prende il titolo FOR UPDATE prima di sommare, in ordine di id, lo stesso lucchetto delle madri: chi scrive il registro fuori dalle madri (una forzatura, un annullo) non somma senza le righe di una transazione concorrente e non scrive una somma vecchia, che il guard del plafond usato rifiuterebbe. ⚠️ RICALCOLA dalla somma invece di sommare un delta: un accumulatore incrementale va fuori sincrono al primo UPDATE dell''importo, al primo DELETE, al primo movimento spostato — il ricalcolo non ha casi. 🔴 E ricalcola DUE titoli quando un UPDATE sposta un movimento: il titolo abbandonato non resta con la somma di prima. ⛔ Il conto sotto zero si rifiuta QUI con E_TITOLO_IVA_UTILIZZATO_NEGATIVO e non con un CHECK sulla colonna: la colonna la scrive questo trigger, quindi un 23514 sarebbe un errore muto sollevato dentro un trigger su una tabella diversa da quella che l''operatore stava toccando. ⛔ Il TETTO invece non si controlla qui, ed e'' una decisione: sulle fatture il caso non si presenta (la spezzatura la calcola anagrafiche.fn_consuma_plafond_titolo_iva_righe, sotto un lock sul titolo; le note di credito restituiscono entro i tetti di anagrafiche.fn_restituisci_plafond_nota_credito), e sulle forzature un superamento e'' un''informazione sul mondo — impedire di scriverlo impedirebbe di accorgersene. Il titolo sfondato lo mostra la lista dei titoli sfondati del backend.';
```

</div>

---
{% include-markdown "signature-core.md" %}
