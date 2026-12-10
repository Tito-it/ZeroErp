## 📘 Documentazione Concettuale – Funzione `script.fn_check_magazzino_ritirabile`

> **Ultimo aggiornamento**: 10 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.magazzini](/dbzero/magazzino/tabelle/magazzini) — `obsoleto_dal`, il ritiro di un magazzino
> * [magazzino.ubicazioni](/dbzero/magazzino/tabelle/ubicazioni) — `obsoleto_dal`, il ritiro di un'ubicazione
>
> Approfondimento funzioni:
>
> * [script.fn_magazzino_documenti_aperti](/dbzero/script/funzioni/fn_magazzino_documenti_aperti) — i documenti che possono ancora muovere merce
> * [magazzino.fn_modifica_magazzino](/dbzero/magazzino/funzioni/fn_modifica_magazzino) e [magazzino.fn_modifica_ubicazione](/dbzero/magazzino/funzioni/fn_modifica_ubicazione) — i verbi con cui si ritira
>
> Guide:
>
> * [Mandare in pensione una voce di catalogo](/guide/uso-di-obsoleto) — il ritiro, e perché qui la data non può essere futura

---

### 🎯 Scopo Principale

**Dice se un magazzino, o una sua ubicazione, si può ritirare da una certa data.** Risponde `[]` se
sì, altrimenti **tutti** i motivi per cui no. Non scrive e non solleva: a sollevare il primo motivo
sono i controlli delle due tabelle, quando si scrive la data.

Senza ubicazione (`p_ubicazione_id` vuoto) la domanda è sul magazzino intero.

---

### I motivi, nell'ordine

| Motivo | Codice |
| --- | --- |
| la data è dopo oggi | `E_MAG_RITIRO_DATA_FUTURA` |
| dopo quella data c'è ancora un movimento | `E_MAG_RITIRO_PRIMA_DI_UN_MOVIMENTO` |
| c'è ancora merce | `E_MAG_RITIRO_CON_GIACENZA` |
| ci sono blocchi aperti | `E_MAG_RITIRO_CON_BLOCCHI` |
| un documento può ancora muovere merce lì | `E_MAG_RITIRO_CON_DOCUMENTI_APERTI` |
| *solo per un'ubicazione*: contiene ubicazioni in uso | `E_MAG_RITIRO_CON_UBICAZIONI_IN_USO` |

⭐ **La merce si guarda posizione per posizione**, non in totale: un lotto a +2 e un altro a −2 dello
stesso articolo non fanno un magazzino vuoto.

Ogni motivo porta la frase già composta nei `valori`, e una chiave `magazzino.ritiro.blocco.*` per chi
la mostra.

---

### Errori

* `E_MAG_CHIAMATA_NON_VALIDA` — manca il magazzino o la data (sollevato): rispondere `[]` vorrebbe
  dire «si può» a una domanda non fatta.

---

### Test

* `db/pgtap/magazzino/test-ritiro-magazzini-ubicazioni-v1.sql` — ogni motivo, e il loro ordine;
* `db/pgtap/magazzino/test-fn-scrivi-movimento-controlli-v1.sql` (28) — la merce per posizione.

---

### Note di migrazione

* 2026-12-10 — nasce con il ritiro di magazzini e ubicazioni (`brief-db-revisione-magazzino`).

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
