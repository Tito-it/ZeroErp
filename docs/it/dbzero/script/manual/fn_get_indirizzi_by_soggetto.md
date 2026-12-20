## 📘 Documentazione Concettuale – Funzione `script.fn_get_indirizzi_by_soggetto`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.indirizzi_soggetti](/dbzero/anagrafiche/tabelle/indirizzi_soggetti) — gli indirizzi del layer soggetto
>
> Approfondimento viste:
>
> * [anagrafiche.vw_indirizzi_resolved_soggetto](/dbzero/anagrafiche/views/vw_indirizzi_resolved_soggetto) — la vista che la funzione filtra, e che si legge al suo posto
>
> Approfondimento funzioni:
>
> * [script.fn_get_indirizzo_by_soggetto](/dbzero/script/funzioni/fn_get_indirizzo_by_soggetto) — un indirizzo solo del soggetto, con la catena fra tipi
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — i due layer e le viste resolved

---

### 🎯 Scopo Principale

Restituisce tutti gli indirizzi del layer soggetto di un soggetto, già composti, ordinati per tipo. Oggi non la chiama
nessuno.

---

### Un filtro della vista del soggetto

La funzione restituisce le righe di `anagrafiche.vw_indirizzi_resolved_soggetto` del soggetto indicato, con le colonne
della vista: è la vista stessa a essere il suo tipo di ritorno, così una colonna aggiunta alla vista arriva anche qui
senza toccare la funzione. Non applica la catena fra tipi e non compone niente.

---

### ⚠️ Che cosa oggi non copre

Nessun oggetto del database né il backend la usa: la chiama solo un pgTAP. Per leggere gli indirizzi del layer soggetto
si legge direttamente la vista `anagrafiche.vw_indirizzi_resolved_soggetto`, di cui la funzione è soltanto un filtro;
per un indirizzo solo, con la catena fra tipi, c'è `script.fn_get_indirizzo_by_soggetto`.

---

### Test

* `db/pgtap/anagrafiche/test-indirizzi-fallback.sql` — il risultato coincide con la vista base sul layer soggetto.

---

### Note di migrazione

* 2026-10-10 — legge la vista che dichiara come tipo di ritorno; prima proiettava tutte le colonne della vista base, e
  restituiva più colonne di quelle dichiarate.

---

{% include-markdown "signature-core.md" %}
