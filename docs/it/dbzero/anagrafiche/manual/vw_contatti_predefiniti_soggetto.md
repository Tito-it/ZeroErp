## 📘 Documentazione Concettuale – Vista `anagrafiche.vw_contatti_predefiniti_soggetto`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.contatti](/dbzero/anagrafiche/tabelle/contatti) — i contatti, col segno del predefinito
>
> Approfondimento viste:
>
> * [anagrafiche.vw_soggetti_ruoli_dettaglio](/dbzero/anagrafiche/views/vw_soggetti_ruoli_dettaglio) — il dettaglio del ruolo, che espone il predefinito del soggetto
> * [anagrafiche.vw_risorse_umane_dettaglio](/dbzero/anagrafiche/views/vw_risorse_umane_dettaglio) — il dettaglio del rapporto di lavoro, idem
>
> Approfondimento funzioni:
>
> * [script.fn_get_soggetto_dati_by_ruolo](/dbzero/script/funzioni/fn_get_soggetto_dati_by_ruolo) — i dati del soggetto dal ruolo, col suo predefinito
> * [script.fn_get_contatto_default](/dbzero/script/funzioni/fn_get_contatto_default) — un'altra domanda: il predefinito più specifico fra i contesti

---

### 🎯 Scopo Principale

Dice, per ogni soggetto, qual è il suo **contatto predefinito**: quello segnato come predefinito nel contesto del
soggetto, cioè che non appartiene a un ruolo né a un'istanza.

È la sola sede di questa risposta. Chi deve esporre il predefinito di un soggetto la mette in join, invece di
riscrivere la condizione.

---

### Una riga al più per soggetto

Un contesto ha un solo predefinito: lo garantisce l'indice unico sui contatti predefiniti. La vista ha quindi **al più
una riga per soggetto**, e metterla in join non moltiplica le righe di chi la legge. Un soggetto senza predefinito del
suo contesto non ha righe: chi la legge in join esterno trova il contatto vuoto.

{% include-markdown "it/dbzero/anagrafiche/_contatto-predefinito.md" %}

---

### Che cosa non è

Non è «il contatto da usare» per un ruolo o per un'istanza: lì il predefinito può essere un altro, più specifico, e la
scelta fra i contesti la fa `script.fn_get_contatto_default`. Qui c'è solo il contesto del soggetto.

---

### Chi la legge

* `anagrafiche.vw_soggetti_ruoli_dettaglio` e `anagrafiche.vw_risorse_umane_dettaglio`, che la espongono come
  `default_contatto_id`;
* `script.fn_get_soggetto_dati_by_ruolo`, per il profilo.

L'applicazione la può solo leggere.

---

### Test

* `db/pgtap/anagrafiche/test-vw-contatti-predefiniti-soggetto-v1.sql` — un cliente costruito: il suo predefinito, i
  predefiniti di ruolo e d'istanza che non contano, il predefinito che passa a un altro contatto e i tre lettori che lo
  seguono; le due viste di dettaglio leggono la sede e non i contatti.
* `db/pgtap/anagrafiche/test-contatto-predefinito-per-contesto-v1.sql` — la regola del predefinito per contesto.

---

### Note di migrazione

* 2026-12-23 — nasce come sede unica: la stessa condizione era scritta in due viste e in una funzione.

---

{% include-markdown "signature-core.md" %}
