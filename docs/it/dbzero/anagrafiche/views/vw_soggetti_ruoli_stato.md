{% include-markdown "it/dbzero/anagrafiche/manual/vw_soggetti_ruoli_stato.md" %}
# 🔍 View `vw_soggetti_ruoli_stato`

> 📝 **Descrizione**
>
> Building block: lo stato di ogni ruolo di anagrafiche.soggetti_ruoli, una riga per ruolo. Il ruolo non ha un suo attivo: l'acceso sta nella sua specializzazione (fornitori, gestori, emittenti_fiscali, resellers, vettori, psp, risorse_umane; la mappa per codice_interno sta nella vista). Il fornitore e il reseller hanno una riga per azienda sullo stesso ruolo: il ruolo e' acceso se una delle sue righe lo e'; quello del reseller e' ritirato se lo sono tutte le accese. Il soggetto non entra: un ruolo nasce su un soggetto acceso e un soggetto con ruoli non si spegne. Colonne: specializzazione (schema.tabella attesa per il tipo, NULL se il tipo non ne ha: VE, DI, PROC_AUTO, e CL e BANK_B, che hanno piu' righe per ruolo e lo stato sulla riga), attivo (NULL se la riga della specializzazione manca; il gestore, che non ha interruttore, e' acceso se la riga c'e'), obsoleto_dal (il ritiro, dove la specializzazione lo ha: l'emittente e il reseller). acceso = il tipo non ha specializzazione, oppure una sua riga c'e' ed e' accesa. ritirato = script.fn_e_obsoleto(obsoleto_dal). utilizzabile = acceso e non ritirato: il ruolo si sceglie per il nuovo. security_invoker: chi e' filtrato dalla row level security del fornitore e del reseller vede lo stato del ruolo nelle righe della sua azienda; i guard che devono vederle tutte la leggono da SECURITY DEFINER (anagrafiche.trgfn_soggetti_guard_ruoli_accesi). La leggono i picker dei ruoli, quel guard e anagrafiche.trgfn_conti_legami_guard_ruolo_acceso. Presidio: db/pgtap/anagrafiche/test-ruolo-acceso-v1.sql.

> 🔒 **Opzioni di sicurezza**: `security_invoker=true` — reloption non visibile in `pg_get_viewdef`, riportata qui esplicitamente. Va **ri-specificata** in ogni `CREATE OR REPLACE VIEW`, altrimenti PostgreSQL la azzera.

> 🔓 **Sicurezza**: `security_invoker` — le tabelle sotto si leggono con i privilegi e la RLS di chi interroga; owner `zeroerp_owner`.

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE VIEW anagrafiche.vw_soggetti_ruoli_stato
WITH (security_invoker=true) AS
WITH specializzazioni(codice_interno, specializzazione) AS (
         VALUES ('FO'::text,'anagrafiche.fornitori'::text), ('GE'::text,'anagrafiche.gestori'::text), ('EF'::text,'anagrafiche.emittenti_fiscali'::text), ('RE'::text,'anagrafiche.resellers'::text), ('VT'::text,'anagrafiche.vettori'::text), ('PSP'::text,'anagrafiche.psp'::text), ('RIS_UMANA'::text,'anagrafiche.risorse_umane'::text)
        ), righe AS (
         SELECT f.soggetto_ruolo_id,
            bool_or(f.attivo) AS attivo,
            NULL::date AS obsoleto_dal
           FROM anagrafiche.fornitori f
          GROUP BY f.soggetto_ruolo_id
        UNION ALL
         SELECT g.soggetto_ruolo_id,
            true,
            NULL::date AS date
           FROM anagrafiche.gestori g
        UNION ALL
         SELECT e.soggetto_ruolo_id,
            e.attivo,
            e.obsoleto_dal
           FROM anagrafiche.emittenti_fiscali e
        UNION ALL
         SELECT r.soggetto_ruolo_id,
            bool_or(r.attivo) AS bool_or,
                CASE
                    WHEN (count(*) FILTER (WHERE r.attivo) = count(r.obsoleto_dal) FILTER (WHERE r.attivo)) THEN max(r.obsoleto_dal) FILTER (WHERE r.attivo)
                    ELSE NULL::date
                END AS "case"
           FROM anagrafiche.resellers r
          GROUP BY r.soggetto_ruolo_id
        UNION ALL
         SELECT v.soggetto_ruolo_id,
            v.attivo,
            NULL::date AS date
           FROM anagrafiche.vettori v
        UNION ALL
         SELECT p.soggetto_ruolo_id,
            p.attivo,
            NULL::date AS date
           FROM anagrafiche.psp p
        UNION ALL
         SELECT u.soggetto_ruolo_id,
            u.attivo,
            NULL::date AS date
           FROM anagrafiche.risorse_umane u
        ), stato AS (
         SELECT sr.id AS soggetto_ruolo_id,
            sr.soggetto_id,
            sr.tipo_ruolo_id,
            tr.codice_interno,
            sp.specializzazione,
            x.attivo,
            x.obsoleto_dal,
            ((sp.specializzazione IS NULL) OR COALESCE(x.attivo, false)) AS acceso,
            script.fn_e_obsoleto(x.obsoleto_dal) AS ritirato
           FROM (((anagrafiche.soggetti_ruoli sr
             JOIN config.tipi_ruoli tr ON ((tr.id = sr.tipo_ruolo_id)))
             LEFT JOIN specializzazioni sp ON ((sp.codice_interno = (tr.codice_interno)::text)))
             LEFT JOIN righe x ON ((x.soggetto_ruolo_id = sr.id)))
        )
 SELECT soggetto_ruolo_id,
    soggetto_id,
    tipo_ruolo_id,
    codice_interno,
    specializzazione,
    attivo,
    obsoleto_dal,
    acceso,
    ritirato,
    (acceso AND (NOT ritirato)) AS utilizzabile
   FROM stato s;
```

</div>


---
{% include-markdown "signature-core.md" %}
