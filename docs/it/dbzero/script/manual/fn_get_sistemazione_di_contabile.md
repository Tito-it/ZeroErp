## 📘 Documentazione Concettuale – Funzione `script.fn_get_sistemazione_di_contabile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.sistemazioni](/dbzero/pagamenti/tabelle/sistemazioni) — il registro che legge, fuori dalla row security
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta di cui si chiede l'atto
> * [pagamenti.vendite_contabili_lotti](/dbzero/pagamenti/tabelle/vendite_contabili_lotti) — il legame distinta-lotto, dove la risposta serve
>
> Approfondimento funzioni:
>
> * [pagamenti.trgfn_vendite_contabili_lotti_guard_sistemazione](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_lotti_guard_sistemazione) — il guard che la chiama, l'unico lettore
> * [pagamenti.fn_conferma_sistemazione](/dbzero/pagamenti/funzioni/fn_conferma_sistemazione) — chi scrive il legame atto-distinta
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — le sistemazioni, per chi non è tecnico

---

### 🎯 Scopo Principale

Dice se una **distinta contabile è nata da un atto di sistemazione**, e quale: un
id, letto **fuori dalla row security**.

---

### ⭐ Perché esiste: girando il verso, la domanda si è capovolta

Prima la contabile **portava** il riferimento all'atto
(`vendite_contabili.compensazione_id`), e chiedersi *«è nata da una
compensazione?»* voleva dire guardare una colonna della riga.

Girato il verso quella colonna non c'è più: **lo sa l'atto**. La domanda
è diventata una lettura su **un'altra tabella** — e quell'altra tabella ha la row
security.

### 🔴 E lì c'era un varco, chiuso prima di aprirlo

Il guard che ne ha bisogno gira su `pagamenti.vendite_contabili_lotti` ed è
`SECURITY INVOKER`. Leggendo `sistemazioni` sotto RLS, per un utente fuori
perimetro l'atto **non c'è** → il guard **lascia passare**.

⚠️ E non è teorico: la contabile di una
**compensazione** è una distinta **interna** — centro dedicato, nessun canale — e
le distinte interne sono **visibili a tutti**.

> 🔴 Quindi un operatore dell'azienda B **vede** la distinta di compensazione
> dell'azienda A, e senza questa funzione potrebbe agganciarla a un proprio lotto
> di fatturazione: il guard non vedrebbe l'atto che c'è dietro, e tacerebbe.

### ⚠️ Non allarga niente

Un id su una distinta che il chiamante ha **già nominato**. Nessun importo,
nessun documento, nessun cliente: chi chiede scopre solo che quella distinta *è
impegnata* — che è esattamente ciò che gli serve sapere per non impegnarla due
volte.

### Regole principali

* `uq_sistemazioni_contabile` garantisce che la riga sia **una sola**: niente
  `ORDER BY` da scegliere, niente scommesse.
* È `STABLE`, con `search_path` bloccato.
* ⚠️ Dipende dalla RLS abilitata e **non forzata**, come le sorelle.
* Su una distinta non indicata risponde vuoto, e non solleva mai: a decidere è il guard.

---

### Test

* `db/pgtap/pagamenti/test-sistemazioni-giro-completo.sql` — il giro completo delle sistemazioni, compreso il guard che
  rifiuta di agganciare a un lotto la distinta nata da un atto (`E_CONTABILE_SISTEMAZIONE_CON_LOTTO`).

---

### Note di migrazione

* Il riferimento all'atto stava sulla distinta (`vendite_contabili.compensazione_id`); quando il legame passa all'atto,
  nasce questa funzione perché il guard possa chiederlo fuori dalla row security.

---

{% include-markdown "signature-core.md" %}
