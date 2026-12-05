{% include-markdown "it/dbzero/anagrafiche/manual/trgfn_emittenti_fiscali_guard_codice_forma.md" %}
# ⚙️ Funzione `trgfn_emittenti_fiscali_guard_codice_forma`

```sql
CREATE FUNCTION trgfn_emittenti_fiscali_guard_codice_forma()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.trgfn_emittenti_fiscali_guard_codice_forma()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    -- text, non anagrafiche.emittenti_fiscali.codice%TYPE: la sigla
    -- normalizzata puo' superare la colonna, e va giudicata qui.
    v_codice text;
BEGIN
    -- =========================================================
    -- Scopo:
    --   La sigla dell'emittente e' fatta di MAIUSCOLE e CIFRE,
    --   da 2 a 10 caratteri. Qui si giudica e si solleva la
    --   frase; la rete e' il CHECK di tabella.
    --
    -- ⛔ Perche' serve: quella sigla sta DENTRO il codice
    --   commessa (CMM-<sigla>-<anno>-<9 cifre>), che si legge
    --   separando sul trattino. Una sigla col trattino dentro
    --   rompe la lettura, e il difetto e' MUTO — nessun
    --   duplicato, nessun errore, solo codici illeggibili.
    --
    -- ⭐ Il maiuscolo non lo alza questo trigger: lo alza la forma
    --   dell'automazione CODICE_MAIUSCOLO (script.trgfn_codice_maiuscolo,
    --   passaggio forma, fase a01), prima del lucchetto di colonna e
    --   prima di qui. Questo guard giudica e basta, in fase a10:
    --   l'immutabilita' della sigla (a03) parla prima di lui.
    -- =========================================================

    -- ⚠️ Si giudica la forma canonica, non il valore cosi' com'e':
    --   la forma a01 lascia com'e' una sigla che in maiuscolo non
    --   ci sta nella colonna (ß -> SS), e anche quella va detta con
    --   questa frase, non col CHECK (23514) ne' col 22001.
    v_codice := COALESCE(script.fn_codice_normalizzato(NEW.codice), '');

    -- ⛔ Il resto NON si aggiusta in silenzio. Togliere il
    --   trattino da `AC-ME` darebbe `ACME`, cioe' un
    --   identificatore che la persona non ha scritto — e un
    --   identificatore e' una scelta, non un campo da correggere
    --   di nascosto.
    IF v_codice !~ '^[A-Z0-9]{2,10}$' THEN
        PERFORM script.fn_log_and_raise_error(
            'anagrafiche',
            'trgfn_emittenti_fiscali_guard_codice_forma',
            'E_EMITTENTE_CODICE_FORMA_NON_VALIDA',
            jsonb_build_object(
                'campo',  'codice',
                'codice', v_codice),
            NULL::uuid,
            v_codice);
    END IF;

    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION anagrafiche.trgfn_emittenti_fiscali_guard_codice_forma()
IS 'Guard BEFORE INSERT / UPDATE OF codice su anagrafiche.emittenti_fiscali, fase a10: la sigla e'' fatta di MAIUSCOLE e CIFRE, da 2 a 10 caratteri, e su tutto il resto solleva E_EMITTENTE_CODICE_FORMA_NON_VALIDA. Giudica e non scrive. ⛔ PERCHE'' ESISTE: la sigla sta DENTRO il codice commessa — CMM-<sigla>-<anno>-<9 cifre> — che si legge separando sul trattino, e una sigla che contiene un trattino produce cinque pezzi invece di quattro. Il difetto sarebbe MUTO: uq_commesse_codice regge, nessun duplicato e nessun errore — cambia solo che quell''emittente ha codici illeggibili PER SEMPRE, perche'' il codice e'' immutabile. ⭐ IL MAIUSCOLO NON SI RIFIUTA: `acme` diventa `ACME`, ma lo alza la forma dell''automazione CODICE_MAIUSCOLO (script.trgfn_codice_maiuscolo, passaggio forma, fase a01), prima del lucchetto di colonna e prima di questo guard: la regola della forma ha una sede. Qui si giudica la forma canonica (script.fn_codice_normalizzato), perche'' la forma a01 lascia com''e'' una sigla che in maiuscolo non ci sta nella colonna (varchar(32)), e anche quella va detta con questa frase e non col CHECK (23514) o col 22001. ⛔ IL TRATTINO INVECE SI RIFIUTA e non si toglie in silenzio: una sigla e'' una SCELTA, non un campo da correggere di nascosto. ⭐ FASE a10, DOPO L''IMMUTABILITA'': un UPDATE che cambia una sigla scritta male riceve E_CODICE_NON_MODIFICABILE dal lucchetto di colonna (a03), non la frase della forma: se una cosa non si puo'' cambiare, dire che il valore nuovo era sbagliato manda l''operatore a correggere la cosa sbagliata. ⚠️ DUE PRESIDI SULLA STESSA REGOLA, deliberatamente: chk_emittenti_fiscali_codice_forma e'' la RETE — nessuno la aggira, nemmeno uno script di manutenzione con la porta del lucchetto — e questo guard e'' la FRASE. ⛔ Il guard va tenuto IDENTICO o piu'' stretto del CHECK: se dissentono vince il CHECK, e il guard diventa una promessa che il database non mantiene. ⚠️ Montato anche su UPDATE OF codice benche'' il codice sia immutabile: il lucchetto si apre con la porta di manutenzione zeroerp.allow_lock_columns_override, e un guard sul solo INSERT lascerebbe senza controllo quella via. ⛔ Il codice e'' DATO_ERRATO e non TECNICO: la sigla la scrive una persona in una maschera di configurazione, quindi nel contesto ci va la chiave `campo`.';
```

</div>

---
{% include-markdown "signature-core.md" %}
