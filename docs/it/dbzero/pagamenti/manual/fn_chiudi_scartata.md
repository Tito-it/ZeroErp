## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_chiudi_scartata`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — le colonne dell'esito dello scarto
> * [pagamenti.vendite_contabili_righe_stati](/dbzero/pagamenti/tabelle/vendite_contabili_righe_stati) — come si riconosce una scartata dal catalogo
>
> Approfondimento viste:
>
> * [pagamenti.vw_incassi_da_risolvere](/dbzero/pagamenti/views/vw_incassi_da_risolvere) — l'elenco da cui la riga esce
> * [pagamenti.vw_vendite_contabili_righe_azioni](/dbzero/pagamenti/views/vw_vendite_contabili_righe_azioni) — il motivo per cui uno scarto non si chiude, sul pulsante spento
>
> Approfondimento funzioni:
>
> * [script.fn_check_scarto_chiudibile](/dbzero/script/funzioni/fn_check_scarto_chiudibile) — se lo scarto si chiude: il verbo ne solleva il primo motivo
> * [pagamenti.fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe) — l'altro gesto, se la scartata era nostra
> * [pagamenti.trgfn_vendite_contabili_righe_guard_distinta_finale](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_distinta_finale) — la porta che ammette questa sola scrittura sotto una distinta registrata
> * [pagamenti.trgfn_vendite_contabili_righe_guard_colonne_verbo](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_colonne_verbo) — chi scrive l'esito, su quale riga e una volta sola
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — «La scartata si chiude, e il denaro da attribuire si risolve»

---

### 🎯 Scopo Principale

Il verbo che chiude una riga scartata sotto una distinta registrata: dice com'è finito il denaro
che non era nostro, `RESTITUITA` (tornato a chi l'aveva mandato) o `SPIEGATA` (si sa perché è
arrivato, e non chiede altro), con una nota facoltativa. Scrive l'esito una volta sola, e la riga
esce dall'elenco degli incassi da risolvere.

---

### ⭐ Un esito, non un cambio di stato

La registrazione lascia le scartate dove sono, senza movimento: sono denaro arrivato che non è
nostro, e restano aperte finché qualcuno dice che cosa ne è stato. Il verbo scrive
`esito_scarto`, `nota_esito_scarto`, `data_esito_scarto` e `user_esito_scarto` (l'operatore di
sessione, non il ruolo del database); lo **stato** della riga non cambia, e la riga non si
ripensa più.

Se invece la scartata era nostra, non si chiude: si ripensa
([fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe)) verso la fattura giusta.

---

### ⚠️ L'unica scrittura sotto una distinta registrata

Sotto una distinta registrata nessuna riga si tocca. Questa è l'eccezione, e passa da due guard:

* [trgfn_vendite_contabili_righe_guard_distinta_finale](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_distinta_finale)
  apre la porta al proprietario della tabella, cioè a un verbo `SECURITY DEFINER`, che cambia
  **solo** le colonne dell'esito;
* [trgfn_vendite_contabili_righe_guard_colonne_verbo](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_colonne_verbo)
  pretende che l'esito si scriva dal proprietario, e solo dove lo scarto si chiude.

---

### Che cosa si chiude

Una riga attiva, scartata (dal catalogo: stato lavorato, senza movimento e senza stato alla
registrazione), senza esito e non ripensata, sotto una distinta registrata. Ogni altro caso è
`E_RIGA_CONTABILE_SCARTO_NON_CHIUDIBILE`, col motivo nel contesto.

⭐ La regola non è scritta nel verbo: la dice
[script.fn_check_scarto_chiudibile](/dbzero/script/funzioni/fn_check_scarto_chiudibile), che il
verbo chiama dopo aver preso la riga sotto lucchetto, e di cui solleva il primo motivo. La
stessa check la leggono il guard delle colonne, la superficie delle azioni e l'elenco.

---

### 🔐 Chi la esegue

È un verbo: `SECURITY DEFINER` col `search_path` fissato, eseguibile dall'applicazione e non da
`PUBLIC`.

* **Il permesso** è la prima riga: l'azione `registra_distinta`. Senza, `E_PERMESSO_NEGATO`.
* **Le porte «GUC + proprietario»** si spengono in entrata.
* **La riga** si prende sotto lucchetto, e **il perimetro** si giudica sulla sua distinta: fuori
  perimetro risponde come inesistente (`E_RIGA_CONTABILE_NON_TROVATA`).

Ritorna l'id della riga.

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi agisce non ha l'azione `registra_distinta`.
* `E_RIGA_CONTABILE_NON_TROVATA` — la riga non esiste o la sua distinta è fuori perimetro.
* `E_RIGA_CONTABILE_SCARTO_NON_CHIUDIBILE` — la riga non ammette la chiusura; il motivo nel
  contesto (`DISTINTA_NON_REGISTRATA`, `NON_ATTIVA`, `NON_SCARTATA`, `GIA_CHIUSA`,
  `RIPENSATA`).
* Un esito fuori da `RESTITUITA` e `SPIEGATA` lo rifiuta il vincolo della colonna.

---

### Test

* `db/pgtap/pagamenti/test-ripensamento-righe-v1.sql` — la scartata si chiude come
  `RESTITUITA`, con la nota, la data e l'autore, ed esce dall'elenco; chiuderla di nuovo o
  chiudere una riga che non è scartata è rifiutato; una scartata chiusa non si ripensa; un
  operatore di un'altra azienda riceve `E_RIGA_CONTABILE_NON_TROVATA`.
* `db/pgtap/pagamenti/test-porta-pagamenti-postura-v1.sql` — eseguibile dall'applicazione, non
  da `PUBLIC`.

---

### Note di migrazione

* 2026-12-14 — nasce con la revisione pagamenti, giro 2b: dopo la registrazione le righe non si
  lavorano più, e la scartata non torna a sospesa; il suo esito si scrive a parte.
* 2026-12-14 — D-G2b-1 (a): la regola passa in `script.fn_check_scarto_chiudibile`, e il verbo ne
  solleva il primo motivo invece di riscriverla.

---

{% include-markdown "signature-core.md" %}
