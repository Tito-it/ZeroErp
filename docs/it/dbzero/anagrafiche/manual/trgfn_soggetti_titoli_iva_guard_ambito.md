## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_soggetti_titoli_iva_guard_ambito`

> **Ultimo aggiornamento**: 2 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_titoli_iva](/dbzero/anagrafiche/tabelle/soggetti_titoli_iva) — i titoli su cui è montata
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_check_titolo_iva_ambito](/dbzero/anagrafiche/funzioni/fn_check_titolo_iva_ambito) — la regola, che chiama
> * [anagrafiche.trgfn_soggetti_titoli_iva_ambiti_guard](/dbzero/anagrafiche/funzioni/trgfn_soggetti_titoli_iva_ambiti_guard) — il gemello sulle righe di ambito
> * [script.fn_raise_primo_motivo_se_presente](/dbzero/script/funzioni/fn_raise_primo_motivo_se_presente) — chi solleva il primo motivo, col suo campo

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_soggetti_titoli_iva_guard_ambito` applica le regole dell'ambito quando a cambiare è il titolo e
non le sue righe. Chiama `anagrafiche.fn_check_titolo_iva_ambito`, la stessa del gemello sulle righe, e solleva il
primo motivo, sul campo che il motivo indica: `ambito`.

---

### 🔴 Il lato che si dimentica

Due titoli ristretti diventano un pareggio anche senza che nessuno tocchi le righe di ambito:

* si allarga `valido_al` o si anticipa `valido_dal`;
* si riattiva un titolo spento;
* si cambia il tipo, il titolare o l'emittente;
* si passa un titolo da ristretto a totale con le righe ancora presenti.

In nessuno di questi casi la tabella delle righe viene scritta, e il guard che sta lì non scatta. Le colonne che lo
svegliano sono quelle della chiave del pareggio, più le date e lo stato.

Scatta dopo la modifica, perché la funzione legge il titolo com'è diventato. Alla nascita non serve: un titolo
appena scritto non ha righe di ambito, e la sovrapposizione fra titoli totali la chiude il vincolo di esclusione.

Sul titolo riportato a «tutto» con le righe ancora presenti è l'unico a parlare: la regola non ha altre sedi sul
titolo.

---

### Il campo è quello del motivo

Il guard non sceglie il campo da indicare a chi scrive: lo porta ogni motivo, ed è `ambito`. Anche quando il
pareggio nasce da una data allargata, il punto da correggere è la riga d'ambito che si sovrappone.

---

### Codici errore

* `E_TITOLO_IVA_AMBITO_SOVRAPPOSTO` — il titolo cambiato fa pareggio con un altro.
* `E_TITOLO_IVA_AMBITO_NON_AMMESSO` — il titolo diventa totale con righe di ambito.

---

### Test

* `db/pgtap/anagrafiche/test-soggetti-titoli-iva.sql` — il periodo del padre allargato che fa scattare il guard.
* `db/pgtap/anagrafiche/test-titoli-iva-restituzione-plafond-v1.sql` — il titolo riportato a «tutto» con un ambito,
  rifiutato da qui; la sovrapposizione nata da una data che accende `ambito` e non `valido_al`.

---

### Note di migrazione

* 2026-12-02 — il rifiuto indica il campo del motivo, `ambito`, invece di `valido_al` per ogni motivo. Lo stesso
  giorno il guard di coerenza smette di controllare l'ambito, e il titolo riportato a «tutto» con le righe lo
  rifiuta solo questo.

---

{% include-markdown "signature-core.md" %}
