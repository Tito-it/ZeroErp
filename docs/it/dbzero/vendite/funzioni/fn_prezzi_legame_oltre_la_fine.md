{% include-markdown "it/dbzero/vendite/manual/fn_prezzi_legame_oltre_la_fine.md" %}
# ⚙️ Funzione `fn_prezzi_legame_oltre_la_fine`

```sql
CREATE FUNCTION fn_prezzi_legame_oltre_la_fine(p_articolo_componente_id uuid, p_valido_al date)
```

> 🔐 **Sicurezza**: `SECURITY DEFINER` — gira con i privilegi dell'owner `zeroerp_owner`: GRANT e RLS sono i suoi, non quelli di chi la chiama.

**Definizione completa:**

<div data-search-exclude markdown>

```sql
CREATE OR REPLACE FUNCTION vendite.fn_prezzi_legame_oltre_la_fine(p_articolo_componente_id uuid, p_valido_al date)
 RETURNS TABLE(riga_id bigint, listino_versione_id bigint, listino_id bigint, listino_codice character varying, codice_versione character varying, valido_dal date, valido_al date, prezzo numeric, importo_per_kit numeric, attivo boolean, nel_perimetro boolean, esito text, stato_visibile text, emittente_soggetto_ruolo_id bigint, emittente_ragione_sociale text)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'pg_temp'
BEGIN ATOMIC
 WITH r AS (
          SELECT lrc.id,
             lrc.listino_versione_id,
             lv.listino_id,
             l.codice AS listino_codice,
             lv.codice_versione,
             GREATEST(lrc.valido_dal, lv.valido_dal) AS valido_dal,
             lrc.valido_al,
             lrc.prezzo,
             (lrc.prezzo * ac.coeff_qta) AS importo_per_kit,
             lrc.attivo,
             sv.codice AS stato_visibile,
             script.fn_scope_ef_via(script.fn_utente_di_sessione('vendite.fn_prezzi_legame_oltre_la_fine'::text), 'listino_versione'::text, lrc.listino_versione_id) AS nel_perimetro,
             l.emittente_soggetto_ruolo_id,
             sg.ragione_sociale_completa AS emittente_ragione_sociale,
                 CASE
                     WHEN (GREATEST(lrc.valido_dal, lv.valido_dal) <= fn_prezzi_legame_oltre_la_fine.p_valido_al) THEN 'CHIUDE'::text
                     WHEN s.iniziale THEN 'TOGLIE'::text
                     ELSE 'BLOCCA'::text
                 END AS esito
            FROM (((((((vendite.listini_righe_componenti lrc
              JOIN catalogo.articoli_componenti ac ON ((ac.id = lrc.articolo_componente_id)))
              JOIN vendite.listini_versioni lv ON ((lv.id = lrc.listino_versione_id)))
              JOIN vendite.listini l ON ((l.id = lv.listino_id)))
              JOIN config.stati_doc_listino_versioni s ON ((s.id = lv.stato_doc_listino_versione_id)))
              JOIN anagrafiche.soggetti_ruoli sr ON ((sr.id = l.emittente_soggetto_ruolo_id)))
              JOIN anagrafiche.soggetti sg ON ((sg.id = sr.soggetto_id)))
              CROSS JOIN LATERAL vendite.fn_listino_versione_stato_visibile(lv.stato_doc_listino_versione_id, lv.valido_dal, lv.valido_al) sv(codice, descrizione, ordine))
           WHERE ((lrc.articolo_componente_id = fn_prezzi_legame_oltre_la_fine.p_articolo_componente_id) AND (fn_prezzi_legame_oltre_la_fine.p_valido_al IS NOT NULL) AND (COALESCE(lrc.valido_al, 'infinity'::date) > fn_prezzi_legame_oltre_la_fine.p_valido_al))
         )
  SELECT r.id,
     r.listino_versione_id,
     r.listino_id,
     r.listino_codice,
     r.codice_versione,
     r.valido_dal,
     r.valido_al,
     r.prezzo,
     r.importo_per_kit,
     r.attivo,
     r.nel_perimetro,
     r.esito,
     r.stato_visibile,
     r.emittente_soggetto_ruolo_id,
     r.emittente_ragione_sociale
    FROM r
   WHERE (r.nel_perimetro OR ( SELECT script.fn_is_super_admin(script.fn_utente_di_sessione('vendite.fn_prezzi_legame_oltre_la_fine'::text)) AS fn_is_super_admin))
   ORDER BY r.nel_perimetro DESC, r.emittente_soggetto_ruolo_id, r.listino_id, r.listino_versione_id, r.id;
END

COMMENT ON FUNCTION vendite.fn_prezzi_legame_oltre_la_fine(p_articolo_componente_id uuid, p_valido_al date)
IS 'I prezzi bundle di un legame di distinta (vendite.listini_righe_componenti.articolo_componente_id) che vanno oltre la data p_valido_al, cioe'' quelli che una chiusura del legame a quella data tocca: il prezzo porta il periodo del legame (FK temporale fk_listrighe_comp_articoli_comp_temporal). Una riga per prezzo, attivi e spenti, in ogni versione, anche finita, dei listini nel perimetro di chi chiama (script.fn_scope_ef_via, modo listino_versione, la stessa regola della policy delle righe); al SUPER_ADMIN escono i listini di tutte le aziende, anche quando ha scelto un''azienda di lavoro: la distinta è comune, e chiudere il legame spetta a lui. L''inizio di un prezzo e'' il piu'' alto fra quello della riga e quello della sua versione (valido_dal in uscita); valido_al e'' la fine scritta sulla riga. esito: CHIUDE (il prezzo comincia entro la fine e ne prende la stessa fine), TOGLIE (comincia dopo, in una versione in bozza, lo stato iniziale del vocabolario config.stati_doc_listino_versioni: si cancella), BLOCCA (comincia dopo, in una versione non in bozza: non si accorcia ne'' si cancella, e la fine del legame deve arrivare almeno al suo inizio). stato_visibile: come l''operatore vede la versione (IN_BOZZA, FUTURA, IN_VIGORE, FINITA: vendite.fn_listino_versione_stato_visibile). importo_per_kit = prezzo per il coefficiente del legame: quanto il componente pesa sul prezzo di un kit in quella versione, che e'' la somma dei suoi componenti. nel_perimetro: il listino è nel perimetro di chi chiama; false solo sulle righe che il SUPER_ADMIN legge oltre la sua azienda di lavoro. emittente_soggetto_ruolo_id ed emittente_ragione_sociale: l''azienda del listino. A ogni altro i prezzi in listini di altre aziende non escono, nemmeno come numero: fermano la chiusura, e li conta vendite.fn_prezzi_legame_fuori_perimetro_conta per script.fn_check_legame_distinta_chiudibile. p_valido_al NULL: nessuna riga. Ordine: prima le righe nel perimetro, poi per azienda, listino, versione e riga. Lettori: script.fn_check_legame_distinta_chiudibile, catalogo.trgfn_articoli_componenti_guard_chiusura, catalogo.fn_chiudi_legame_distinta, la finestra di conferma. SECURITY DEFINER con search_path bloccato: la distinta e'' comune a tutte le aziende, i listini no. EXECUTE solo all''applicazione.';
```

</div>

---
{% include-markdown "signature-core.md" %}
