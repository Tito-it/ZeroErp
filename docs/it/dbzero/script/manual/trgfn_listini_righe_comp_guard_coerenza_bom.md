## 📘 Documentazione Concettuale – Trigger function `script.trgfn_listini_righe_comp_guard_coerenza_bom`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_righe_componenti](/dbzero/vendite/tabelle/listini_righe_componenti) — i prezzi dei componenti di un kit a listino, su cui è montata
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — il legame di distinta contro cui si giudica la riga
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — `is_composito` dell'articolo padre
>
> Approfondimento funzioni:
>
> * [script.trgfn_componenti_guard_coerenza_bom](/dbzero/script/funzioni/trgfn_componenti_guard_coerenza_bom) — il controllo gemello sui componenti dei documenti
> * [catalogo.trgfn_articoli_componenti_guard_componente](/dbzero/catalogo/funzioni/trgfn_articoli_componenti_guard_componente) — tiene sul legame la stessa IVA di padre e figlio
>
> Guide:
>
> * [La distinta dei kit](/guide/distinta-dei-kit) — un legame coi suoi prezzi
> * [Gestione Listini e Pricing](/guide/gestione-listini) — i prezzi dei kit a listino

---

### 🎯 Scopo Principale

Garantisce che una riga dei prezzi dei componenti di un listino sia coerente col suo legame di distinta: il legame
esiste ed è attivo, padre e figlio della riga sono i suoi, e il padre è un kit.

---

### Quattro controlli, un codice

| # | Che cosa verifica |
| --- | --- |
| 1 | il legame di distinta esiste ed è attivo |
| 2 | l'articolo padre della riga è il padre del legame |
| 3 | l'articolo figlio della riga è il componente del legame |
| 4 | l'articolo padre è composito |

Padre e figlio ripetono sulla riga ciò che il legame già dice: i controlli 2 e 3 impediscono che le due cose
divergano. Tutti e quattro sollevano lo stesso codice, e la causa sta nei valori del messaggio. Il legame e il padre
si leggono in una sola lettura.

Il legame che non esiste (metà del controllo 1) lo rifiuta prima il guard dei padri esistenti della tabella, e il
padre non composito con una distinta attiva (controllo 4) non lo lascia nascere il catalogo: qui restano come rete.

È montata `BEFORE INSERT OR UPDATE`, riga per riga, nella fase dei guard, su `vendite.listini_righe_componenti`.

---

### ⭐ Il periodo della riga è quello del legame

Il prezzo di un componente vale per il periodo del suo legame di distinta, e lo tiene la chiave esterna temporale
verso il legame: questa funzione non confronta periodi. Il periodo della riga può cominciare prima della versione di
listino o finire dopo: chi legge un prezzo passa sempre dalla versione, che dice da sola quando vale.

A differenza del gemello sui documenti, qui non c'è una data della testata: il legame si giudica attivo o no, senza
chiedere la distinta a una data.

L'IVA uguale fra padre e figlio non si controlla qui: la tiene il legame di distinta, nel catalogo.

---

### Codici errore

* `E_LISTINO_COMPONENTE_COERENZA_BOM` — uno dei quattro controlli fallisce; la causa (legame mancante o spento,
  padre o figlio diversi da quelli del legame, padre non composito) è nei valori del messaggio e nel dettaglio.

---

### Test

* `db/pgtap/vendite/test-listini-righe-comp-guard-coerenza-bom-v1.sql` — la riga valida, padre e figlio diversi
  dal legame, il legame inesistente fermato prima dal guard dei padri esistenti, il periodo della versione che non
  conta, il padre non composito che il catalogo non lascia nascere.
* `db/pgtap/vendite/test-listino-prezzi-kit-periodo-del-legame-v1.sql` — il prezzo di un componente porta il
  periodo del legame, non quello della versione.

---

### Note di migrazione

* 2026-05-14 — il controllo che il periodo della riga stesse dentro quello del legame è passato alla chiave esterna
  temporale.
* 2026-06-03 — tolto il controllo dell'IVA uguale fra padre e figlio: la regola sta una volta sola, sul legame.
* 2026-12-16 — tolto il controllo che il periodo della riga stesse dentro quello della versione di listino: il
  prezzo di un componente porta il periodo del legame.

---

{% include-markdown "signature-core.md" %}
