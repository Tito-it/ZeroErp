{% include-markdown "it/dbzero/anagrafiche/manual/fn_nature_dettaglio_ammesse_per_ruolo.md" %}
# ⚙️ Funzione `fn_nature_dettaglio_ammesse_per_ruolo`

```sql
CREATE FUNCTION fn_nature_dettaglio_ammesse_per_ruolo(p_tipo_ruolo_id integer, p_oggi date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo(p_tipo_ruolo_id integer, p_oggi date)
 RETURNS TABLE(tipo_soggetto_dettaglio_id bigint, tipo_soggetto_id character varying, ammessa boolean, vincolato boolean)
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT tsd.id,
     tsd.tipo_soggetto_id,
     (n.ammessa AND (r.privato_ammesso OR (NOT anagrafiche.fn_natura_e_privato(tsd.id)))),
     (n.vincolato OR (NOT r.privato_ammesso))
    FROM ((config.tipi_soggetto_dettaglio tsd
      JOIN anagrafiche.fn_nature_ammesse_per_ruolo(fn_nature_dettaglio_ammesse_per_ruolo.p_tipo_ruolo_id, fn_nature_dettaglio_ammesse_per_ruolo.p_oggi) n(tipo_soggetto_id, ammessa, vincolato) ON (((n.tipo_soggetto_id)::text = (tsd.tipo_soggetto_id)::text)))
      CROSS JOIN ( SELECT COALESCE(( SELECT tr.privato_ammesso
                    FROM config.tipi_ruoli tr
                   WHERE (tr.id = fn_nature_dettaglio_ammesse_per_ruolo.p_tipo_ruolo_id)), true) AS privato_ammesso) r)
   ORDER BY tsd.id;
END

COMMENT ON FUNCTION anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo(p_tipo_ruolo_id integer, p_oggi date)
IS 'Le nature di dettaglio (config.tipi_soggetto_dettaglio) che il tipo di ruolo ammette il giorno passato, una riga per natura. ammessa e'' vera se la macro-tipologia della natura e'' ammessa dalla matrice (anagrafiche.fn_nature_ammesse_per_ruolo) e, quando il ruolo non ammette il privato (config.tipi_ruoli.privato_ammesso = false), la natura non e'' un privato (anagrafiche.fn_natura_e_privato): la ditta individuale resta ammessa. vincolato e'' vera se il ruolo ha una matrice o non ammette il privato: il soggetto senza natura, per un ruolo vincolato, non si giudica. Tipo di ruolo NULL o inesistente: libero, ogni natura ammessa. Il giorno lo passa il chiamante. Sede unica della domanda: la chiamano il guard anagrafiche.trgfn_soggetti_ruoli_guard_natura_ammessa (il ruolo che nasce), la check anagrafiche.fn_check_cambio_natura_soggetto (la natura nuova di un soggetto coi suoi ruoli), il verbo anagrafiche.fn_registra_iscrizione (la natura dichiarata, per il ruolo cliente) e il backend, per le nature che propone.';
```

</div>

---
{% include-markdown "signature-core.md" %}
