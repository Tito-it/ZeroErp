## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_plafond_restituibile`

> **Ultimo aggiornamento**: 2 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_titoli_iva_movimenti](/dbzero/anagrafiche/tabelle/soggetti_titoli_iva_movimenti) — il registro da cui legge consumi e restituzioni
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — la riga rettificata, la sua fattura e le righe che la rettificano
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_restituisci_plafond_nota_credito](/dbzero/anagrafiche/funzioni/fn_restituisci_plafond_nota_credito) — la madre della restituzione, che scrive quanto questa funzione permette
> * [anagrafiche.trgfn_soggetti_titoli_iva_movimenti_guard_documento](/dbzero/anagrafiche/funzioni/trgfn_soggetti_titoli_iva_movimenti_guard_documento) — il guard del registro, che rifiuta una restituzione oltre quanto questa funzione permette
>
> Guide:
>
> * [Il risolutore IVA di riga](/guide/iva-risolutore-di-riga) — il plafond, chi lo consuma e chi lo restituisce

---

### 🎯 Scopo Principale

`anagrafiche.fn_plafond_restituibile` dice quanto plafond una riga di fattura rettificata può ancora restituire a un
titolo IVA. È la sede unica dei due tetti della restituzione: la madre della restituzione la legge per sapere
quanto scrivere, il guard del registro per sapere quanto accettare. Così quello che la madre scrive è esattamente
quello che il registro accetta.

---

### ⭐ I due tetti, e vale il più stretto

* **la riga rettificata**: il suo consumo sul titolo, meno quanto le note di credito che la rettificano hanno già
  restituito;
* **la fattura rettificata**: il suo consumo netto sul titolo, con le righe negative col loro segno, meno quanto è
  già stato restituito verso le sue righe.

Il restituibile è il minore dei due, e mai sotto zero. Un consumo negativo conta come zero: una riga di sconto non
ha niente da restituire.

Per esempio: una fattura consuma 300 su una riga e 200 su un'altra. Due rettifiche della prima riga da 240
ciascuna restituiscono 240 e poi 60: al secondo giro la riga ha ancora 60 da rendere, la fattura 260, e vale la
riga.

---

### Che cosa ritorna

Una riga sempre, anche senza movimenti: il consumo della riga, il già restituito alla riga, il consumo netto della
fattura, il già restituito alla fattura e il restituibile. Le quattro parti servono al guard, che le scrive nel
contesto del rifiuto. I restituiti sono negativi o zero, come i movimenti di nota di credito.

---

### Le regole della chiamata

* **Non scrive**: è `STABLE`. Chiamata dalla madre dentro il ciclo delle righe della nota, ogni chiamata vede i
  movimenti che le righe precedenti hanno appena scritto: in una nota con più righe il tetto della fattura si
  consuma nell'ordine delle righe.
* **Legge con i diritti di chi la chiama** (`SECURITY INVOKER`): dalla madre con la policy dell'operatore, dal guard
  coi privilegi del proprietario.
* **Non prende lucchetti**: il lucchetto sul titolo lo prende la madre prima di chiamarla.
* ⚠️ **La scala dello zero**: è una funzione SQL, e PostgreSQL non riporta il risultato alla scala dichiarata. Uno
  zero può uscire `0` o `0.00`. I due chiamanti lo leggono in variabili ancorate al registro, che fissano la scala.

---

### Codici errore

Nessuno: non rifiuta niente. I rifiuti sono della madre e del guard.

---

### Test

* `db/pgtap/anagrafiche/test-titoli-iva-restituzione-plafond-v1.sql` — le quattro parti e il restituibile sul
  residuo della riga, su quello della fattura e su uno sconto; madre e guard che la chiamano senza ricalcolare i
  tetti per conto loro.

---

### Note di migrazione

* 2026-12-02 — nasce. Prima la madre della restituzione e il guard del registro calcolavano i due tetti ciascuno
  per conto suo, con le stesse quattro letture e due formule diverse che davano lo stesso numero: due copie della
  stessa regola.

---

{% include-markdown "signature-core.md" %}
