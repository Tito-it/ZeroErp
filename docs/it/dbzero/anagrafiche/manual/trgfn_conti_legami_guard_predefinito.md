## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_conti_legami_guard_predefinito`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_conti_bancari](/dbzero/anagrafiche/tabelle/soggetti_conti_bancari) — il legame del conto col soggetto, dove la regola del predefinito è raccontata
> * [anagrafiche.soggetti_ruoli_conti_bancari](/dbzero/anagrafiche/tabelle/soggetti_ruoli_conti_bancari) — il legame col ruolo e la sua istanza, con la stessa regola
>
> Approfondimento funzioni:
>
> * [script.fn_get_conto_bancario_predefinito](/dbzero/script/funzioni/fn_get_conto_bancario_predefinito) — la scelta del conto, che legge il predefinito
>
> Guide:
>
> * [Gestione dei conti bancari](/guide/gestione-conti-bancari) — i due legami e la scelta del conto

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_conti_legami_guard_predefinito` dà il rifiuto parlante della regola del predefinito sui due
legami dei conti: un legame predefinito non è bloccato, e non si sovrappone nel tempo a un altro predefinito dello
stesso possessore e uso.

---

### Una funzione, due legami

La regola del predefinito, e perché è fatta così, la raccontano le schede dei due legami: questa pagina dice solo
come il guard la applica. È montato sui due legami, prima di ogni nascita e di ogni modifica, in fase `a12`, e
scatta solo quando la riga che si scrive è predefinita. Si capisce da sé su quale tabella sta, e cambia solo chi è
il possessore:

* sul legame del soggetto, il soggetto;
* sul legame del ruolo, il ruolo con la sua istanza, dove un'istanza vuota vuol dire «tutto il ruolo»: il
  predefinito di un'istanza e quello di tutto il ruolo non si incontrano.

Montato su un'altra tabella, si rifiuta di lavorare (`E_DBOPS_CHIAMATA_NON_VALIDA`).

---

### Prima il blocco, poi il periodo

Un predefinito bloccato è rifiutato per primo, col campo `bloccato`: il blocco toglie il legame dalla scelta, il
predefinito è la scelta. Poi il guard cerca un altro predefinito dello stesso possessore e dello stesso uso il cui
periodo tocca quello della riga, date comprese e date vuote senza limite; se lo trova rifiuta col campo
`predefinito`, e il contesto nomina l'altro legame. Due periodi contigui, uno che finisce il giorno prima che
l'altro cominci, non si toccano.

Giudica i valori della riga che si scrive, non li rilegge. I vincoli delle tabelle dicono la stessa cosa e restano
come rete: il CHECK «predefinito non bloccato» e le esclusioni sul periodo fermano anche due scritture concorrenti,
che il guard non vede l'una dell'altra. Il guard serve a dare il codice di dominio e il campo, al posto del rifiuto
generico del vincolo.

---

### Codici errore

* `E_CONTO_PREDEFINITO_BLOCCATO` — un legame predefinito e bloccato.
* `E_CONTO_PREDEFINITO_SOVRAPPOSTO` — un altro predefinito dello stesso possessore e uso in un periodo che si
  sovrappone.
* `E_DBOPS_CHIAMATA_NON_VALIDA` — il guard è montato su una tabella che non è un legame di conto.

---

### Test

* `db/pgtap/anagrafiche/test-conti-bancari-forma-e-legami-v1.sql` — un predefinito bloccato non nasce e un
  predefinito non si blocca; due predefiniti dello stesso ruolo e uso sovrapposti sono rifiutati, due contigui
  passano; il predefinito di un'istanza e quello di tutto il ruolo convivono; due predefiniti del soggetto
  sovrapposti sono rifiutati.
* `db/pgtap/anagrafiche/test-conti-bancari-istanza-cascata.sql` — due predefiniti sovrapposti per ruolo, istanza e
  uso.

---

{% include-markdown "signature-core.md" %}
