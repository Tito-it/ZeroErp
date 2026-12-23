{% include-markdown "it/dbzero/script/manual/fn_get_auth_user_id_for_risorsa_umana.md" %}
# ⚙️ Funzione `fn_get_auth_user_id_for_risorsa_umana`

```sql
CREATE FUNCTION fn_get_auth_user_id_for_risorsa_umana(p_risorsa_umana_id bigint)
```

> 🔓 **Sicurezza**: `SECURITY INVOKER` (default) — gira con i privilegi di chi la chiama; owner `zeroerp_owner`.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION script.fn_get_auth_user_id_for_risorsa_umana(p_risorsa_umana_id bigint)
 RETURNS integer
 LANGUAGE sql
 STABLE
BEGIN ATOMIC
 SELECT idg.auth_user_id
    FROM (anagrafiche.identita_digitali idg
      JOIN anagrafiche.risorse_umane ru ON ((ru.soggetto_ruolo_id = idg.soggetto_ruolo_id)))
   WHERE ((ru.id = fn_get_auth_user_id_for_risorsa_umana.p_risorsa_umana_id) AND (idg.ruolo_applicativo = 'OPERATORE'::config.ruolo_applicativo))
   ORDER BY idg.attivo DESC, idg.data_insert DESC, idg.id DESC
  LIMIT 1;
END

COMMENT ON FUNCTION script.fn_get_auth_user_id_for_risorsa_umana(p_risorsa_umana_id bigint)
IS 'La credenziale (auth_user_id) della veste OPERATORE di una risorsa umana: dalla risorsa umana al suo soggetto_ruolo, alla veste in anagrafiche.identita_digitali. Fra le vesti OPERATORE di quel soggetto_ruolo si guarda l''accesa (al piu'' una: l''indice unico vale WHERE attivo), altrimenti la spenta piu'' recente (data_insert, poi id): e'' l''ordine di script.fn_veste_di_riferimento, che fa la stessa domanda entrando dalla credenziale. Nessun filtro su attivo: chi la legge vuole la credenziale anche di una veste spenta. NULL se la risorsa umana non ha una veste OPERATORE o l''id e'' NULL. Gemella nel verso opposto di script.fn_get_uo_id_for_user. La legge anagrafiche.fn_notify_cambio_reparto. BEGIN ATOMIC, STABLE, INVOKER.';
```

</div>

---
{% include-markdown "signature-core.md" %}
