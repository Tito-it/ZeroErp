## 📘 Documentazione Concettuale – Vista `vendite.vw_preventivi_lista`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stati_doc_preventivi](/dbzero/config/tabelle/stati_doc_preventivi) — stato, fase e modalità del PDF
> * [anagrafiche.istanze_utilities](/dbzero/anagrafiche/tabelle/istanze_utilities) — da dove si arriva al cliente
> * [ui.lista_definizione](/dbzero/ui/tabelle/lista_definizione) — il catalogo delle liste configurabili
>
> Approfondimento viste:
>
> * [vendite.vw_preventivi](/dbzero/vendite/views/vw_preventivi) — la testata coi flag di revisione, da cui parte
>
> Approfondimento funzioni:
>
> * [pratiche.fn_pratica_del_documento](/dbzero/pratiche/funzioni/fn_pratica_del_documento) — la pratica mostrata
> * [vendite.fn_documento_lineage_sintesi](/dbzero/vendite/funzioni/fn_documento_lineage_sintesi) — che cosa è nato dal documento
>
> Guide:
>
> * [Configurazione, personalizzazione e responsività delle liste](/guide/configurazione-liste) — come funziona una lista configurabile

---

### 🎯 Scopo Principale

Alimenta la lista dei preventivi: una riga per ogni revisione, coi nomi leggibili di cliente, azienda, utility, stato e valuta.

---

### ⭐ Accosta dati, non decide

La vista non filtra, non pagina e non sceglie quali revisioni mostrare. Filtri e pagine li mette il backend; il perimetro delle aziende è
quello di chi legge.

I nomi delle colonne sono quelli comuni a tutte le liste (per esempio `ragione_sociale_completa`, `ba_codice`). Il catalogo delle liste
nomina queste colonne, e una colonna che qui non c'è viene rifiutata.

---

### Il cliente si legge dall'istanza

La ragione sociale e l'identificativo fiscale sono quelli dell'intestatario dell'istanza del preventivo; il codice cliente è quello del
billing account.

---

### ⭐ «Solo l'ultima revisione» è `is_superata` falsa

I flag di revisione vengono da `vendite.vw_preventivi`, dove sono spiegati. Per la lista conta quale usare:

* il comando «Mostra storico revisioni» promette di nascondere le revisioni **rimpiazzate**: il filtro è `is_superata` falsa;
* ⛔ non `is_attiva`, che nasconde anche gli **annullati**. Un annullato non è una revisione storica: sparirebbe dalla lista, e il filtro di
  stato «Annullato» non troverebbe niente;
* `is_attiva` serve a un'altra domanda, «il documento è vivo e corrente», ed è quella dei cruscotti.

---

### Il PDF lo dice lo stato

`pdf_mode` è la modalità del PDF nello stato del preventivo. La lista accende il PDF dove c'è un documento archiviato, e non confronta il
codice della bozza. È la stessa colonna da cui il dettaglio prende la sua risposta.

---

### La pratica

Mostra la pratica del preventivo e quante ne ha. Sta nella vista, e non in una lettura a parte, perché la lista la possa filtrare e ordinare.

⚠️ Che cosa è nato dal preventivo **non** è qui. Ricostruirlo per tutti i documenti a ogni apertura della lista costa troppo: il backend lo
chiede a `vendite.fn_documento_lineage_sintesi`, per i soli documenti della pagina.

---

### Test

* `db/pgtap/ui/test-lista-preventivi-seed.sql` — il catalogo della lista contro le colonne della vista.
* `db/pgtap/vendite/test-vw-preventivi-superata-vs-abortito-v1.sql` — i flag uguali a quelli di `vendite.vw_preventivi`.
* `db/pgtap/vendite/test-liste-pdf-mode-dal-vocabolario-v1.sql` — la modalità del PDF.
* `db/pgtap/vendite/test-colonne-lineage-liste-v1.sql` — la pratica, e il grafo che non si calcola più qui.
* `db/pgtap/rls/test-rls-viste-security-invoker.sql` — il perimetro di chi legge.

---

### Note di migrazione

* 2026-06-03 — prende il posto di `vw_preventivi_list`, rimossa, che aveva nomi suoi.
* 2026-08-28 — si aggiungono le due componenti di `is_attiva`: prima la lista nascondeva gli annullati.
* 2026-10-11 — la sintesi dei documenti nati dal preventivo esce dalla vista.

---

{% include-markdown "signature-core.md" %}
