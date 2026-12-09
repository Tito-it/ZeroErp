{% include-markdown "it/dbzero/vendite/manual/trgfn_fattura_satellite_guard_congelamento.md" %}
# ⚙️ Funzione `trgfn_fattura_satellite_guard_congelamento`

```sql
CREATE FUNCTION trgfn_fattura_satellite_guard_congelamento()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_fattura_satellite_guard_congelamento()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: la fattura e' un documento fiscale — superata la soglia
--        DRAFT/EMESSA i suoi SATELLITI (scadenze, indirizzi,
--        riepiloghi) sono uno snapshot e non si toccano piu', ne'
--        in scrittura ne' in cancellazione.
-- Uso:   BEFORE INSERT OR UPDATE OR DELETE FOR EACH ROW
--        EXECUTE FUNCTION ...('<colonna_fk_fattura>')
-- Parametrico perche' la stessa regola vale su piu' tabelle:
--   una funzione, N montaggi (piano C-11).
DECLARE
    v_fk_col      text := TG_ARGV[0];
    -- ⭐ Il CODICE ERRORE e' un argomento (D34). Senza, questa funzione
    --    poteva servire solo i satelliti «generici», e chi voleva un errore
    --    piu' preciso doveva scriversi una funzione tutta sua — che e'
    --    esattamente cio' che era successo con le righe di fattura.
    -- ⚠️ TG_ARGV fuori range da' NULL, non un errore: il COALESCE tiene il
    --    comportamento di chi monta il trigger con un argomento solo.
    v_codice      text := COALESCE(NULLIF(btrim(TG_ARGV[1]), ''),
                                  'E_FATTURA_SATELLITE_CONGELATO');
    v_row         jsonb;
    v_fattura_id  vendite.fatture.id%TYPE;
    v_riga_id     bigint;
    v_stato       config.stati_doc_fiscale.codice_interno%TYPE;
    v_congela config.stati_doc_fiscale.congela_fiscale%TYPE;
    v_condizione  text := NULLIF(btrim(TG_ARGV[2]), '');  -- nudo: un nome di colonna, dal montaggio
BEGIN
    -- Guard di montaggio: senza la colonna FK il trigger non sa
    -- quale fattura guardare. Errore esplicito, mai silenzio.
    IF v_fk_col IS NULL OR btrim(v_fk_col) = '' THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite',
            'trgfn_fattura_satellite_guard_congelamento',
            'E_PARAMETRO_INVALIDO',
            jsonb_build_object(
                'parametro', 'TG_ARGV[0]',
                'tabella',   TG_TABLE_NAME,
                'trigger',   TG_NAME),
            NULL::uuid,
            'TG_ARGV[0] (colonna FK verso vendite.fatture) obbligatorio'
        );
    END IF;

    -- La porta del reset del lotto: stesso BB degli altri guard
    -- della famiglia (GUC e proprietario). fn_cleanup_fatture_by_ids
    -- la apre solo mentre pulisce.
    IF vendite.fn_porta_reset_lotto_aperta(TG_RELID) THEN
        IF TG_OP = 'DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
    END IF;

    -- Riga come jsonb: e' cio' che rende la funzione indipendente
    -- dalla forma della tabella su cui e' montata.
    IF TG_OP = 'DELETE' THEN
        v_row := to_jsonb(OLD);
    ELSE
        v_row := to_jsonb(NEW);
    END IF;

    -- La condizione del montaggio (TG_ARGV[2]): il congelamento vale solo
    -- per le scritture in cui la colonna e' vera, prima o dopo.
    IF v_condizione IS NOT NULL THEN
        IF NOT (v_row ? v_condizione) THEN
            PERFORM script.fn_log_and_raise_error(
                'vendite',
                'trgfn_fattura_satellite_guard_congelamento',
                'E_PARAMETRO_INVALIDO',
                jsonb_build_object(
                    'parametro', 'TG_ARGV[2]',
                    'tabella',   TG_TABLE_NAME,
                    'trigger',   TG_NAME),
                NULL::uuid,
                format('TG_ARGV[2] (colonna della condizione) %s non esiste sulla riga', v_condizione)
            );
        END IF;

        IF NOT script.fn_doc_lock_condizione_vale(
                 v_condizione,
                 CASE WHEN TG_OP = 'UPDATE' THEN to_jsonb(OLD) END,
                 v_row) THEN
            IF TG_OP = 'DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
        END IF;
    END IF;

    v_fattura_id := NULLIF(v_row ->> v_fk_col, '')::bigint;
    v_riga_id    := NULLIF(v_row ->> 'id', '')::bigint;

    -- Riga non ancora agganciata a una fattura: non e' questo il
    -- guard che deve occuparsene.
    IF v_fattura_id IS NULL THEN
        IF TG_OP = 'DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
    END IF;

    -- Stato per codice_interno (immutabile), mai per codice.
    SELECT s.codice_interno, s.congela_fiscale
      INTO v_stato, v_congela
      FROM vendite.fatture f
      JOIN config.stati_doc_fiscale s ON s.id = f.stato_doc_fiscale_id
     WHERE f.id = v_fattura_id;

    -- Fattura senza stato — o gia' cancellata, che e' il caso
    -- della DELETE in cascata dalla testata: la riga padre non
    -- c'e' piu' quando i figli scattano. Fallire qui darebbe un
    -- errore fuorviante su un problema che sta altrove.
    IF v_stato IS NULL THEN
        IF TG_OP = 'DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
    END IF;

    -- ⭐ LA SOGLIA E' UN DATO, non una lista scritta qui (D33).
    --    Fino al 2026-08-30 questa funzione portava la propria copia di
    --    `NOT IN ('DRAFT','EMESSA')`. Erano OTTO copie della stessa frase,
    --    e `config.stati_doc_fiscale.congela_fiscale` era nata (I10) proprio
    --    per toglierle: era stata collegata a un solo lettore.
    -- ⚠️ Il comportamento NON cambia: verificato che sui sei stati esistenti
    --    colonna e lista dicono la stessa cosa. Cambia la SEDE, cioe' quante
    --    cose vanno toccate il giorno che il confine si sposta - da otto a una.
    -- ⚠️ E il trattamento dello STATO MANCANTE resta identico a prima: e' una
    --    decisione di questa funzione, non della soglia.
    -- ⚠️ Qui `v_congela` non puo' essere NULL: la colonna e' NOT NULL e il
    --    JOIN e' interno, quindi se lo stato non si risolve `v_stato` e' NULL e
    --    la funzione e' gia' uscita sopra, dal ramo che resta com'era.
    IF v_congela THEN
        PERFORM script.fn_log_and_raise_error(
            'vendite',
            'trgfn_fattura_satellite_guard_congelamento',
            v_codice,
            jsonb_build_object(
                'operazione', TG_OP,
                'tabella',    TG_TABLE_NAME,
                'fattura_id', v_fattura_id,
                'riga_id',    v_riga_id,
                'stato',      v_stato,
                'soglia',     'congela_fiscale'),
            NULL::uuid,
            v_fattura_id::text, v_stato, TG_TABLE_NAME
        );
    END IF;

    IF TG_OP = 'DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
END;
$function$

COMMENT ON FUNCTION vendite.trgfn_fattura_satellite_guard_congelamento()
IS 'Guard (BEFORE INSERT OR UPDATE OR DELETE) parametrico per i satelliti della fattura: oltre la soglia del congelamento (config.stati_doc_fiscale.congela_fiscale dello stato della fattura) il documento è uno snapshot fiscale e i suoi satelliti non si toccano più. TG_ARGV[0]: la colonna FK verso vendite.fatture (id sulla testata stessa); TG_ARGV[1] (opzionale): il codice del rifiuto, default E_FATTURA_SATELLITE_CONGELATO; TG_ARGV[2] (opzionale): la colonna booleana della condizione, per cui il congelamento vale solo per le scritture in cui è vera nella riga di prima o in quella dopo (script.fn_doc_lock_condizione_vale, la stessa dei lucchetti dei documenti). Le note della fattura la montano con in_stampa: le note da stampare sono ferme, quelle interne no, e non diventano da stampare. Una colonna FK o di condizione mancante è E_PARAMETRO_INVALIDO. Passa la porta del reset del lotto (vendite.fn_porta_reset_lotto_aperta: GUC zeroerp.maintenance_reset_lotto_draft e proprietario della tabella), che vendite.fn_cleanup_fatture_by_ids apre solo mentre pulisce. Esce in testa se la fattura non ha stato: è il caso della DELETE in CASCADE dalla testata, in cui la riga padre non esiste più quando i figli scattano. Valori del rifiuto: la fattura, lo stato, la tabella.';
```

</div>

---
{% include-markdown "signature-core.md" %}
