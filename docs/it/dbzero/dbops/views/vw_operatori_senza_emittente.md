{% include-markdown "it/dbzero/dbops/manual/vw_operatori_senza_emittente.md" %}
# 🔍 View `vw_operatori_senza_emittente`

> 📝 **Descrizione**
>
> Gli operatori configurati a META': una persona con la veste OPERATORE utilizzabile oggi (script.fn_veste_utilizzabile) e l'account acceso, NON super admin, e nessuna riga in config.user_emittenti_fiscali. Col perimetro fail-closed queste persone non vedono NULLA, e il difetto non si annuncia: nessun errore, solo schermate vuote. DEVE restare a zero righe. E' la sede della regola: il banner di setup (script.fn_get_setup_status, operatori_non_assegnati) conta le persone di questa vista. Il super admin e' escluso di proposito (il suo perimetro passa da fn_is_super_admin); gli utenti tecnici anche: la loro azienda la guarda dbops.vw_emittenti_non_serviti. Per assegnare l'azienda mancante si usa la funzione di dominio script.fn_change_user_emittenti_scope(auth_user_id, ARRAY[ef_id]), non un INSERT a mano.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW dbops.vw_operatori_senza_emittente
WITH (security_invoker=true) AS
SELECT DISTINCT idg.auth_user_id,
    sr.id AS soggetto_ruolo_id,
    s.id AS soggetto_id,
    s.ragione_sociale_completa AS operatore,
    idg.attivo AS identita_attiva
   FROM (((anagrafiche.identita_digitali idg
     JOIN anagrafiche.soggetti_ruoli sr ON ((sr.id = idg.soggetto_ruolo_id)))
     JOIN anagrafiche.soggetti s ON ((s.id = sr.soggetto_id)))
     CROSS JOIN LATERAL script.fn_get_auth_user_stato(idg.auth_user_id) au(username, is_active))
  WHERE ((idg.ruolo_applicativo = 'OPERATORE'::config.ruolo_applicativo) AND (NOT idg.tecnica) AND script.fn_veste_utilizzabile(idg.id) AND au.is_active AND (NOT script.fn_is_super_admin(idg.auth_user_id)) AND (NOT (EXISTS ( SELECT 1
           FROM config.user_emittenti_fiscali uef
          WHERE (uef.auth_user_id = idg.auth_user_id)))));
```

</div>


---
{% include-markdown "signature-core.md" %}
