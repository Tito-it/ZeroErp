{% include-markdown "it/dbzero/vendite/manual/vw_recuperi_numeri.md" %}
# 🔍 View `vw_recuperi_numeri`

> 📝 **Descrizione**
>
> I recuperi di numeri di fattura fatti: una riga per atto di vendite.recuperi_numeri. Colonne: recupero_id, data_recupero (quando), l'azienda (emittente_soggetto_ruolo_id, emittente_ragione_sociale), il registro (registro_id, registro_codice, registro_descrizione), il contatore chiesto (contatore_anno, 0 se la numerazione e' continua; serie, vuota se il registro non ne ha), la coda liberata su quel contatore (numero_da, numero_a), fatture_liberate e lotti_riaperti (contati su vendite.recuperi_numeri_fatture, su tutti i contatori dell'insieme), motivo, chi (auth_user_id, utente: lo username da script.fn_credenziali, NULL se la credenziale non si legge), avvisi_accettati e plafond_movimenti_cancellati (quanti elementi hanno le due fotografie dell'atto). Sorgente della lista configurabile vendite.recuperi_numeri. security_invoker: valgono le policy di sola lettura della traccia, e l'operatore vede i recuperi delle aziende del suo perimetro. Si legge soltanto: la traccia la scrive vendite.fn_recupera_numeri_fatture.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW vendite.vw_recuperi_numeri
WITH (security_invoker=true) AS
SELECT r.id AS recupero_id,
    r.data_insert AS data_recupero,
    r.emittente_soggetto_ruolo_id,
    s_ef.ragione_sociale_completa AS emittente_ragione_sociale,
    r.registro_id,
    rf.codice AS registro_codice,
    rf.descrizione AS registro_descrizione,
    r.contatore_anno,
    r.serie,
    r.numero_da,
    fl.numero_a,
    fl.fatture_liberate,
    fl.lotti_riaperti,
    r.motivo,
    r.auth_user_id,
    cr.username AS utente,
    jsonb_array_length(r.avvisi) AS avvisi_accettati,
    jsonb_array_length(r.plafond_movimenti) AS plafond_movimenti_cancellati
   FROM (((((vendite.recuperi_numeri r
     JOIN vendite.registri_fatturazione rf ON ((rf.id = r.registro_id)))
     JOIN anagrafiche.soggetti_ruoli sr_ef ON ((sr_ef.id = r.emittente_soggetto_ruolo_id)))
     JOIN anagrafiche.soggetti s_ef ON ((s_ef.id = sr_ef.soggetto_id)))
     LEFT JOIN script.fn_credenziali() cr(auth_user_id, username, email, nome, cognome, is_active, last_login) ON ((cr.auth_user_id = r.auth_user_id)))
     CROSS JOIN LATERAL ( SELECT (count(*))::integer AS fatture_liberate,
            (count(DISTINCT f.lotto_id))::integer AS lotti_riaperti,
            max(f.numero) FILTER (WHERE ((f.registro_id = r.registro_id) AND (f.contatore_anno = r.contatore_anno) AND ((f.serie)::text = (r.serie)::text))) AS numero_a
           FROM vendite.recuperi_numeri_fatture f
          WHERE (f.recupero_id = r.id)) fl);
```

</div>


---
{% include-markdown "signature-core.md" %}
