## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_soggetti_titoli_iva_guard_coerenza`

> **Ultimo aggiornamento**: 2 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_titoli_iva](/dbzero/anagrafiche/tabelle/soggetti_titoli_iva) — i titoli su cui è montata
> * [config.tipi_titolo_iva](/dbzero/config/tabelle/tipi_titolo_iva) — il tipo, che dice se il titolo ha un tetto
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_check_titolo_iva_ambito](/dbzero/anagrafiche/funzioni/fn_check_titolo_iva_ambito) — le regole dell'ambito, comprese le righe su un titolo totale, che non stanno qui
> * [anagrafiche.trgfn_soggetti_titoli_iva_guard_ambito](/dbzero/anagrafiche/funzioni/trgfn_soggetti_titoli_iva_guard_ambito) — chi rifiuta un titolo riportato a «tutto» con le righe di ambito

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_soggetti_titoli_iva_guard_coerenza` tiene la regola del titolo IVA che un controllo di colonna
non può scrivere, perché guarda fuori dalla riga: il plafond c'è se e solo se il tipo ne prevede uno.

---

### ⭐ Il plafond vale sui due versi

Il tipo dice se il titolo ha un tetto che si consuma (`config.tipi_titolo_iva.ha_plafond`), la riga porta il
valore. Il guard rifiuta i due errori:

* **tipo con tetto, plafond assente** (`E_TITOLO_IVA_PLAFOND_MANCANTE`): la funzione di consumo non avrebbe una
  capienza con cui confrontarsi;
* **tipo senza tetto, plafond presente** (`E_TITOLO_IVA_PLAFOND_NON_AMMESSO`): un numero che nessuno consuma, e che
  chi lo legge scambia per un limite. È il verso che si dimentica.

Scatta alla nascita del titolo e quando cambiano il tipo o il plafond. Se il tipo non esiste tace: lo dice la
chiave esterna, che ha la sua voce. I due rifiuti indicano il campo `plafond`.

Gira coi permessi di chi scrive: legge solo il catalogo dei tipi, che non ha la RLS.

---

### ⛔ La regola dell'ambito non sta qui

«Un titolo che vale per tutto non ha righe di ambito» ha una sede sola: `anagrafiche.fn_check_titolo_iva_ambito`,
che la porta come primo motivo. La leggono i due guard dell'ambito: quello sulle righe, quando si aggiunge una voce
a un titolo totale, e quello sul titolo, dopo la scrittura, quando un titolo che ha già le righe viene riportato a
`TUTTO`. Per questo il cambio di ambito non sveglia questo guard.

---

### Parla per primo, perché è prima della scrittura

Il guard gira prima che la riga sia scritta. Le chiavi esterne e i controlli dei padri attivi (il tipo, il codice
IVA, il soggetto, l'emittente) girano dopo, e quelli dei padri attivi solo alla conferma dell'operazione: su una
riga che sbaglia in tutti e due i modi, il messaggio che l'operatore legge è questo, quello di dominio. Lo decide il
momento in cui scattano, non l'ordine dei nomi, che conta solo fra trigger dello stesso momento.

---

### Codici errore

* `E_TITOLO_IVA_PLAFOND_MANCANTE` — tipo con tetto, plafond assente.
* `E_TITOLO_IVA_PLAFOND_NON_AMMESSO` — tipo senza tetto, plafond presente.

---

### Test

* `db/pgtap/anagrafiche/test-soggetti-titoli-iva.sql` — il plafond mancante, quello di troppo, il titolo ben formato
  che si registra.
* `db/pgtap/anagrafiche/test-titoli-iva-restituzione-plafond-v1.sql` — il titolo riportato a «tutto» con un ambito,
  che ora rifiuta il guard d'ambito del titolo, con lo stesso codice.

---

### Note di migrazione

* 2026-12-02 — esce la regola «un titolo per tutto non ha righe di ambito», che era scritta anche in
  `anagrafiche.fn_check_titolo_iva_ambito`: sulla stessa scrittura si controllava due volte. Il trigger smette di
  scattare sul cambio di ambito.

---

{% include-markdown "signature-core.md" %}
