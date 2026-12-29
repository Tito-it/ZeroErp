{% include-markdown "it/dbzero/script/manual/fn_get_uo_id_for_user.md" %}
# ⚙️ Funzione `fn_get_uo_id_for_user`

```sql
CREATE FUNCTION fn_get_uo_id_for_user(p_auth_user_id integer)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_get_uo_id_for_user(p_auth_user_id integer)
 RETURNS integer
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT ru.unita_organizzativa_id
    FROM (anagrafiche.identita_digitali id
      JOIN anagrafiche.risorse_umane ru ON ((ru.soggetto_ruolo_id = id.soggetto_ruolo_id)))
   WHERE ((id.auth_user_id = fn_get_uo_id_for_user.p_auth_user_id) AND (id.ruolo_applicativo = 'OPERATORE'::config.ruolo_applicativo) AND script.fn_veste_utilizzabile(id.id) AND ru.attivo AND (ru.valido_dal <= ( SELECT script.fn_data_operativa() AS fn_data_operativa)) AND ((ru.valido_al IS NULL) OR (ru.valido_al >= ( SELECT script.fn_data_operativa() AS fn_data_operativa))));
END

COMMENT ON FUNCTION script.fn_get_uo_id_for_user(p_auth_user_id integer)
IS 'L''unita organizzativa dell''operatore: quella della sua risorsa umana, se la veste OPERATORE dell''auth_user e'' utilizzabile (script.fn_veste_utilizzabile: veste attiva e nelle sue date, soggetto attivo, rapporto in corso) e il rapporto e'' attivo e in corso alla data operativa. NULL per un auth_user senza veste OPERATORE utilizzabile, senza rapporto in corso o con un rapporto senza UO. La leggono le policy dell''ambito delle email (una volta per istruzione, poi la passano a script.fn_scope_email_ambito_perimetro), script.fn_scope_email_ambito, config.fn_email_destinatari_proposti e config.fn_email_bozza_da_documento; per l''agenda pratiche.fn_agenda_voci, script.fn_get_uo_superiori_ids_for_user e pratiche.fn_salva_evento_agenda.';
```

</div>

---
{% include-markdown "signature-core.md" %}
