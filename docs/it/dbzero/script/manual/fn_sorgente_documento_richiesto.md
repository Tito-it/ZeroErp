## 📘 Documentazione Concettuale – Funzione `script.fn_sorgente_documento_richiesto`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — il catalogo dei tipi di documento
>
> Approfondimento funzioni:
>
> * [script.fn_sorgente_documento](/dbzero/script/funzioni/fn_sorgente_documento) — il BB che risolve il documento, e non solleva
> * [script.fn_get_sorgente_emittente_sr_id](/dbzero/script/funzioni/fn_get_sorgente_emittente_sr_id) — chi emette il documento: la usa
>
> Guide:
>
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il modello della provenienza, e chi risponde a che cosa

---

### 🎯 Scopo Principale

Dato il tipo di un documento e la sua chiave, risponde il documento e la tabella in cui vive, oppure si ferma con un
errore. È per chi non può proseguire senza il documento.

---

### Il primo passo comune di chi chiede una parte del documento

Tre funzioni chiedono «di chi è questo documento» per una parte diversa: l'emittente, la controparte, le altre parti
(`script.fn_get_sorgente_controparte_sr_id`, `script.fn_get_sorgente_altre_parti`). Prima di guardare la loro colonna
devono sapere tutte la stessa cosa: il tipo è buono, la chiave c'è, il documento esiste. Quella parte sta qui, una
volta; a loro resta quale colonna leggere e come tradurla.

⭐ Scritta tre volte, la stessa domanda aveva già due risposte: il documento che non esiste riceveva un codice se si
chiedeva l'emittente e un altro se si chiedeva la controparte.

---

### Due funzioni per due bisogni

| | `script.fn_sorgente_documento` | questa |
| --- | --- | --- |
| il documento non si trova | risponde vuoto | solleva |
| per chi è | chi disegna una lista: una provenienza che non si risolve fa sparire un'azione, non rompe la pagina | chi deve decidere qualcosa sul documento: un vuoto diventerebbe un controllo che non controlla |

Il documento lo cerca sempre la prima: qui non c'è una seconda lettura.

---

### Prima il documento, poi la colonna

I controlli sul tipo, sulla chiave e sull'esistenza del documento vengono prima di quelli che ogni funzione fa sulla
sua colonna. Di un documento che non esiste si dice che non esiste, anche se il catalogo ha un altro difetto.

---

### Con quali diritti legge

Coi diritti di chi la chiama. Le tre funzioni che la usano sono privilegiate, e chiamata da loro vede ogni documento:
serve a distinguere «non esiste» da «è di un'altra azienda». Chiamata da chi ha un perimetro, un documento fuori
perimetro è come un documento che non esiste.

L'ultimo argomento è il nome della funzione che chiede: finisce nel registro degli errori, così l'errore dice chi
stava chiedendo.

---

### Codici errore

* `E_SORG_CONF` — il tipo manca, non esiste, è spento o non dichiara una tabella.
* `E_SORG_KEY_MISSING` — non arriva nessuna delle due chiavi.
* `E_SORG_NOT_FOUND` — il documento non esiste. Un codice solo, qualunque parte si stesse chiedendo.

---

### Test

* `db/pgtap/script/test-sorgente-controparte-v1.sql` — i tre rifiuti chiesti per la controparte e per le altre
  parti, anche sul tipo che non ha una controparte.
* `db/pgtap/vendite/test-sorgente-testate-due-grammatiche-v1.sql` — gli stessi codici chiesti per l'emittente.

---

{% include-markdown "signature-core.md" %}
