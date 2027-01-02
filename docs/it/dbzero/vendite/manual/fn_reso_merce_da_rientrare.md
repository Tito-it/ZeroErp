## 📘 Documentazione Concettuale – Funzione `vendite.fn_reso_merce_da_rientrare`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt_righe_prelievi](/dbzero/vendite/tabelle/ddt_righe_prelievi) — che cosa era uscito con la bolla
> * [vendite.resi_righe_rientri](/dbzero/vendite/tabelle/resi_righe_rientri) — che cosa rientra
> * [magazzino.magazzini](/dbzero/magazzino/tabelle/magazzini) — se il magazzino ha le ubicazioni
>
> Approfondimento funzioni:
>
> * [script.fn_check_reso_merce](/dbzero/script/funzioni/fn_check_reso_merce) — i motivi che fermano la conferma
> * [vendite.fn_reso_muove_merce](/dbzero/vendite/funzioni/fn_reso_muove_merce) — se il reso ha almeno una voce
> * [vendite.fn_conferma_reso](/dbzero/vendite/funzioni/fn_conferma_reso) — crea i rientri automatici
> * [vendite.fn_ddt_merce_da_movimentare](/dbzero/vendite/funzioni/fn_ddt_merce_da_movimentare) — la gemella della bolla
>
> Guide:
>
> * [Gestione magazzino](/guide/gestione-magazzino) — il rientro del reso

---

### 🎯 Scopo Principale

Elenca la merce che un reso deve far rientrare in magazzino: una voce per riga, o una per componente quando è uscito un kit smontato.

Per ogni voce dice quanto dovrebbe rientrare, quanto è già coperto dai rientri scritti e se il rientro può nascere da sé. È la sede unica della regola: la leggono la conferma, la sua check e il pannello dei rientri.

---

### Rientra ciò che era uscito

Una voce non si ricava dall'articolo, ma dai **prelievi** della riga di bolla d'origine:

* se era uscita la riga, rientra la riga;
* se erano usciti i componenti di un kit, rientrano i componenti;
* se la riga di bolla non ha prelievi, la bolla non aveva mosso merce e la riga di reso **non ha voci**.

Come si muove un kit l'ha già deciso lo scarico, e qui non si riscrive. Un reso senza nessuna voce non tocca il magazzino.

Contano solo le righe attive del reso.

---

### Quanto dovrebbe rientrare

* **La riga**: la quantità resa, in unità base.
* **Un componente**: in **proporzione** a quanto ne era uscito con la riga. Reso un kit su due, rientra metà di ogni componente.

La proporzione si arrotonda a sei decimali, e la voce dice se è **esatta**, cioè senza resto: un pezzo non si arrotonda, e dove c'è un resto decide l'operatore.

---

### Il rientro automatico

Una voce è automatica quando non c'è niente da scegliere:

* la merce era uscita con **un solo prelievo**;
* il magazzino di rientro **non ha ubicazioni**;
* la proporzione è esatta;
* sulla riga di reso **nessuno ha ancora scritto un rientro**.

I rientri automatici li crea la conferma. La check della merce li conta come se ci fossero già: il pulsante parla prima della conferma, e deve dire la stessa cosa.

⭐ **Chi scrive un rientro si prende la riga intera.** Da quel momento nessun'altra voce di quella riga è automatica. È così che si dice «di questo kit è tornato solo questo»: si scrivono i componenti tornati, e gli altri non rientrano.

---

### Non giudica

Non solleva motivi e non scrive. Che i rientri coprano le voci, che il magazzino ci sia e che non rientri più di quanto era uscito lo dice `script.fn_check_reso_merce`.

---

### Test

* `db/pgtap/magazzino/test-reso-carico-v1.sql` — la voce automatica, quella con due prelievi da scegliere, l'articolo non gestito che non ha voci.
* `db/pgtap/magazzino/test-reso-carico-kit-seriali-v1.sql` — i componenti in proporzione, il kit tornato senza un pezzo, il magazzino con le ubicazioni.

---

### Note di migrazione

* 2026-09-28 — nasce col rientro in magazzino della merce resa (brief-db-magazzino-lotto-3-bis-carico-da-reso).

---

{% include-markdown "signature-core.md" %}
