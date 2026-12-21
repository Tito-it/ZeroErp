# ⚙️ Funzione `trgfn_registri_fatturazione_guard_forma_numero`

```sql
CREATE FUNCTION trgfn_registri_fatturazione_guard_forma_numero()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.trgfn_registri_fatturazione_guard_forma_numero()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public'
AS $function$
DECLARE
    -- ⛔ NUDI, e non per fretta: `v_motivi` e' il valore di ritorno di una
    --   fn_check_* (nessuna colonna dietro), e `v_campo` e' il NOME di una
    --   colonna e non il suo valore — la stessa ragione per cui
    --   script.fn_log_and_raise_error dichiara `v_campo text` e lo difende
    --   con un commento. Non c'e' niente da ancorare.
    v_motivi jsonb;
    v_campo  text;
BEGIN
    -- =========================================================
    -- Scopo:
    --   Rifiutare il cambio della FORMA DEL NUMERO — prefisso,
    --   suffisso, lunghezza_numero — su un registro che ha gia'
    --   consegnato almeno un numero.
    --
    -- ⛔ Perche': il contatore NON riparte quando cambia la
    --   forma, prosegue. Il documento successivo esce con una
    --   forma nuova e un numero che continua la serie vecchia, e
    --   nessun vincolo se ne accorge — la coppia (forma, numero)
    --   non e' vincolata da nessuna parte.
    --
    -- ⭐ §12.5.2: QUI NON C'E' IL PREDICATO. Il guard chiama
    --   script.fn_check_registro_forma_modificabile e solleva il
    --   codice del PRIMO motivo. Cosi' il rifiuto e il tooltip
    --   della maschera non «coincidono oggi»: non POSSONO
    --   divergere, perche' la regola sta scritta in un posto
    --   solo.
    -- =========================================================

    -- ⭐ Il no-op passa: `UPDATE OF` scatta quando lo statement
    --   NOMINA la colonna, anche a valore invariato. Confrontare
    --   i valori e' cio' che tiene il guard fuori dai piedi di un
    --   mirror CSV che riscrivesse queste colonne.
    IF NEW.prefisso         IS NOT DISTINCT FROM OLD.prefisso
       AND NEW.suffisso     IS NOT DISTINCT FROM OLD.suffisso
       AND NEW.lunghezza_numero IS NOT DISTINCT FROM OLD.lunghezza_numero
       -- ⭐ LA QUARTA COLONNA DELLA FORMA, dal 2026-09-08. `anno_nel_numero`
       --   cambia la stringa consegnata quanto le altre tre: un sezionale che
       --   la spegne dopo aver numerato porterebbe due forme con numeri
       --   consecutivi, che e' il difetto per cui questo guard esiste.
       -- ⚠️ NON BASTAVA allargare la clausola UPDATE OF del trigger: questo
       --   confronto e' il no-op, e senza la quarta riga vedeva «nessuna delle
       --   tre e' cambiata» e lasciava passare proprio il cambio nuovo.
       --   L'ha trovato il test 7 di test-anno-nel-numero-v1, non un
       --   ragionamento: allargare il trigger sembrava sufficiente.
       AND NEW.anno_nel_numero IS NOT DISTINCT FROM OLD.anno_nel_numero THEN
        RETURN NEW;
    END IF;

    -- ⭐ Le cifre nuove vanno alla check solo quando sono l'unica cosa
    --   della forma che cambia: la' l'aumento passa.
    v_motivi := script.fn_check_registro_forma_modificabile(
                    OLD.id,
                    CASE WHEN NEW.prefisso        IS NOT DISTINCT FROM OLD.prefisso
                          AND NEW.suffisso        IS NOT DISTINCT FROM OLD.suffisso
                          AND NEW.anno_nel_numero IS NOT DISTINCT FROM OLD.anno_nel_numero
                         THEN NEW.lunghezza_numero
                    END);

    -- Nessun motivo: il registro non ha ancora numerato, la forma
    -- si cambia liberamente.
    IF v_motivi IS NULL OR jsonb_array_length(v_motivi) = 0 THEN
        RETURN NEW;
    END IF;

    -- ⚠️ Il campo da accendere nel form e' il PRIMO che e'
    --   cambiato davvero, non uno fisso: l'operatore ne ha
    --   toccato uno, e mandarlo a correggerne un altro e' peggio
    --   che non dirglielo.
    -- ⛔ LA QUARTA COLONNA, dal 2026-09-08. Il no-op in testa ne confronta
    --   quattro da quando `anno_nel_numero` e' entrata nella forma, ma questo
    --   CASE ne conosceva TRE: cambiando SOLO anno_nel_numero si arrivava
    --   qui e il form accendeva `lunghezza_numero`, cioe' il campo sbagliato.
    --   Nessun test lo vedeva — asseriscono P0001, non il canale COLUMN.
    v_campo := CASE
        WHEN NEW.prefisso        IS DISTINCT FROM OLD.prefisso        THEN 'prefisso'
        WHEN NEW.suffisso        IS DISTINCT FROM OLD.suffisso        THEN 'suffisso'
        WHEN NEW.anno_nel_numero IS DISTINCT FROM OLD.anno_nel_numero THEN 'anno_nel_numero'
        ELSE 'lunghezza_numero'
    END;

    -- ⭐ La coda sta in un posto solo (20260908-17): quale motivo si solleva,
    --   come si spacchettano i valori e come si compone il contesto li decide
    --   l'helper. Qui resta la TESTA — quale check chiamare, su cosa.
    -- ⚠️ `NULL::uuid` e non NEW.tx_id: questo guard sta su un trigger `_a10_`
    --   che, confrontato per NOME INTERO, precede `..._gen_tx_id_ins_upd`
    --   ('a10' < 'gen'), quindi la transazione non e' ancora assegnata.
    PERFORM script.fn_raise_primo_motivo_se_presente(
        'vendite', 'trgfn_registri_fatturazione_guard_forma_numero',
        v_motivi,
        v_campo,
        NULL::uuid);

    -- ⭐ Ora RAGGIUNGIBILE, ed e' il ramo «passa»: l'helper tace quando la
    --   check non ha trovato nessun motivo.
    RETURN NEW;
END;
$function$

COMMENT ON FUNCTION vendite.trgfn_registri_fatturazione_guard_forma_numero()
IS 'Guard _a10_ su vendite.registri_fatturazione, BEFORE UPDATE della forma del numero: rifiuta il cambio di prefisso, suffisso, lunghezza_numero o anno_nel_numero su un registro che ha gia'' consegnato un numero. Ammette l''aumento delle cifre quando e'' l''unica cosa della forma che cambia. Il predicato non e'' qui: il guard chiama script.fn_check_registro_forma_modificabile e solleva il codice del primo motivo, cosi'' il rifiuto e il motivo che la maschera mostra non divergono. Confronta i valori e non le colonne nominate: un UPDATE che riscrive gli stessi valori passa. serie_default non e'' presidiata: cambiarla apre una serie nuova. Il contesto porta campo, la prima colonna della forma cambiata davvero, che accende il campo giusto nel form.';
```

</div>

---
{% include-markdown "signature-core.md" %}
