{% include-markdown "it/dbzero/anagrafiche/manual/fn_nature_ammesse_per_ruolo.md" %}
# ⚙️ Funzione `fn_nature_ammesse_per_ruolo`

```sql
CREATE FUNCTION fn_nature_ammesse_per_ruolo(p_tipo_ruolo_id integer, p_oggi date)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_nature_ammesse_per_ruolo(p_tipo_ruolo_id integer, p_oggi date)
 RETURNS TABLE(tipo_soggetto_id character varying, ammessa boolean, vincolato boolean)
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT ts.id,
     ((NOT r.vincolato) OR (EXISTS ( SELECT 1
            FROM config.tipi_ruoli_nature_ammesse m
           WHERE ((m.tipo_ruolo_id = fn_nature_ammesse_per_ruolo.p_tipo_ruolo_id) AND ((m.tipo_soggetto_id)::text = (ts.id)::text) AND m.attivo AND ((m.valido_dal IS NULL) OR (m.valido_dal <= fn_nature_ammesse_per_ruolo.p_oggi)) AND ((m.valido_al IS NULL) OR (m.valido_al >= fn_nature_ammesse_per_ruolo.p_oggi)))))),
     r.vincolato
    FROM (config.tipi_soggetto ts
      CROSS JOIN ( SELECT (EXISTS ( SELECT 1
                    FROM config.tipi_ruoli_nature_ammesse m
                   WHERE (m.tipo_ruolo_id = fn_nature_ammesse_per_ruolo.p_tipo_ruolo_id))) AS vincolato) r)
   ORDER BY ts.id;
END

COMMENT ON FUNCTION anagrafiche.fn_nature_ammesse_per_ruolo(p_tipo_ruolo_id integer, p_oggi date)
IS 'Le nature (macro-tipologie di config.tipi_soggetto) che il tipo di ruolo ammette il giorno passato, secondo config.tipi_ruoli_nature_ammesse: una riga per ogni macro-tipologia. vincolato dice se il ruolo ha almeno una riga di matrice, in qualunque stato: basta una riga, anche spenta o scaduta, perche'' il ruolo sia vincolato. ammessa e'' vera se il ruolo non e'' vincolato, altrimenti solo se c''e'' una riga per la coppia attiva e valida il giorno passato. Tipo di ruolo NULL o senza righe: libero, ogni natura ammessa. Il giorno lo passa il chiamante. Sede unica della lettura della matrice. Nel database la chiama solo anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo, che la compone col flag del privato: guard, check del cambio di natura e iscrizione chiedono a quella. La risposta per macro-tipologia non sa del privato. Gemella di anagrafiche.fn_tipo_indirizzo_ammesso_per_ruolo, che giudica la matrice dei tipi di indirizzo.';
```

</div>

---
{% include-markdown "signature-core.md" %}
