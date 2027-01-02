## 📘 Documentazione Concettuale – Tabella `vendite.fatturazione_lotti_gruppi`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto
> * [vendite.fatturazione_lotti_esiti](/dbzero/vendite/tabelle/fatturazione_lotti_esiti) — com'è andato ciascun documento
>
> Approfondimento viste:
>
> * [vendite.vw_dash_competenza_gruppi](/dbzero/vendite/views/vw_dash_competenza_gruppi) — i gruppi da cui l'operatore sceglie
>
> Approfondimento funzioni:
>
> * [vendite.fn_build_gruppo_fatturabile_key](/dbzero/vendite/funzioni/fn_build_gruppo_fatturabile_key) — la forma della chiave
> * [vendite.fn_esito_gruppi_giro](/dbzero/vendite/funzioni/fn_esito_gruppi_giro) — il consuntivo: richiesti contro serviti

---

### 🎯 Scopo Principale

Registra il perimetro di un lotto mirato: quali gruppi fatturabili quel lotto ha il permesso di lavorare, una riga per
gruppo.

| Contenuto | Significato |
| --- | --- |
| **righe presenti** per un lotto | lotto **mirato**: la pipeline lavora **solo** quei gruppi |
| **nessuna riga** per un lotto | **nessuna restrizione**: è il giro schedulato, che lavora tutto ciò che trova |

---

### ⭐ L'assenza di criterio è un criterio

Non esiste un flag «lotto mirato» da valorizzare. Un lotto senza righe si comporta come un giro di massa.

⛔ Per questo qui non si scrivono righe «per completezza»: scriverle trasformerebbe un giro di massa in un giro mirato.

---

### Solo il permesso, non l'esito

La tabella risponde a una domanda sola: **quali** documenti. Com'è andato ciascuno lo dice
`vendite.fatturazione_lotti_esiti`, che ha una riga anche per i documenti dei giri senza perimetro. Quanti documenti un
lotto ha preso in carico si conta là: qui, su un giro di massa, la risposta sarebbe zero.

Un documento tolto dal giro **resta** nel perimetro: il lotto ricorda di averlo preso in carico.

---

### ⚠️ Perché una tabella e non un parametro di chiamata

Gli step della pipeline ricevono **solo il lotto**, e ricostruiscono tutto dalla sua riga. I parametri con cui il giro
è stato chiesto non arrivano agli step.

**Conseguenza meno ovvia**: rilanciare o far avanzare uno step lavora su un lotto **esistente**. Se il perimetro fosse
un parametro di chiamata, un rilancio lo perderebbe e **allargherebbe in silenzio** il lotto mirato a tutto ciò che
trova. Persistendolo, il rilancio riproduce lo stesso perimetro per costruzione.

---

### Perché non nel `meta` del lotto

* Il `meta` è già il canale di **configurazione** della pipeline: metterci dati di **perimetro** sovraccarica un campo
  che ha già un ruolo.
* Il filtro serve dentro la selezione delle attività, dove confrontare con una tabella è naturale e indicizzabile,
  mentre un JSON andrebbe destrutturato.
* Una tabella porta **audit e `tx_id` veri**: il perimetro di un lotto fiscale è un dato da poter ricostruire a
  distanza di tempo.

---

### Regole principali

* Un gruppo compare **una volta sola** per lotto: chiederlo due volte non è un errore da propagare.
* Le righe seguono il lotto: senza il loro lotto non significano nulla.
* Una chiave vuota è rifiutata: vorrebbe dire «nessun gruppo» e si confonderebbe con «nessuna restrizione», cioè **il
  contrario** di quello che l'operatore ha chiesto.
* `gruppo_key` **non è una chiave esterna**: è una chiave di dominio calcolata, e un gruppo può legittimamente riferirsi
  a un documento che nel frattempo ha cambiato stato. ⛔ Non si costruisce a mano: si usa sempre
  `vendite.fn_build_gruppo_fatturabile_key`.

---

### Nessun indice dedicato al lotto, e non è una dimenticanza

Il vincolo univoco su lotto e gruppo comincia dal lotto, e copre già l'unico accesso previsto: i gruppi di *un* lotto.
Un secondo indice sul solo lotto sarebbe ridondante, e lo segnalerebbe
[dbops.vw_indici_ridondanti_prefisso](/dbzero/dbops/views/vw_indici_ridondanti_prefisso).

---

### Chi la popola

Il **backend**, alla creazione del lotto e **nella stessa transazione**, non uno step della pipeline: non esiste un modo
di passare i gruppi «allo step».

---

### Test

* `db/pgtap/vendite/test-emissione-mirata-gruppi-fatturabili-v1.sql` — il lotto mirato lavora solo i suoi gruppi.
* `db/pgtap/rls/test-rls-lotti-satelliti.sql` — il perimetro di chi legge.

---

### Note di migrazione

* 2026-07-27 — nasce con l'emissione mirata (brief-db-emissione-fattura-per-documento-sorgente).
* 2026-09-07 — l'esito di ciascun documento, che stava qui, passa a `vendite.fatturazione_lotti_esiti`
  (brief-db-esito-gruppo-lotto §15).

---

{% include-markdown "signature-core.md" %}
