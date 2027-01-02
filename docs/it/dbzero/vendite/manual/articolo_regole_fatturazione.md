## 📘 Documentazione Concettuale – Tabella `vendite.articolo_regole_fatturazione`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — l'articolo a cui la regola appartiene
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — la distinta, che dice come si espone un componente
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — le attività, le cui quantità la regola riguarda
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — le righe, il cui importo non dipende da qui
>
> Guide:
>
> * [Distinta dei kit](/guide/distinta-dei-kit) — i componenti e la loro esposizione
> * [Fatturazione](/guide/fatturazione) — come si aggregano le attività

---

### 🎯 Scopo Principale

Le **regole di fatturazione di un articolo**: come si calcola la quantità del padre di un kit, e con quanti decimali e quale metodo si
arrotondano le quantità.

Ogni articolo ha al massimo una riga. Un articolo senza riga vale come se avesse i valori di default: quantità del padre fissa, tre decimali,
metodo `HALF_UP`.

---

### Che cosa dicono i tre campi

* **Quantità del padre**: `fissa`, cioè quella richiesta; oppure `somma_componenti_flaggate`, cioè la somma dei componenti scelti.
* **Decimali della quantità**: da 0 a 6.
* **Metodo**: `UP`, `DOWN`, `HALF_UP` o `HALF_DOWN`.

⚠️ La regola sulle quantità è della **singola attività**, mai della quantità aggregata di una riga di fattura: arrotondare la somma perderebbe
precisione.

---

### ⛔ Che cosa non si decide qui

* **Gli importi.** L'importo di una riga di fattura è sempre ai centesimi, per ogni articolo.
* **La visibilità dei componenti** di un kit. La dice la distinta, `catalogo.articoli_componenti.esposizione_in_fattura`, e non c'è un'altra
  impostazione.
* **Quali righe nascono da un kit.** In commessa entrano sempre i soli componenti.

---

### Una regola trattiene il suo articolo

Un articolo con una regola non si cancella, e una regola non si aggiunge a un articolo spento. Le modifiche lasciano una versione nello storico.

---

### ⚠️ Che cosa oggi non copre

* **Le regole si leggono ma non si applicano.** La generazione delle righe di fattura le legge e le porta nella chiave di raggruppamento, dove
  non cambiano niente, perché dipendono dall'articolo e l'articolo è già nella chiave. Nessuna funzione del database e nessun servizio
  calcola con loro la quantità di un padre, o arrotonda la quantità di un'attività.
* **Quali componenti sono «flaggati»** non è scritto da nessuna parte: la distinta non ha una colonna che lo dica per questa regola.

---

### Test

* `db/pgtap/vendite/test-articolo-regole-fatturazione.sql` — una riga per articolo, i valori ammessi.

---

### Note di migrazione

* 2026-07-28 — si ritira `visibilita_componenti`, che nessuno applicava.
* 2026-12-26 — si ritirano i parametri sugli importi: l'importo di riga è sempre ai centesimi.

---

{% include-markdown "signature-core.md" %}
