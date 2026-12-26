## 📘 Documentazione Concettuale – Funzione `script.fn_e_obsoleto`

> **Ultimo aggiornamento**: 21 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_data_operativa](/dbzero/script/funzioni/fn_data_operativa) — il giorno di oggi dell'azienda, contro cui si confronta il ritiro
> * [dbops.trgfn_child_requires_non_obsolete_parent](/dbzero/dbops/funzioni/trgfn_child_requires_non_obsolete_parent) — il guard che vieta le nuove istanze di una voce ritirata
>
> Guide:
>
> * [Mandare in pensione una voce di catalogo](/guide/uso-di-obsoleto) — il ritiro con `obsoleto_dal`, i suoi tre stati e dove è applicato

---

### 🎯 Scopo Principale

Dice se una voce di catalogo è ritirata oggi, cioè se la sua data di ritiro c'è ed è già raggiunta alla data operativa
dell'azienda.

È la sede unica del confronto: la usano i lookup, i guard, le viste, i picker e il ritiro dei processi automatici, e
nessuno lo riscrive a mano. Il significato del ritiro, i suoi tre stati e la ricetta per un catalogo nuovo li spiega la
guida sull'uso di `obsoleto_dal`.

---

### Non risponde mai vuoto

Una data di ritiro assente (voce mai ritirata) o futura (ritiro programmato) dà falso, mai un valore nullo: la sua
negazione è quindi, da sola, il filtro «si può scegliere per il nuovo». «Oggi» è la data operativa, non l'orologio del
server, e la data di ritiro stessa è già un giorno di ritiro.

---

### Test

* `test-emittente-ritirato-v1.sql`, `test-conto-bancario-ritirato-v1.sql` — ritirata oggi sì, con una data futura no.
* `test-processo-vivo-v1.sql` — i lettori del ritiro dei processi chiamano questa funzione, direttamente o con
  `script.fn_processo_ammette_utente_tecnico`, e non guardano la sola presenza della data.

---

{% include-markdown "signature-core.md" %}
