## 📘 Documentazione Concettuale – Funzione `vendite.fn_preventivo_riga_componenti_preview`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — la distinta
>
> Approfondimento viste:
>
> * [vendite.vw_fattura_righe_esposte](/dbzero/vendite/views/vw_fattura_righe_esposte) — dove l'esposizione in fattura si applica davvero
>
> Approfondimento funzioni:
>
> * [vendite.fn_preventivo_riga_componenti_init](/dbzero/vendite/funzioni/fn_preventivo_riga_componenti_init) — la creazione vera, al salvataggio
> * [catalogo.fn_distinta_alla_data](/dbzero/catalogo/funzioni/fn_distinta_alla_data) — di quali componenti è fatto il kit a una data
> * [vendite.fn_resolve_prezzo_listino_v2](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2) — il prezzo di ogni componente
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — articoli compositi e distinta

---

### 🎯 Scopo Principale

Mostra i componenti di un kit, ciascuno col prezzo suggerito, **prima** che la riga del preventivo esista. Non scrive niente: serve a
riempire la finestra in cui l'operatore controlla i prezzi.

---

### Il giro in cui sta

```text
si sceglie un kit
  → anteprima: un componente per riga, col prezzo suggerito
      prezzo trovato      → campo già compilato, modificabile
      prezzo non trovato  → campo vuoto, col motivo accanto
  → l'operatore conferma o corregge, e salva
  → fn_preventivo_riga_componenti_init crea i componenti coi prezzi scelti
```

L'anteprima non si conserva. Ciò che vale è quello che la creazione scrive.

---

### ⭐ Un prezzo che manca non ferma l'anteprima

Se il listino non ha un prezzo per un componente, quel componente esce senza prezzo e col motivo, e gli altri escono lo stesso. È la
differenza con la creazione, che invece si ferma: qui l'operatore ha ancora modo di scriverlo.

Il resolver riceve anche l'articolo del kit, così un prezzo riservato a quel componente dentro quel kit vince sul suo prezzo da solo.

---

### Quali componenti

Tutti i legami della distinta attivi e in vigore alla data indicata, che di norma è la data del preventivo. Un articolo che non è un kit,
o una data senza distinta, non danno nessuna riga: non è un errore.

Per ognuno escono anche due informazioni della distinta:

* **se è obbligatorio**: un obbligatorio non si spegne e non ammette prezzo zero. Un opzionale entra comunque attivo, e si può spegnere
  dopo sulla riga;
* **come si vedrà in fattura**: nascosto, descrittivo (senza prezzo) o valorizzato (con prezzo e importo suoi, fuori dal totale del kit). È
  solo un'informazione: non decide né i prezzi né quali componenti entrano.

---

### Quantità e unità

La quantità mostrata è il coefficiente della distinta per la quantità del kit. L'unità di misura è quella del componente: quella della riga
del kit, che la funzione riceve, non entra nel calcolo.

---

### Test

* `db/pgtap/catalogo/test-distinta-alla-data-v1.sql` — la distinta letta dalla sede unica.

---

### Note di migrazione

* 2026-05-13 — escono tutti i componenti, non solo quelli esposti in fattura.
* 2026-10-01 — l'esposizione in fattura passa da sì/no a tre modi (brief-db-esposizione-componenti-kit-in-fattura).

---

{% include-markdown "signature-core.md" %}
