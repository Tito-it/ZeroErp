## 📘 Documentazione Concettuale – Funzione `script.fn_clone_catasto_from_parent_by_istanza`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.istanze_utilities](/dbzero/anagrafiche/tabelle/istanze_utilities) — la precedente e l'unità dell'istanza
> * [anagrafiche.catasto_unita_immobiliari](/dbzero/anagrafiche/tabelle/catasto_unita_immobiliari) — dove nasce la copia
>
> Approfondimento funzioni:
>
> * [script.fn_get_catasto_source_by_istanza](/dbzero/script/funzioni/fn_get_catasto_source_by_istanza) — trova l'unità della precedente
> * [anagrafiche.trgfn_iu_clone_catasto_from_parent](/dbzero/anagrafiche/funzioni/trgfn_iu_clone_catasto_from_parent) — il trigger che la chiama, quando nasce il legame con la precedente
> * [anagrafiche.trgfn_iu_sync_catasto_unita_indirizzo](/dbzero/anagrafiche/funzioni/trgfn_iu_sync_catasto_unita_indirizzo) — lega poi la copia al civico dell'istanza
>
> Guide:
>
> * [Catasto delle istanze](/guide/catasto-delle-istanze) — un'unità per istanza, e il flusso del subentro

---

### 🎯 Scopo Principale

Al subentro, copia l'unità catastale dell'istanza precedente su una riga nuova e la aggancia all'istanza. Restituisce
l'unità dell'istanza: quella nuova, quella che aveva già, oppure niente se non c'è niente da copiare.

---

### La copia è una riga nuova

L'istanza nuova riceve un'unità con un id suo e gli stessi dati di quella della precedente, così una rettifica del
catasto di chi subentra non tocca quello di chi è uscito. La sorgente è solo la precedente diretta: non si risale la
catena.

La funzione copia l'unità, non i suoi civici: il legame con il civico dell'istanza lo scrive il trigger di
sincronizzazione, che scatta sull'aggancio.

---

### Che cosa risponde

| Caso | Risposta |
| --- | --- |
| l'istanza ha già un'unità | quella, senza copiare niente |
| l'istanza non ha una precedente | niente (NULL) |
| la precedente non ha un'unità | niente (NULL), senza errore: il cliente nasce lo stesso |
| la precedente ha un'unità | la copia appena creata e agganciata |

---

### ⭐ Idempotente anche sotto concorrenza

La riga dell'istanza resta bloccata durante il clone, e l'aggancio scrive solo su un'istanza ancora senza unità: due
transazioni concorrenti non creano due copie, e una chiamata ripetuta rende l'unità già agganciata.

---

### Codici errore

* `E_ERRORE_PARAMETRI` — manca l'istanza (tecnico).

---

### Test

* `db/pgtap/anagrafiche/test-simula-subentro.sql` — il subentro completo: la copia ha un id diverso e gli stessi dati,
  ed è legata al civico.

---

{% include-markdown "signature-core.md" %}
