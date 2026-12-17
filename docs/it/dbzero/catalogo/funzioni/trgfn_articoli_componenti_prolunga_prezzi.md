# ⚙️ Funzione `trgfn_articoli_componenti_prolunga_prezzi`

```sql
CREATE FUNCTION trgfn_articoli_componenti_prolunga_prezzi()
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION catalogo.trgfn_articoli_componenti_prolunga_prezzi()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
AS $function$
-- Scopo: la fine di un legame di distinta si allunga, e i suoi prezzi nei
--   listini la seguono: per ogni versione l'ultimo periodo attivo del
--   legame prende la fine del legame. La porta e' quella del legame
--   (zeroerp.legame_distinta_chiudi), che il guard dei prezzi onora solo
--   per la fine uguale a quella del legame, o piu' corta.
BEGIN
    PERFORM set_config('zeroerp.legame_distinta_chiudi', NEW.id::text, true);

    UPDATE vendite.listini_righe_componenti lrc
       SET valido_al = NEW.valido_al
     WHERE lrc.articolo_componente_id = NEW.id
       AND lrc.attivo IS TRUE
       AND lrc.valido_al IS DISTINCT FROM NEW.valido_al
       AND NOT EXISTS (
               SELECT 1
                 FROM vendite.listini_righe_componenti dopo
                WHERE dopo.listino_versione_id = lrc.listino_versione_id
                  AND dopo.articolo_componente_id = lrc.articolo_componente_id
                  AND dopo.attivo IS TRUE
                  AND dopo.valido_dal > lrc.valido_dal);

    PERFORM set_config('zeroerp.legame_distinta_chiudi', '', true);

    RETURN NULL;
END;
$function$

COMMENT ON FUNCTION catalogo.trgfn_articoli_componenti_prolunga_prezzi()
IS 'Trigger AFTER UPDATE su catalogo.articoli_componenti (trg_articoli_componenti_z10_prolunga_prezzi_upd, quando la fine si sposta avanti o si toglie): i prezzi bundle del legame (vendite.listini_righe_componenti) lo seguono. Per ogni versione di listino, di ogni azienda e in ogni stato, l''ultimo periodo attivo del legame prende la fine del legame; i periodi precedenti e le righe spente non si toccano. Il prezzo di un componente porta il periodo del legame, non quello della versione. Fuori dalla bozza passa dalla porta del legame (GUC transazionale zeroerp.legame_distinta_chiudi = id del legame, col proprietario della tabella: la onora vendite.trgfn_listini_righe_comp_guard_immutabilita_v5), che poi richiude. Accorciare i prezzi e'' del verbo catalogo.fn_chiudi_legame_distinta, con la conferma. SECURITY DEFINER con search_path bloccato: la distinta e'' comune a tutte le aziende, i listini no; non restituisce righe. EXECUTE a nessun altro: lo chiama solo il trigger.';
```

</div>

---
{% include-markdown "signature-core.md" %}
