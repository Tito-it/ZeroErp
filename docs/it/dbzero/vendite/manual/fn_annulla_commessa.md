## 📘 Documentazione Concettuale – Funzione `vendite.fn_annulla_commessa`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse](/dbzero/vendite/tabelle/commesse) — la commessa che si annulla
>
> Approfondimento funzioni:
>
> * [vendite.fn_documento_legami](/dbzero/vendite/funzioni/fn_documento_legami) — che cosa si riapre
> * [vendite.fn_documento_ritira_legami](/dbzero/vendite/funzioni/fn_documento_ritira_legami) — la conferma e il ritiro
> * [vendite.fn_cambia_stato_commessa](/dbzero/vendite/funzioni/fn_cambia_stato_commessa) — il verbo che scrive lo stato
> * [vendite.trgfn_doc_guard_annullo_con_legami](/dbzero/vendite/funzioni/trgfn_doc_guard_annullo_con_legami) — ferma l'annullo che salta la conferma
> * [script.fn_check_commessa_annullabile](/dbzero/script/funzioni/fn_check_commessa_annullabile) — ciò che vieta
>
> Guide:
>
> * [Gestione commesse](/guide/gestione-commesse) — l'annullo nel ciclo della commessa

---

### 🎯 Scopo Principale

Annulla una commessa e riapre ciò che la riempiva, non in silenzio: chi annulla vede che cosa si riapre e lo conferma. È la stessa
forma dei verbi di bolla, ordine, preventivo e contratto.

---

### Che cosa succede alle righe non emesse

| La riga di commessa | Che cosa succede |
| --- | --- |
| di un preventivo, ordine, contratto, bolla | si ritira; il documento torna da mandare in commessa; un preventivo `EVASO` torna `ACCETTATO` |
| di un consumo | si ritira; il consumo torna da mandare |
| rettifica di un accredito di reso | l'accredito si annulla |
| onere | si annulla con la commessa |

L'ordine **non cambia stato**: lo stato dell'ordine lo dicono le bolle. Torna solo da mandare in commessa. Una sorgente con righe
anche in un'altra commessa le conserva lì.

---

### Il percorso

1. La commessa si blocca, nel perimetro di chi annulla. Fuori è come inesistente.
2. **Prima ciò che vieta**: con righe già emesse il verbo rifiuta, senza chiedere una conferma inutile.
3. La conferma: chi annulla dichiara **quanti** legami ha visto. Se nel frattempo il numero è cambiato, il verbo si ferma.
4. Il ritiro, ogni riga dal verbo del suo genere.
5. Lo stato d'annullo, preso dal vocabolario, passa dal verbo di stato della commessa: permesso, matrice e condizioni sono i suoi.

Una commessa senza legami si annulla senza conferma. La funzione restituisce quanti legami ha confermato.

---

### Il permesso e il perimetro

Gira coi diritti del proprietario, e solo l'applicazione la può eseguire: per questo cerca la commessa con il perimetro
dell'operatore. L'annullo di una commessa non in bozza chiede l'azione `cambia_stato_commessa`, che controlla il verbo di stato;
quello di una bozza solo il permesso sulla commessa.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — manca la commessa.
* `E_COMMESSA_NON_TROVATA` — non esiste o è fuori dal perimetro.
* `E_COMMESSA_ANNULLA_CON_RIGHE_EMESSE` — ci sono righe già emesse.
* `E_DOC_ANNULLO_CON_LEGAMI` — la conferma manca, o dichiara un numero diverso di legami.

---

### Test

* `db/pgtap/vendite/test-annullo-commessa-v1.sql` — l'annullo, la conferma, ciò che si riapre.
* `db/pgtap/vendite/test-annullo-commessa-rettifica-v1.sql` — la rettifica di un accredito.

---

### Note di migrazione

* 2026-10-12 — nasce il verbo: prima l'annullo non riapriva i documenti che avevano riempito la commessa
  (brief-db-annullo-a-valle-riapre-a-monte).

---

{% include-markdown "signature-core.md" %}
