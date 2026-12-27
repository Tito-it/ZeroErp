{% include-markdown "it/dbzero/catalogo/manual/trgfn_articoli_componenti_guard_chiusura.md" %}
# ⚙️ Funzione `trgfn_articoli_componenti_guard_chiusura`

```sql
CREATE FUNCTION trgfn_articoli_componenti_guard_chiusura()
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION catalogo.trgfn_articoli_componenti_guard_chiusura()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
-- Scopo: la chiusura di un legame di distinta non toglie giorni gia' passati, e
--   non lascia fuori prezzi senza dirlo. Guard di valore, fase a10: che il
--   legame non sia gia' finito lo ha detto la a03
--   (catalogo.trgfn_articoli_componenti_guard_legame_chiuso), e qui si giudica
--   solo la fine nuova.
-- Regole, sulla fine che cambia:
--   1. la fine nuova e' vuota oppure dalla data minima di
--      script.fn_storia_datata_chiusura in avanti, cioe' da ieri: prima
--      toglierebbe al legame giorni gia' passati -> E_BOM_CHIUSURA_RETROATTIVA.
--      Chiudere a ieri lascia la storia com'era, e permette a una versione
--      nuova di valere da oggi;
--   2. una fine che lascia fuori dei prezzi bundle del legame: prima cio' che
--      vieta (script.fn_check_legame_distinta_chiudibile);
--   3. poi l'avviso E_BOM_CHIUSURA_CON_PREZZI: i prezzi si chiudono col legame,
--      con la conferma, dal verbo catalogo.fn_chiudi_legame_distinta.
--   Una fine che precede valido_dal non si giudica qui: e' la regola del
--   periodo (script.trgfn_guard_date_validita, E_DATA_AL_MINORE_DAL).
-- Montaggio: BEFORE UPDATE, WHEN la fine cambia.
DECLARE
    v_min_al   catalogo.articoli_componenti.valido_al%TYPE;
    -- I motivi: il valore di ritorno di una fn_check_*, nessuna colonna dietro.
    v_motivi   jsonb;
    -- Conteggi di righe: nessuna colonna dietro.
    v_prezzi   integer;
    v_versioni integer;
    v_kit        catalogo.articoli.codice%TYPE;
    v_componente catalogo.articoli.codice%TYPE;
BEGIN
    IF NEW.valido_al < NEW.valido_dal THEN
        RETURN NEW;
    END IF;

    SELECT c.data_min_chiusura
      INTO v_min_al
      FROM script.fn_storia_datata_chiusura(OLD.valido_dal, OLD.valido_al,
                                            script.fn_data_operativa()) c;

    IF NEW.valido_al < v_min_al THEN
        PERFORM script.fn_log_and_raise_error(
            'catalogo',
            'catalogo.trgfn_articoli_componenti_guard_chiusura',
            'E_BOM_CHIUSURA_RETROATTIVA',
            jsonb_build_object(
                'campo',         'valido_al',
                'prodotto_id',   OLD.prodotto_id,
                'componente_id', OLD.componente_id,
                'riga_id',       OLD.id,
                'valido_al',     NEW.valido_al,
                'valido_al_min', v_min_al
            ),
            NULL::uuid,
            to_char(v_min_al, 'DD/MM/YYYY')
        );
    END IF;

    IF NEW.valido_al IS NOT NULL THEN
        -- 2. Prima cio' che vieta.
        v_motivi := script.fn_check_legame_distinta_chiudibile(OLD.id, NEW.valido_al);
        PERFORM script.fn_raise_primo_motivo_se_presente(
            'catalogo', 'catalogo.trgfn_articoli_componenti_guard_chiusura',
            v_motivi,
            'valido_al',
            NULL::uuid,
            jsonb_build_object('legame_id', OLD.id,
                               'bersaglio', jsonb_build_array(
                                   jsonb_build_object('tipo', 'ARTICOLO', 'id', OLD.prodotto_id::text))));

        -- 3. Poi l'avviso: i prezzi che la chiusura chiude o toglie.
        SELECT count(*)::integer,
               count(DISTINCT r.listino_versione_id)::integer
          INTO v_prezzi, v_versioni
          FROM vendite.fn_prezzi_legame_oltre_la_fine(OLD.id, NEW.valido_al) r
         WHERE r.esito IN ('CHIUDE', 'TOGLIE');

        IF v_prezzi > 0 THEN
            SELECT p.codice, c.codice
              INTO v_kit, v_componente
              FROM catalogo.articoli p, catalogo.articoli c
             WHERE p.id = OLD.prodotto_id
               AND c.id = OLD.componente_id;

            PERFORM script.fn_log_and_raise_error(
                'catalogo',
                'catalogo.trgfn_articoli_componenti_guard_chiusura',
                'E_BOM_CHIUSURA_CON_PREZZI',
                jsonb_build_object(
                    'campo',     'valido_al',
                    'legame_id', OLD.id,
                    'valido_al', NEW.valido_al,
                    'prezzi',    v_prezzi,
                    'versioni',  v_versioni,
                    'bersaglio', jsonb_build_array(
                        jsonb_build_object('tipo', 'ARTICOLO', 'id', OLD.prodotto_id::text))),
                NULL::uuid,
                v_componente,
                v_kit,
                v_prezzi::text,
                v_versioni::text
            );
        END IF;
    END IF;

    RETURN NEW;
END
$function$

COMMENT ON FUNCTION catalogo.trgfn_articoli_componenti_guard_chiusura()
IS 'Guard BEFORE UPDATE di catalogo.articoli_componenti, fase a10: la chiusura di un legame di distinta. Sulla fine che cambia: la fine nuova e'' vuota oppure dalla data minima di script.fn_storia_datata_chiusura in avanti, cioe'' da ieri (E_BOM_CHIUSURA_RETROATTIVA, campo valido_al, con la prima data ammessa): chiudere a ieri permette a una versione nuova di valere da oggi. Una fine che lascia fuori dei prezzi bundle del legame (vendite.fn_prezzi_legame_oltre_la_fine): prima cio'' che vieta, il primo motivo di script.fn_check_legame_distinta_chiudibile sul campo valido_al (E_BOM_CHIUSURA_PRIMA_DEI_PREZZI; poi i prezzi in listini che chi chiude non legge, E_MODIFICA_RISERVATA_AMMINISTRATORE a un operatore ed E_BOM_CHIUSURA_PREZZI_ALTRE_AZIENDE a una sessione senza veste); poi l''avviso E_BOM_CHIUSURA_CON_PREZZI (campo valido_al; valori componente, kit, prezzi, versioni; bersaglio il kit): i prezzi si chiudono col legame, con la conferma, dal verbo catalogo.fn_chiudi_legame_distinta, che li chiude prima di arrivare qui. Una fine che precede valido_dal la giudica la regola del periodo (script.trgfn_guard_date_validita, E_DATA_AL_MINORE_DAL). Che il legame non sia gia'' finito lo dice prima catalogo.trgfn_articoli_componenti_guard_legame_chiuso (a03); la struttura del legame la ferma il lucchetto di colonna, il DELETE script.trgfn_prevent_modification_generic (E_BOM_MODIFICA_VIETATA). Montato WHEN la fine cambia. I rifiuti sui prezzi portano come bersaglio il kit.';
```

</div>

---
{% include-markdown "signature-core.md" %}
