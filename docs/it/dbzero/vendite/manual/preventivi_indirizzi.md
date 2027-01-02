## 📘 Documentazione Concettuale – Tabella `vendite.preventivi_indirizzi`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — il preventivo
> * [anagrafiche.indirizzi](/dbzero/anagrafiche/tabelle/indirizzi) — l'indirizzo d'anagrafica da cui si copia
> * [config.tipi_indirizzi](/dbzero/config/tabelle/tipi_indirizzi) — i tipi
> * [config.tipi_indirizzi_allowed](/dbzero/config/tabelle/tipi_indirizzi_allowed) — i tipi ammessi sul preventivo
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_doc_indirizzi_guard_cliente](/dbzero/vendite/funzioni/trgfn_doc_indirizzi_guard_cliente) — l'indirizzo deve essere del cliente
> * [vendite.trgfn_doc_indirizzi_seguono_cliente](/dbzero/vendite/funzioni/trgfn_doc_indirizzi_seguono_cliente) — il cambio di cliente
> * [vendite.trgfn_tipi_indirizzi_only_allowed](/dbzero/vendite/funzioni/trgfn_tipi_indirizzi_only_allowed) — il tipo ammesso
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — gli indirizzi congelati sui documenti

---

### 🎯 Scopo Principale

Tiene gli indirizzi di un preventivo (fatturazione, consegna, fornitura, residenza) come erano quando sono stati scelti.

---

### ⭐ Una copia, non un rimando

L'indirizzo si copia per intero. Se il cliente trasloca, il preventivo già fatto continua a dire dove si è offerto di consegnare, e si
ristampa uguale.

Accanto alla copia resta, quando c'è, l'origine: l'indirizzo d'anagrafica e il ruolo del cliente da cui viene. Serve a sapere da dove arriva,
non a rileggerlo. Un indirizzo scritto a mano solo per questo preventivo non ha un'origine.

---

### Uno per tipo

Per ogni tipo c'è al massimo un indirizzo. I tipi ammessi sono quelli che `config.tipi_indirizzi_allowed` abilita per il `PREVENTIVO`.

---

### L'indirizzo è del cliente del preventivo

Un indirizzo d'anagrafica deve essere del cliente a cui il preventivo è intestato, e della sua fornitura. Vale quando lo si scrive e si
ricontrolla all'emissione.

Se in bozza cambia il cliente, gli indirizzi presi dall'anagrafica del cliente di prima si tolgono da soli, e quello di default si riempie
dal nuovo. Quelli scritti a mano restano.

---

### Quando si toccano, e dove vanno

Si toccano solo finché il preventivo è in bozza. La revisione li copia tutti. Lo smistamento verso l'ordine porta quelli dei tipi ammessi
sull'ordine.

---

### Codici errore

| Codice | Quando |
| --- | --- |
| `E_DOC_DATI_COLLEGATI_NON_BOZZA` | si toccano gli indirizzi fuori bozza |
| `E_INDIRIZZO_DOC_NON_DEL_CLIENTE` | l'indirizzo d'anagrafica è di un altro cliente o di un'altra fornitura |
| `E_TIPO_INDIRIZZO` | il tipo non è ammesso sul preventivo |

---

### Test

* `db/pgtap/vendite/test-indirizzi-documento-seguono-cliente-v1.sql` — l'origine del cliente e il cambio di cliente.
* `db/pgtap/vendite/test-indirizzi-documenti-simmetria-v1.sql` — le stesse regole su tutti i documenti.
* `db/pgtap/vendite/test-trgfn-doc-righe-lock-fuori-bozza-v1.sql` — il lucchetto fuori bozza.
* `db/pgtap/rls/test-rls-preventivi-satelliti.sql` — il perimetro delle aziende.

---

{% include-markdown "signature-core.md" %}
