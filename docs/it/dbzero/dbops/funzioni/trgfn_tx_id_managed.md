{% include-markdown "it/dbzero/dbops/manual/trgfn_tx_id_managed.md" %}
# ⚙️ Funzione `trgfn_tx_id_managed`

```sql
CREATE FUNCTION trgfn_tx_id_managed()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION dbops.trgfn_tx_id_managed()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_bypass_enabled BOOLEAN := FALSE;
    v_session_tx_id     UUID;
    v_new_tx_id      UUID;
BEGIN
    -- =========================================================
    -- IL tx_id DI UNA RIGA E' LA TRANSAZIONE DELLA SUA ULTIMA SCRITTURA,
    -- come data_update e user_update: tutte le righe scritte nella stessa
    -- transazione, su qualunque tabella, portano lo stesso id.
    --
    -- Uscita in testa: un tx_id scritto dal chiamante si tiene, e allora
    -- non serve leggere config.parameters ne' toccare script.*. E' scritto
    -- dal chiamante quando e' valorizzato all'INSERT, o diverso dal vecchio
    -- all'UPDATE. La sessione remota del canale di log, che ha grant sul
    -- solo schema dbops, scrive soltanto INSERT col proprio tx_id: resta
    -- su questa uscita.
    --
    -- Un UPDATE che non cambia tx_id porta in NEW il valore di ieri: non
    -- esce, e riceve l'id della transazione in corso con la stessa regola
    -- di un INSERT senza tx_id (registro, bypass, sentinella). Un UPDATE
    -- che riscrive apposta lo stesso valore non si distingue da uno che
    -- non lo scrive.
    --
    -- ORDINE VINCOLANTE: la normalizzazione precede l'uscita, altrimenti
    -- un tx_id "stringa vuota" sfuggirebbe. Per una colonna UUID e' di
    -- fatto irraggiungibile, ma resta nella logica.
    -- =========================================================
    IF NEW.tx_id IS NOT NULL AND NEW.tx_id::text = '' THEN
      NEW.tx_id := NULL;
    END IF;

    IF NEW.tx_id IS NOT NULL
       AND (TG_OP = 'INSERT' OR NEW.tx_id IS DISTINCT FROM OLD.tx_id) THEN
      RETURN NEW;
    END IF;

    BEGIN
        SELECT default_value::BOOLEAN
          INTO v_bypass_enabled
          FROM config.parameters
        WHERE code = 'tx_id_bypass_enabled';

        -- Riga assente o valore NULL: SELECT INTO senza riga assegna NULL,
        -- non lascia il FALSE iniziale. Si avvisa e si prosegue col bypass
        -- spento: l'override di sessione (sotto) resta leggibile.
        IF v_bypass_enabled IS NULL THEN

            PERFORM script.fn_log_error_only(
                'database',
                'dbops.trgfn_tx_id_managed',
                'W_TXID_BYPASS_PARAMETRO_ASSENTE',
                jsonb_build_object(
                    'codice_parametro', 'tx_id_bypass_enabled',
                    'action', 'default bypass=false'
                ),
                  NULL::uuid,
                  'tx_id_bypass_enabled'
              );
            v_bypass_enabled := false;
        END IF;

    EXCEPTION WHEN OTHERS THEN

        PERFORM script.fn_log_and_raise_error(
            'database',
            'dbops.trgfn_tx_id_managed',
            'E_SQL_READ_TABLE',
            jsonb_build_object(
              'parameter', 'tx_id_bypass_enabled',
              'error', SQLERRM
            ),
            NULL::uuid,
            TG_TABLE_NAME::text,
            SQLERRM::text
        );
    END;

    IF NOT v_bypass_enabled THEN
        BEGIN
            v_bypass_enabled := current_setting('myapp.bypass_tx_id_check', TRUE)::BOOLEAN;
        EXCEPTION WHEN OTHERS THEN

            NULL;
        END;
    END IF;

    BEGIN
        v_session_tx_id := current_setting('dbops.tx_id', TRUE)::UUID;
    EXCEPTION WHEN OTHERS THEN
        v_session_tx_id := NULL;
    END;

    IF v_bypass_enabled THEN

        v_new_tx_id := COALESCE(v_session_tx_id, script.uuid_nil());

    ELSE
        IF v_session_tx_id IS NOT NULL THEN

            PERFORM 1
              FROM dbops.transaction_ids
            WHERE id = v_session_tx_id;
            IF FOUND THEN
                v_new_tx_id := v_session_tx_id;

            ELSE
                -- Caso C) id di sessione non presente nel registro.
                -- AVVERTE e prosegue con la sentinella: e' il comportamento che
                -- la guida descrive ("logga WARNING e assegna nil") e che il
                -- prefisso W_ promette. Prima qui si sollevava, quindi la riga
                -- uuid_nil() sotto era irraggiungibile e un id non registrato
                -- bloccava ogni scrittura tracciata.
                -- Vedi brief-db-coerenza-tx-id-non-registrato.md §4.2.
                -- NB dal 2026-07-24: questo ramo non viene piu' raggiunto dalle
                -- righe che portano gia' il proprio tx_id (uscita anticipata in
                -- testa). Resta la diagnosi di sessione: qualunque altra
                -- scrittura che lasci il tx_id vuoto la fa scattare lo stesso.
                PERFORM script.fn_log_error_only(
                    'database',
                    'dbops.trgfn_tx_id_managed',
                    'W_TXID_NOT_REGISTERED',
                    jsonb_build_object( 'tx_id', v_session_tx_id ),
                    NULL::uuid,
                    VARIADIC ARRAY[]::text[]
                );
                v_new_tx_id := script.uuid_nil();

            END IF;

        ELSE

            BEGIN

              v_new_tx_id := dbops.fn_get_or_create_session_tx_id();

            EXCEPTION WHEN OTHERS THEN

                PERFORM script.fn_log_and_raise_error(
                    'database',
                    'dbops.trgfn_tx_id_managed',
                    'E_TXID_GENERATION',
                    jsonb_build_object(
                      'error', SQLERRM
                    ) ,
                    NULL::uuid,
                    VARIADIC ARRAY[]::text[]
                );
                v_new_tx_id := script.uuid_nil();
            END;
        END IF;
    END IF;

    -- Qui si arriva con NEW.tx_id NULL, o con il valore vecchio di un
    -- UPDATE che non l'ha cambiato (vedi uscita in testa): in entrambi i
    -- casi lo si sostituisce.
    -- Il valore e' quello calcolato dai rami sopra, che hanno gia' letto la
    -- GUC dbops.tx_id (e l'hanno scartata se malformata o non registrata):
    -- rileggerla qui faceva vincere un id non registrato sulla sentinella.
    NEW.tx_id := COALESCE(v_new_tx_id, uuidv7());
  RETURN NEW;

END;
$function$

COMMENT ON FUNCTION dbops.trgfn_tx_id_managed()
IS 'Trigger function di audit: valorizza NEW.tx_id con la transazione dell''ultima scrittura della riga, come data_update e user_update, cosi'' che tutte le righe scritte nella stessa transazione portino lo stesso id. Un tx_id scritto dal chiamante si tiene: all''INSERT quando e'' valorizzato, all''UPDATE quando e'' diverso da quello che la riga aveva; in quei casi normalizza la stringa vuota e ritorna subito, senza leggere config.parameters ne'' script.*. Un UPDATE che non cambia tx_id riceve l''id della transazione in corso, con la stessa regola di un INSERT senza tx_id; un UPDATE che riscrive lo stesso valore non si distingue da uno che non lo scrive. Il valore si calcola cosi'': bypass a due livelli, il parametro config.parameters.tx_id_bypass_enabled e poi la GUC myapp.bypass_tx_id_check, che si legge sempre quando il parametro non accende il bypass; parametro assente o NULL vale spento e lascia W_TXID_BYPASS_PARAMETRO_ASSENTE nel log, senza fermare la scrittura. Col bypass: il tx_id di sessione (GUC dbops.tx_id) o script.uuid_nil(). Senza bypass: se la GUC dbops.tx_id e'' impostata, l''id deve esistere in dbops.transaction_ids, altrimenti avverte (W_TXID_NOT_REGISTERED) e assegna script.uuid_nil(); una GUC che non e'' un uuid vale assente; se la GUC e'' assente chiama dbops.fn_get_or_create_session_tx_id(), e se quella fallisce solleva E_TXID_GENERATION. Il valore assegnato e'' quello di questi rami, con uuidv7() come ripiego se resta NULL: la GUC non si rilegge alla fine. Una lettura del parametro che fallisce solleva E_SQL_READ_TABLE. Convenzione: E_ = errore bloccante, W_ = avviso scritto solo nel log.';
```

</div>

---
{% include-markdown "signature-core.md" %}
