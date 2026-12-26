## 📘 Documentazione Concettuale – Funzione `script.fn_get_conto_bancario_predefinito`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.conti_bancari](/dbzero/anagrafiche/tabelle/conti_bancari) — il registro degli IBAN
> * [anagrafiche.soggetti_ruoli_conti_bancari](/dbzero/anagrafiche/tabelle/soggetti_ruoli_conti_bancari) — i legami del ruolo, in generale o per un'istanza
> * [anagrafiche.soggetti_conti_bancari](/dbzero/anagrafiche/tabelle/soggetti_conti_bancari) — i legami del soggetto, validi per tutti i suoi ruoli
>
> Approfondimento viste:
>
> * [anagrafiche.vw_conti_bancari_per_ruolo](/dbzero/anagrafiche/views/vw_conti_bancari_per_ruolo) — tutte le candidate di oggi, fra cui la funzione sceglie
>
> Guide:
>
> * [Gestione dei conti bancari](/guide/gestione-conti-bancari) — registro, legami, candidate e scelta del conto

---

### 🎯 Scopo Principale

Dato un ruolo, un uso del conto e, se c'è, un'istanza utility, restituisce il conto da usare: una sola candidata,
scelta con una cascata a sei gradini, oppure niente.

---

### La vista elenca, la funzione sceglie

Le candidate le dà `anagrafiche.vw_conti_bancari_per_ruolo`: i legami del ruolo e quelli del suo soggetto, validi nel
giorno operativo, non bloccati, su un conto attivo e non ritirato. La vista non ne sceglie una. La scelta sta nella
funzione, che la vista non replica: chi deve vedere il ventaglio legge la vista, chi deve avere «il» conto chiama la
funzione.

---

### La cascata: prima l'uso chiesto, poi `GENERICO`

Sull'uso chiesto:

1. il legame del ruolo per l'istanza chiesta, se l'istanza è indicata;
2. il legame del ruolo senza istanza;
3. il legame del soggetto.

Se nessuno risponde e l'uso chiesto non era già `GENERICO`, gli stessi tre gradini sull'uso `GENERICO`. Il primo
gradino che trova un legame vince; dentro un gradino vince il predefinito, poi il legame modificato più di recente.
Nessun conto: la risposta è vuota, e decidere che farne spetta al chiamante.

La riga restituita è una riga della vista, quindi dice anche da dove viene il conto (`fonte` `RUOLO` o `SOGGETTO`) e
con quale uso è stato trovato: `GENERICO` quando è scattato il ripiego. Un uso non indicato vale `GENERICO`.

---

### Legge come chi la chiama

È `STABLE` e gira coi permessi del chiamante: le candidate sono quelle che la vista mostra a chi chiede. Un solo rifiuto,
`E_SOGGETTO_RUOLO_NON_TROVATO`: il ruolo è di un cliente che chi chiama non vede (`script.fn_ruolo_in_perimetro`), e il
ripiego sul conto del soggetto lo nasconderebbe.

---

### ⚠️ Che cosa oggi non copre

Nessun oggetto del database né il backend la usa: la chiamano solo i pgTAP. La scelta del conto d'incasso in maschera
legge la vista e lascia la scelta all'operatore. La funzione resta come risposta per il primo consumatore che deve
decidere il conto da solo.

---

### Test

* `db/pgtap/anagrafiche/test_fn_get_conto_bancario_predefinito.sql` — la cascata ruolo, soggetto e ripiego su
  `GENERICO`.
* `db/pgtap/anagrafiche/test-conti-bancari-istanza-cascata.sql` — il gradino dell'istanza e il suo ripiego.
* `db/pgtap/anagrafiche/test-conto-bancario-ritirato-v1.sql` — un conto ritirato non è più una candidata.
* `db/pgtap/anagrafiche/test_vw_conti_bancari_per_ruolo_gestore.sql` — il ripiego sul legame del soggetto per il ruolo
  gestore.

---

### Note di migrazione

* 2026-11-29 — le candidate escludono anche il conto ritirato, attraverso la vista.
* 2026-12-26 — il ruolo fuori perimetro è un errore (`brief-be-fe-db-verifica-sicurezza-2026-12` §6.13).

---

{% include-markdown "signature-core.md" %}
