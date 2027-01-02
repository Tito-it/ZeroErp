## 📘 Documentazione Concettuale – Tabella `vendite.articoli_tipologie`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — gli articoli, ognuno col suo tipo di voce
> * [vendite.articoli_gruppi](/dbzero/vendite/tabelle/articoli_gruppi) — il gruppo di voce
> * [vendite.articoli_spesa](/dbzero/vendite/tabelle/articoli_spesa) — la voce di spesa
> * [anagrafiche.soggetti_titoli_iva_ambiti](/dbzero/anagrafiche/tabelle/soggetti_titoli_iva_ambiti) — a quali articoli si applica un titolo IVA
>
> Guide:
>
> * [Il risolutore IVA di riga](/guide/iva-risolutore-di-riga) — dove il tipo di voce decide il codice IVA

---

### 🎯 Scopo Principale

Il catalogo dei tipi di voce: dice di che genere è un articolo, per esempio materia prima o servizi. È un modo di raggruppare diverso dal
gruppo e dalla voce di spesa, e indipendente da loro.

---

### ⭐ Dove il tipo di voce decide qualcosa

Un titolo IVA di un cliente può valere solo per una parte degli articoli, e il tipo di voce è uno dei modi di delimitarlo. Cambiare il
tipo di un articolo può quindi **cambiare il codice IVA** delle sue righe per i clienti che hanno quel titolo.

Per il resto è una classificazione: nessuna stampa o fattura raggruppa per tipo di voce.

---

### ⚠️ Non è la tipologia di listino

Il nome inganna. Come un articolo si vende e si eroga su un contratto lo dice la **tipologia di listino**, che è un'altra colonna
dell'articolo e un altro catalogo. Il tipo di voce non ha effetto sui prezzi né sull'erogazione.

---

### Un tipo in uso non si spegne

Si spegne un tipo che non serve più, senza cancellarlo. Finché un articolo attivo o l'ambito di un titolo IVA lo usa, lo spegnimento è
rifiutato. Il codice è unico, e si scrive in maiuscolo. La descrizione breve è facoltativa.

---

{% include-markdown "signature-core.md" %}
