## 📘 Documentazione Concettuale – Funzione `script.fn_check_indirizzo_duplicato`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.indirizzi_dettaglio](/dbzero/anagrafiche/tabelle/indirizzi_dettaglio) — i civici fra cui si cerca il doppione
> * [config.stradario](/dbzero/config/tabelle/stradario) — la via locale: via generale, comune e codice postale
>
> Approfondimento viste:
>
> * [anagrafiche.vw_indirizzi_dettaglio](/dbzero/anagrafiche/views/vw_indirizzi_dettaglio) — i civici con la loro chiave normalizzata, dove avviene la ricerca
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_build_indirizzo_normalizzato](/dbzero/anagrafiche/funzioni/fn_build_indirizzo_normalizzato) — la sola formula della chiave del civico
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — l'unicità del civico (R7) e la normalizzazione

---

### 🎯 Scopo Principale

Cerca fra i civici già registrati quelli uguali o simili a un indirizzo che si sta per creare, e dice per ciascuno se è
proprio lo stesso. Serve alla maschera che inserisce un indirizzo, prima di scriverlo.

---

### La via si indica in due modi

* **Per id**: chi chiama conosce già la via locale e la passa.
* **Per componenti**: via generale e comune, con il codice postale se lo si conosce. La funzione cerca la via locale fra
  quelle **vive**: una via soppressa ha la stessa terna di quella che ne ha preso il posto, e non va confusa con lei.

Senza né l'id né la coppia via generale e comune la domanda non ha senso, e la funzione la rifiuta. Se invece la coppia
non corrisponde a nessuna via locale, non c'è doppione possibile e la risposta è vuota.

---

### La chiave è quella con cui il civico è stato salvato

La stringa da cercare la compone `anagrafiche.fn_build_indirizzo_normalizzato`, la stessa formula che scrive la chiave
sul civico quando nasce. La ricerca è per prefisso, sulla via scelta:

* con il civico indicato, trova quel civico e le sue varianti più lunghe (scala, piano, interno in più);
* senza civico, trova i civici della via.

Ogni riga dice se è un doppione esatto o solo simile. Gli esatti vengono prima; la risposta porta al più cinque righe.
La funzione non scrive e non blocca: decide la maschera che cosa farne, e il doppione esatto lo rifiuta comunque
l'unicità del civico sulla tabella.

---

### ⚠️ Che cosa oggi non copre

Quando la via si indica per componenti **senza** codice postale, la funzione prende una sola via locale, la prima per
numero, fra quelle vive della coppia via generale e comune. Lo stesso nome di via nello stesso comune può però esistere
con codici postali diversi (la chiave della via locale è la terna): un civico già registrato sotto un altro codice
postale non viene segnalato.

---

### Codici errore

* `E_ADMIN_VALIDAZIONE` — non è indicata né la via per id né la coppia via generale e comune.

---

### Test

* `db/pgtap/anagrafiche/test-indirizzo-normalizzato-formula-unica-v1.sql` — la funzione trova uguale il civico salvato,
  con e senza piano: la sua formula e quella del civico sono la stessa.
* `db/pgtap/anagrafiche/test-indirizzi-dettaglio-unicita-v1.sql` — la funzione dice la stessa cosa dell'indice di
  unicità del civico.

---

{% include-markdown "signature-core.md" %}
