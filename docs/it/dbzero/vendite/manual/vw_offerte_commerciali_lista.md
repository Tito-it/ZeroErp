## 📘 Documentazione Concettuale – Vista `vendite.vw_offerte_commerciali_lista`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.offerte_commerciali](/dbzero/vendite/tabelle/offerte_commerciali) — la tabella base
> * [config.stati_doc_offerte](/dbzero/config/tabelle/stati_doc_offerte) — il significato degli stati
> * [anagrafiche.istanze_utilities](/dbzero/anagrafiche/tabelle/istanze_utilities) — la fornitura, da cui viene il cliente
> * [ui.lista_definizione](/dbzero/ui/tabelle/lista_definizione) — la lista configurabile `vendite.offerte`
>
> Approfondimento viste:
>
> * [vendite.vw_contratti_lista](/dbzero/vendite/views/vw_contratti_lista) — la gemella dei contratti
>
> Approfondimento funzioni:
>
> * [vendite.fn_offerta_scaduta](/dbzero/vendite/funzioni/fn_offerta_scaduta) — la regola della scadenza
> * [pratiche.fn_pratica_del_documento](/dbzero/pratiche/funzioni/fn_pratica_del_documento) — la pratica dell'offerta
> * [vendite.fn_documento_lineage_sintesi](/dbzero/vendite/funzioni/fn_documento_lineage_sintesi) — i documenti collegati, per le righe della pagina
>
> Guide:
>
> * [Configurazione delle liste](/guide/configurazione-liste) — come una colonna arriva in lista

---

### 🎯 Scopo Principale

Le offerte commerciali pronte per la lista: in una riga l'offerta, il cliente, l'azienda, la fornitura, il listino con la versione, la variazione globale, lo stato, le date, la valuta e la pratica.

Alimenta la lista configurabile `vendite.offerte`. Mette insieme e basta: nessun filtro, nessun ordinamento, nessuna paginazione suoi.

---

### «Nessun filtro» non vuol dire «nessun perimetro»

La vista applica le regole di chi la interroga: chi non vede un'offerta non la trova. Annullate, superate e scadute ci sono tutte, e filtrarle è compito della lista.

---

### ⭐ «È rimpiazzata?» e «è annullata?» sono due domande

| Colonna | Che cosa dice |
| --- | --- |
| `is_superata` | una revisione successiva l'ha rimpiazzata |
| `is_abortito` | è stata annullata |
| `is_attiva` | né l'una né l'altra |
| `has_next_revisione` | qualcuno ha **provato** a rivederla: esiste una revisione, in qualunque stato, anche annullata |

⚠️ «Mostra solo l'ultima revisione» si chiede a `is_superata`, **non** a `is_attiva`. Con la seconda sparirebbero anche le annullate, e il filtro di stato «Annullata» non troverebbe niente.

La vista non nomina nessuno stato: il significato lo legge dal vocabolario. Quando la revisione che la superava si annulla, l'offerta torna emessa, e quindi non più superata.

`revisione_radice_id` riunisce tutte le revisioni della stessa offerta.

---

### Scaduta: la regola intera, in una colonna

`is_scaduta` è vera quando la validità è passata **e** il cliente non ha ancora risposto. La regola sta in `vendite.fn_offerta_scaduta`, che anche il dettaglio dell'offerta usa: le due schermate dicono la stessa cosa. Chi mostra il segnale legge la colonna, e non la combina con
lo stato per conto suo.

---

### Il listino e la sua versione

Il listino c'è sempre. La versione è vuota su una bozza, che di norma non ne ha ancora una: la congela l'emissione.

`listino_versione_bloccata` dice che l'offerta promette prezzi bloccati.

---

### Due date da non confondere

`data` è quella che il documento porta scritta, e c'è anche in bozza. `data_emissione` è l'istante in cui l'offerta è stata emessa, e in bozza è vuota.

---

### Il PDF

`pdf_mode` dice che cosa si può stampare in quello stato, letto dal vocabolario. La lista accende il PDF dove c'è una stampa archiviata, e non confronta il codice della bozza.

---

### La pratica sì, il grafo dei documenti no

La pratica dell'offerta è nella vista, e si può filtrare e ordinare. ⚠️ Se il tipo di documento `OFFERTA_COMMERCIALE` venisse spento nel catalogo delle sorgenti, le sue colonne arriverebbero vuote, senza errori.

I documenti collegati (che cosa l'offerta ha generato, e a che punto è) non ci sono: il backend li chiede per le sole offerte della pagina. Calcolarli per tutte rallenterebbe la lista.

---

### Aggiungere una colonna alla lista

Prima qui, poi nella configurazione: la lista non può mostrare ciò che la vista non espone, e i nomi devono coincidere. Quali colonne si vedono, e quali si ritirano per prime su uno schermo stretto, lo dice la configurazione e non la vista.

---

### Test

* `db/pgtap/ui/test-lista-offerte-seed.sql` — la configurazione della lista e le sue colonne.
* `db/pgtap/vendite/offerte_commerciali/test-vw-offerte-lista-superata-vs-abortito.sql` — superata e annullata.
* `db/pgtap/vendite/offerte_commerciali/test-offerte-rientro-padre-revisione-annullata.sql` — il ritorno dell'offerta precedente.
* `db/pgtap/vendite/test-offerta-guard-dal-vocabolario-v1.sql` — la scadenza.
* `db/pgtap/rls/test-rls-viste-security-invoker.sql` — il perimetro.

---

### Note di migrazione

* 2026-06-03 — prende il posto di `vw_offerte_commerciali_list`, con i nomi di colonna comuni alle altre liste.
* 2026-08-28 — superata e annullata si separano: prima un solo flag rispondeva a tutte e due le domande, e un'annullata non si trovava con nessun filtro.
* 2026-10-11 — il grafo dei documenti esce dalla vista, per la velocità della lista (brief-db-lineage-seminata-per-chiave).

---

{% include-markdown "signature-core.md" %}
