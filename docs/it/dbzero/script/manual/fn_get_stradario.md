## 📘 Documentazione Concettuale – Funzione `script.fn_get_stradario`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stradario](/dbzero/config/tabelle/stradario) — la via di un comune, col suo CAP
> * [config.stradario_generale](/dbzero/config/tabelle/stradario_generale) — la via senza località
> * [config.toponomastica](/dbzero/config/tabelle/toponomastica) — il toponimo (Via, Piazza…)
>
> Approfondimento funzioni:
>
> * [script.fn_search_stradario](/dbzero/script/funzioni/fn_search_stradario) — la ricerca delle vie di un comune che usa il backend
> * [script.fn_search_stradario_generale](/dbzero/script/funzioni/fn_search_stradario_generale) — la ricerca delle vie senza comune che usa il backend
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — stradario e gerarchia geografica

---

### 🎯 Scopo Principale

Cerca le vie per testo: con un comune, quelle dello stradario di quel comune con CAP e
provincia; senza comune, quelle dello stradario generale, senza località.

---

### Due rami, secondo il comune

* **Con il comune**: le vie di `config.stradario` di quel comune, con comune, provincia, CAP e
  posizione. Restituisce solo le vie **vive**: una via soppressa (fusa in un'altra, con
  `obsoleto_dal` valorizzata) non si propone più.
* **Senza comune**: le vie di `config.stradario_generale`. Comune, CAP e provincia escono vuoti,
  l'id della via locale e la posizione escono nulli.

In tutti e due i rami il testo si confronta, senza distinguere maiuscole e minuscole, con
toponimo e nome della via scritti come sono salvati; i risultati sono ordinati per nome della via,
senza limite di righe.

---

### ⚠️ Che cosa oggi non copre

* **Oggi nessuno la usa**: nessun oggetto del database e nessun punto del backend o del frontend
  la chiama; la prova solo un pgTAP. La stessa domanda la fanno `script.fn_search_stradario`
  (per comune) e `script.fn_search_stradario_generale` (senza comune), che sono quelle lette dal
  backend.
* È dichiarata volatile, anche se non scrive niente.
* Un testo nullo non trova niente, nemmeno nel ramo per comune; il testo vuoto le trova tutte.
* Nel ramo senza comune non esclude i toponimi disattivati, a differenza delle due ricerche usate.

---

### Test

* `db/pgtap/dbops/test-fusioni-comune-stradario-v1.sql` (test 32) — la ricerca per comune non
  propone la via soppressa da una fusione.

---

{% include-markdown "signature-core.md" %}
