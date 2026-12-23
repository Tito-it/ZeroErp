## 📘 Documentazione Concettuale – Funzione `script.fn_get_sorgente_controparte_sr_id`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — il catalogo, che dichiara la colonna della controparte di ogni tipo
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — la controparte, come ruolo
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il suo conto
>
> Approfondimento funzioni:
>
> * [script.fn_get_sorgente_emittente_sr_id](/dbzero/script/funzioni/fn_get_sorgente_emittente_sr_id) — la gemella: chi emette il documento
>
> Guide:
>
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il modello della provenienza
> * [Gestione Mail](/guide/gestione-mail) — la controparte di una mail viene da qui

---

### 🎯 Scopo Principale

Dato un documento indicato col suo tipo e la sua chiave, risponde alla domanda **«di chi è?»**: la controparte, come
ruolo, e il suo conto quando il documento lo ha.

---

### La colonna la dichiara il catalogo

Ogni tipo di documento dichiara in `config.sorgenti` (`controparte_selector`) quale sua colonna porta la controparte:
il cliente dell'ordine, il destinatario della bolla e del reso, il conto del preventivo. La funzione non ha un elenco
di documenti, e non indovina dalla presenza di una colonna: una bolla ha un mittente e un destinatario, e solo il
catalogo dice quale dei due è la controparte.

Che cosa la colonna porti, un ruolo o un conto, lo dice la sua chiave esterna e non il suo nome
(`script.fn_sorgente_colonna_parte`). La funzione accetta **solo** queste due risposte, e le nomina: una colonna che
porta altro (un emittente fiscale) non è una controparte, ed è un errore di catalogo.

---

### Perché risponde anche il conto

Chi propone i contatti di un documento ha bisogno del conto: alcune scelte dei contatti dipendono dal conto e non dal
solo ruolo.

* La colonna dichiarata è un **conto**: il conto è quello, e il ruolo è quello del conto.
* La colonna dichiarata è un **ruolo**: il conto è quello del documento, se il documento lo ha. Su bolle e resi può
  mancare, ed è uno stato legittimo: il ruolo c'è, il conto resta vuoto.

---

### Vuoto è una risposta, non un errore

Risponde sempre una riga. È tutta vuota quando il tipo non ha una controparte (un inventario), oppure quando il
documento ha quella colonna non compilata. Chi chiama decide che cosa farne: una mail può non avere una controparte.

⛔ Solleva invece quando a essere sbagliato è il catalogo o la domanda: lì un vuoto nasconderebbe un difetto.

---

### Perché è privilegiata

I documenti si vedono per azienda. Coi diritti di chi chiama, il documento di un'altra azienda sarebbe invisibile, e
il controllo che deve rifiutarlo perché è di un altro concluderebbe che non esiste. La funzione vede tutto per
rispondere giusto, e risponde solo due identificativi.

---

### Codici errore

* `E_SORG_CONF` — il tipo manca, è spento o non ha una tabella; oppure la colonna dichiarata non esiste, o non porta
  né un ruolo né un conto.
* `E_SORG_KEY_MISSING` — non arriva nessuna delle due chiavi.
* `E_SORG_NOT_FOUND` — il documento non esiste.

Tipo, chiave e documento li giudica `script.fn_sorgente_documento_richiesto`, prima della colonna.

---

### Test

* `db/pgtap/script/test-sorgente-controparte-v1.sql` — ordine, bolla, preventivo, reso; il conto che manca; la
  colonna dichiarata e non quella presente; le risposte vuote; i rifiuti.
* `db/pgtap/config/test-grammatica-catalogo-sorgenti-entita-v1.sql` — ogni colonna dichiarata nel catalogo esiste e
  porta ciò che deve.

---

{% include-markdown "signature-core.md" %}
