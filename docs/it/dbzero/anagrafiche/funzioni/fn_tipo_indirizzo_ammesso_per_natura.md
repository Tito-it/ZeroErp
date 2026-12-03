{% include-markdown "it/dbzero/anagrafiche/manual/fn_tipo_indirizzo_ammesso_per_natura.md" %}
# ⚙️ Funzione `fn_tipo_indirizzo_ammesso_per_natura`

```sql
CREATE FUNCTION fn_tipo_indirizzo_ammesso_per_natura(p_tipo_soggetto_dettaglio_id bigint, p_tipo_indirizzo_id integer, p_oggi date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_tipo_indirizzo_ammesso_per_natura(p_tipo_soggetto_dettaglio_id bigint, p_tipo_indirizzo_id integer, p_oggi date)
 RETURNS boolean
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT ((p_tipo_soggetto_dettaglio_id IS NULL) OR (NOT (EXISTS ( SELECT 1
            FROM config.tipi_soggetto_dettaglio_tipi_indirizzo m
           WHERE (m.tipo_soggetto_dettaglio_id = fn_tipo_indirizzo_ammesso_per_natura.p_tipo_soggetto_dettaglio_id)))) OR (EXISTS ( SELECT 1
            FROM config.tipi_soggetto_dettaglio_tipi_indirizzo m
           WHERE ((m.tipo_soggetto_dettaglio_id = fn_tipo_indirizzo_ammesso_per_natura.p_tipo_soggetto_dettaglio_id) AND (m.tipo_indirizzo_id = fn_tipo_indirizzo_ammesso_per_natura.p_tipo_indirizzo_id) AND m.attivo AND ((m.valido_dal IS NULL) OR (m.valido_dal <= fn_tipo_indirizzo_ammesso_per_natura.p_oggi)) AND ((m.valido_al IS NULL) OR (m.valido_al >= fn_tipo_indirizzo_ammesso_per_natura.p_oggi))))));
END

COMMENT ON FUNCTION anagrafiche.fn_tipo_indirizzo_ammesso_per_natura(p_tipo_soggetto_dettaglio_id bigint, p_tipo_indirizzo_id integer, p_oggi date)
IS 'La natura di dettaglio ammette il tipo di indirizzo, secondo config.tipi_soggetto_dettaglio_tipi_indirizzo: vero se la natura e'' NULL o non ha nessuna riga di matrice (la matrice non vincola), altrimenti solo se c''e'' una riga per la coppia attiva e valida il giorno passato. Il giorno lo passa il chiamante. Sede unica del predicato del layer SOGGETTO: lo leggono i guard anagrafiche.trgfn_indirizzi_soggetti_guard_tipo_indirizzo e trgfn_indirizzi_guard_tipo_ruolo_tipi_indirizzo, le check anagrafiche.fn_check_tipo_indirizzo_soggetto_su_contesto e fn_check_tipo_indirizzo_ruolo_su_contesto, i requisiti anagrafiche.fn_indirizzi_obbligatori_natura e fn_indirizzi_obbligatori_ruolo, la madre plurale anagrafiche.fn_crea_indirizzi_soggetto e il cambio di natura anagrafiche.fn_check_cambio_natura_soggetto. Gemella di anagrafiche.fn_tipo_indirizzo_ammesso_per_ruolo.';
```

</div>

---
{% include-markdown "signature-core.md" %}
