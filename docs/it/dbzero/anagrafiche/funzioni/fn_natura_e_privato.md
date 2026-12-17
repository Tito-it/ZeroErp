{% include-markdown "it/dbzero/anagrafiche/manual/fn_natura_e_privato.md" %}
# ⚙️ Funzione `fn_natura_e_privato`

```sql
CREATE FUNCTION fn_natura_e_privato(p_tipo_soggetto_dettaglio_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION anagrafiche.fn_natura_e_privato(p_tipo_soggetto_dettaglio_id bigint)
 RETURNS boolean
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT (EXISTS ( SELECT 1
            FROM config.tipi_soggetto_dettaglio tsd
           WHERE ((tsd.id = fn_natura_e_privato.p_tipo_soggetto_dettaglio_id) AND ((tsd.tipo_soggetto_id)::text = 'PF'::text) AND ((tsd.formato_piva)::text = 'NON_APPLICABILE'::text)))) AS "exists";
END

COMMENT ON FUNCTION anagrafiche.fn_natura_e_privato(p_tipo_soggetto_dettaglio_id bigint)
IS 'Building block: la natura di dettaglio e'' quella di un privato? Vero se e'' una persona fisica (tipo_soggetto_id PF) e non ammette una partita IVA (formato_piva NON_APPLICABILE). La ditta individuale e'' una persona fisica e non e'' un privato; un ente senza partita IVA non e'' una persona fisica. Natura NULL o inesistente: false, mai NULL, cosi'' chi la nega tratta il soggetto senza natura come un''azienda. Dice la natura, non i dati del soggetto: la partita IVA scritta la guarda chi chiama. La usano script.fn_totp_obbligatorio (l''obbligo del secondo fattore di chi entra per un''azienda) e anagrafiche.fn_esito_conferma_iscrizione (solo un privato si aggancia da se''). INVOKER, STABLE.';
```

</div>

---
{% include-markdown "signature-core.md" %}
