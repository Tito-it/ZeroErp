{% include-markdown "it/dbzero/anagrafiche/manual/vw_accessi_altri.md" %}
# 🔍 View `vw_accessi_altri`

> 📝 **Descrizione**
>
> Il tab «Altri accessi» dell'area Accessi: una riga per credenziale di categoria ALTRO (le categorie SISTEMA e OPERATORE di script.fn_categorie_accesso ne escono), cioe' le persone senza veste operatore (clienti e fornitori) e le credenziali senza alcuna veste. Le vesti sono quelle che chi legge vede: la veste CLIENTE e' sotto la row level security dello scope emittente, e l'operatore di un'azienda vede solo quelle della sua. Compaiono le credenziali con almeno una veste visibile; quelle senza nessuna veste (nessun_accesso, da script.fn_credenziale_ha_vesti: la stessa regola che rifiuta l'eliminazione in script.fn_check_credenziale_eliminabile) solo al SUPER_ADMIN, che vede tutte le vesti e le elimina: per un operatore non si distinguerebbero da quelle con vesti di un'altra azienda. vesti = una voce per veste, anche spenta, con lo stato di script.fn_stato_veste, l'azienda (emittente_soggetto_ruolo_id e il codice, vuoti per il fornitore) e il soggetto collegato: cliente_ids e' un ARRAY dei clienti del soggetto il cui conto e' dell'azienda della veste (script.fn_get_ba_emittente_sr_id_installazione); fornitore_ids e' un ARRAY dei fornitori del ruolo, uno per ogni azienda che compra da lui, fra quelli che chi legge vede. utilizzabile, su ogni voce, dice se la veste apre la porta oggi (script.fn_veste_utilizzabile): lo stato racconta il ciclo di vita della veste, non la porta, e una veste accesa ma fuori dalle sue date e' ATTIVO con utilizzabile false. vesti_elenco e stato_accesso servono a filtrare. Le righe della lista (categoria e visibilita') si calcolano prima, in una sottoquery recintata da OFFSET 0, e le colonne sopra: vesti e secondo_fattore_obbligatorio sono sottoquery scalari, che una lista a pagine calcola per le sole righe mostrate e, se filtra o ordina su di loro, per le righe della lista e mai per le credenziali che ne restano fuori. Per la stessa ragione un filtro su qualunque colonna si applica alla lista gia' calcolata: leggere una credenziale sola costa la lista intera. stato_accesso e' il migliore fra gli stati delle vesti visibili, in quest'ordine: ATTIVO, PENDING, NON_SPEDITO, DISATTIVO, REVOCATA; REVOCATA vuol dire quindi che tutte le vesti visibili sono revocate. NESSUNO senza vesti. Secondo fattore da fn_get_totp_device (solo lo stato) e fn_totp_obbligatorio; blocco da config.credenziali. Le credenziali vengono da script.fn_credenziali (una vista non nomina django.*). security_invoker: le vesti, anagrafiche.clienti e anagrafiche.fornitori hanno la row level security, e la vista non filtra da se'.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW anagrafiche.vw_accessi_altri
WITH (security_invoker=true) AS
SELECT l.auth_user_id,
    l.username,
    l.email,
    l.nome,
    l.cognome,
    COALESCE(NULLIF(concat_ws(' '::text, l.nome, l.cognome), ''::text), l.username) AS nome_visualizzato,
    COALESCE(( SELECT jsonb_agg(jsonb_build_object('identita_id', idg.id, 'ruolo_applicativo', idg.ruolo_applicativo, 'stato', sv.stato, 'attivo', idg.attivo, 'utilizzabile', script.fn_veste_utilizzabile(idg.id), 'valido_dal', idg.valido_dal, 'valido_al', idg.valido_al, 'invito_inviato_at', idg.invito_inviato_at, 'token_scade_at', sv.token_scade_at, 'soggetto_id', s.id, 'soggetto_ruolo_id', idg.soggetto_ruolo_id, 'emittente_soggetto_ruolo_id', idg.emittente_soggetto_ruolo_id, 'azienda', ( SELECT ef.codice
                   FROM anagrafiche.emittenti_fiscali ef
                  WHERE (ef.soggetto_ruolo_id = idg.emittente_soggetto_ruolo_id)), 'soggetto', s.ragione_sociale_completa, 'cliente_ids', ( SELECT COALESCE(jsonb_agg(cl.id ORDER BY cl.id), '[]'::jsonb) AS "coalesce"
                   FROM anagrafiche.clienti cl
                  WHERE ((cl.soggetto_ruolo_id = idg.soggetto_ruolo_id) AND ((idg.emittente_soggetto_ruolo_id IS NULL) OR (script.fn_get_ba_emittente_sr_id_installazione(cl.billing_account_id) = idg.emittente_soggetto_ruolo_id)))), 'fornitore_ids', ( SELECT COALESCE(jsonb_agg(fo.id ORDER BY fo.id), '[]'::jsonb) AS "coalesce"
                   FROM anagrafiche.fornitori fo
                  WHERE (fo.soggetto_ruolo_id = idg.soggetto_ruolo_id))) ORDER BY idg.ruolo_applicativo, idg.id) AS jsonb_agg
           FROM (((anagrafiche.identita_digitali idg
             JOIN LATERAL script.fn_stato_veste(idg.id) sv(stato, token_scade_at) ON (true))
             JOIN anagrafiche.soggetti_ruoli sr ON ((sr.id = idg.soggetto_ruolo_id)))
             JOIN anagrafiche.soggetti s ON ((s.id = sr.soggetto_id)))
          WHERE (idg.auth_user_id = l.auth_user_id)), '[]'::jsonb) AS vesti,
    l.vesti_elenco,
    l.soggetti_elenco,
    (NOT script.fn_credenziale_ha_vesti(l.auth_user_id)) AS nessun_accesso,
    COALESCE(l.stato_accesso, 'NESSUNO'::text) AS stato_accesso,
    l.is_active,
    totp.stato AS secondo_fattore_stato,
    ( SELECT tob.obbligatorio
           FROM script.fn_totp_obbligatorio(l.auth_user_id) tob(obbligatorio, motivo)) AS secondo_fattore_obbligatorio,
    (cr.bloccata_at IS NOT NULL) AS bloccata,
    cr.bloccata_at AS bloccata_dal,
    cr.motivo_blocco,
    l.last_login AS ultimo_accesso
   FROM ((( SELECT c.auth_user_id,
            c.username,
            c.email,
            c.nome,
            c.cognome,
            c.is_active,
            c.last_login,
            v.vesti_elenco,
            v.soggetti_elenco,
            v.stato_accesso
           FROM (script.fn_credenziali() c(auth_user_id, username, email, nome, cognome, is_active, last_login)
             LEFT JOIN LATERAL ( SELECT count(*) AS n_vesti,
                    string_agg(DISTINCT (idg.ruolo_applicativo)::text, ', '::text ORDER BY (idg.ruolo_applicativo)::text) AS vesti_elenco,
                    string_agg(DISTINCT s.ragione_sociale_completa, ', '::text ORDER BY s.ragione_sociale_completa) AS soggetti_elenco,
                        CASE
                            WHEN bool_or((sv.stato = 'ATTIVO'::text)) THEN 'ATTIVO'::text
                            WHEN bool_or((sv.stato = 'PENDING'::text)) THEN 'PENDING'::text
                            WHEN bool_or((sv.stato = 'NON_SPEDITO'::text)) THEN 'NON_SPEDITO'::text
                            WHEN bool_or((sv.stato = 'DISATTIVO'::text)) THEN 'DISATTIVO'::text
                            WHEN bool_or((sv.stato = 'REVOCATA'::text)) THEN 'REVOCATA'::text
                            ELSE 'DISATTIVO'::text
                        END AS stato_accesso
                   FROM (((anagrafiche.identita_digitali idg
                     JOIN LATERAL script.fn_stato_veste(idg.id) sv(stato, token_scade_at) ON (true))
                     JOIN anagrafiche.soggetti_ruoli sr ON ((sr.id = idg.soggetto_ruolo_id)))
                     JOIN anagrafiche.soggetti s ON ((s.id = sr.soggetto_id)))
                  WHERE (idg.auth_user_id = c.auth_user_id)
                 HAVING (count(*) > 0)) v ON (true))
          WHERE ((NOT (EXISTS ( SELECT 1
                   FROM script.fn_categorie_accesso() k(auth_user_id, categoria)
                  WHERE ((k.auth_user_id = c.auth_user_id) AND (k.categoria <> 'ALTRO'::text))))) AND ((v.n_vesti IS NOT NULL) OR ((NOT script.fn_credenziale_ha_vesti(c.auth_user_id)) AND ( SELECT script.fn_is_super_admin(script.fn_utente_di_sessione('anagrafiche.vw_accessi_altri'::text)) AS fn_is_super_admin))))
         OFFSET 0) l
     LEFT JOIN config.credenziali cr ON ((cr.auth_user_id = l.auth_user_id)))
     CROSS JOIN LATERAL script.fn_get_totp_device(l.auth_user_id) totp(stato, secret_encrypted, ultimo_passo_usato, recovery_rimasti));
```

</div>


---
{% include-markdown "signature-core.md" %}
