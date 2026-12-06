{% include-markdown "it/dbzero/anagrafiche/manual/vw_indirizzi_dettaglio.md" %}
# 🔍 View `vw_indirizzi_dettaglio`

> 📝 **Descrizione**
>
> Gli indirizzi fisici di anagrafiche.indirizzi_dettaglio con la via, il comune, il CAP e la provincia letti da config.stradario e script.vw_indirizzo_completo; un indirizzo la cui via non si risolve non compare. indirizzo_normalizzato e' la colonna generata della tabella.

> 🔐 **Sicurezza**: definer (default delle viste) — le tabelle sotto si leggono con i privilegi dell'owner `zeroerp_owner`, e la RLS che vale e' la sua, non quella di chi interroga.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW anagrafiche.vw_indirizzi_dettaglio AS
SELECT idd.id AS indirizzo_dettaglio_id,
    idd.stradario_id,
    s.comune_id,
    idd.indirizzo_normalizzato,
    idd.via_norm,
    idd.civico,
    idd.estensione_civico,
    idd.palazzina,
    idd.scala,
    idd.piano,
    idd.interno,
    idd.altro,
    idd.civic_geoloc,
    idd.street_geoloc,
    idd.attivo,
    idd.tx_id,
    idd.data_insert,
    idd.user_insert,
    idd.data_update,
    idd.user_update,
    ic.comune AS descrizione_comune,
    ic.codice_postale AS cap,
    ic.provincia
   FROM ((anagrafiche.indirizzi_dettaglio idd
     JOIN config.stradario s ON ((s.id = idd.stradario_id)))
     JOIN script.vw_indirizzo_completo ic ON ((ic.id_stradario = idd.stradario_id)));
```

</div>


---
{% include-markdown "signature-core.md" %}
