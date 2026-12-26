## 📘 Documentazione Concettuale – Funzione `script.fn_check_versione_listino_clonabile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — la versione da copiare
>
> Approfondimento funzioni:
>
> * [vendite.fn_clona_versione_listino](/dbzero/vendite/funzioni/fn_clona_versione_listino) — il verbo, che la chiama e solleva il primo motivo
>
> Guide:
>
> * [Gestione dei listini](/guide/gestione-listini) — la copia di una versione
> * [Linee guida SQL](/linee-guida-sql) — §12.5, le azioni per riga: la madre chiama la check

---

### 🎯 Scopo Principale

Dice perché una versione di listino non si può copiare in una versione nuova che comincia a una certa data; se si può,
risponde con un elenco vuoto.

La chiama il verbo della copia, che rifiuta col primo motivo. Non solleva errori.

---

### La copia non comincia prima della versione da cui nasce

L'unico motivo è `CLONE_PRIMA_DELLA_SORGENTE`, col codice `E_LISTINO_VERSIONE_CLONE_PRIMA_DELLA_SORGENTE`: la data di
inizio proposta precede l'inizio della versione copiata. I valori della frase sono la data proposta, la versione
copiata e il suo inizio.

* Una decorrenza nel passato è ammessa: i documenti già emessi non si correggono da soli, e lo dice il dialogo.
* Senza una data, e per una versione inesistente o fuori dal perimetro di chi chiama, non ci sono motivi.

---

### ⭐ Si copia da qualunque stato

Non c'è un motivo di stato: si copia anche da una bozza. Per questo «Clona» non ha un pulsante spento né una riga nel
registro delle azioni della lista: senza una data la check risponde sempre che si può copiare.

---

### Codici errore

* `E_LISTINO_VERSIONE_CLONE_PRIMA_DELLA_SORGENTE` — non lo solleva: è il codice che porta nel motivo.

---

### Test

* `test-fn-chiudi-clona-versione-listino-v1.sql` — la copia che comincerebbe prima della versione è rifiutata; la copia
  da una data futura e da una bozza riesce.

---

### Note di migrazione

* 2026-10-29 — nasce col modello del documento di vendita: la regola stava nel backend dei listini.

---

{% include-markdown "signature-core.md" %}
