## 📘 Documentazione Concettuale – Tabella `vendite.articoli_gruppi`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — gli articoli, ognuno col suo gruppo
> * [vendite.articoli_tipologie](/dbzero/vendite/tabelle/articoli_tipologie) — il tipo di voce, un altro modo di raggruppare
> * [vendite.articoli_spesa](/dbzero/vendite/tabelle/articoli_spesa) — la voce di spesa
> * [anagrafiche.soggetti_titoli_iva_ambiti](/dbzero/anagrafiche/tabelle/soggetti_titoli_iva_ambiti) — a quali articoli si applica un titolo IVA
>
> Guide:
>
> * [Il risolutore IVA di riga](/guide/iva-risolutore-di-riga) — dove il gruppo decide il codice IVA

---

### 🎯 Scopo Principale

Il catalogo dei gruppi di voce: la classificazione più ampia di un articolo. Si può leggere come un totalizzatore, simile a un conto
contabile: imposte, addizionali, bolli, e così via.

---

### ⭐ Dove il gruppo decide qualcosa

Un titolo IVA di un cliente, come un'esenzione o un'aliquota agevolata, può valere solo per una parte degli articoli, e uno dei modi di
delimitarlo è il gruppo di voce. Spostare un articolo da un gruppo all'altro può quindi **cambiare il codice IVA** delle sue righe per i
clienti che hanno quel titolo.

Per il resto il gruppo è una classificazione: si vede sulla scheda dell'articolo, e nessuna stampa o fattura totalizza per gruppo.

---

### Tre classificazioni indipendenti

Gruppo, tipo di voce e voce di spesa sono tre modi diversi di raggruppare gli stessi articoli. Non sono livelli uno dentro l'altro: un
articolo li porta tutti e tre, e sceglierne uno non limita gli altri.

---

### Un gruppo in uso non si spegne

Si spegne un gruppo che non serve più, senza cancellarlo. Finché un articolo attivo o l'ambito di un titolo IVA lo usa, lo spegnimento è
rifiutato. Il codice è unico, e si scrive in maiuscolo.

---

{% include-markdown "signature-core.md" %}
