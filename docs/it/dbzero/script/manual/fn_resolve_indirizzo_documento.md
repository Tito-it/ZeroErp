## 📘 Documentazione Concettuale – Funzione `script.fn_resolve_indirizzo_documento`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.indirizzi](/dbzero/anagrafiche/tabelle/indirizzi) — il layer del ruolo, con gli indirizzi per istanza
> * [anagrafiche.indirizzi_soggetti](/dbzero/anagrafiche/tabelle/indirizzi_soggetti) — il layer del soggetto, il ripiego
> * [config.tipi_ruolo_tipi_indirizzo](/dbzero/config/tabelle/tipi_ruolo_tipi_indirizzo) — la matrice dei tipi ammessi e obbligatori per ruolo
>
> Approfondimento funzioni:
>
> * [script.fn_snapshot_indirizzo](/dbzero/script/funzioni/fn_snapshot_indirizzo) — compone la fotografia dal layer del ruolo
> * [script.fn_snapshot_indirizzo_soggetto](/dbzero/script/funzioni/fn_snapshot_indirizzo_soggetto) — compone la fotografia dal layer del soggetto
> * [vendite.fn_snapshot_indirizzi_fattura](/dbzero/vendite/funzioni/fn_snapshot_indirizzi_fattura) — gli indirizzi della fattura
> * [vendite.fn_snapshot_intestazione_fattura](/dbzero/vendite/funzioni/fn_snapshot_intestazione_fattura) — l'intestazione della fattura
> * [vendite.fn_doc_indirizzo_default](/dbzero/vendite/funzioni/fn_doc_indirizzo_default) — l'indirizzo proposto sugli altri documenti
> * [script.fn_indirizzo_documento_fuori_cliente](/dbzero/script/funzioni/fn_indirizzo_documento_fuori_cliente) — dice se un indirizzo del documento è ancora del suo cliente, con la stessa scelta per istanza
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — i due layer e gli indirizzi dei documenti

---

### 🎯 Scopo Principale

Dice da dove prende l'indirizzo di un certo tipo un documento intestato a un soggetto, e ne restituisce la fotografia
con la sua origine.

È la catena unica di risoluzione degli indirizzi dei documenti: la stessa regola serve alla fattura e ai documenti
fratelli, e una regola scritta due volte è una regola che diverge. La usano le funzioni che fotografano gli indirizzi
della fattura, quella che propone l'indirizzo sugli altri documenti, e il backend.

---

### 🪜 Due layer, non uno

```text
layer RUOLO      →  se c'è, vince
   ├─ indirizzo dell'ISTANZA del documento   ← ha la precedenza
   └─ indirizzo generico del ruolo
layer SOGGETTO   →  ripiego
```

Il layer non è uno solo, ed è l'errore più comune su quest'area. Chi legge il solo layer del ruolo risponde «nessun
indirizzo» per un soggetto che ce l'ha sul proprio layer: sulla stampa esce una sede legale vuota, e una fattura a un
cliente con l'indirizzo solo sul soggetto fallisce pur avendone uno.

L'origine restituita dice da quale layer viene l'indirizzo: dal ruolo porta l'indirizzo d'anagrafica; dal soggetto
porta solo il ruolo, ed è questa coppia che distingue un indirizzo preso dall'anagrafica del soggetto da uno scritto a
mano sul documento.

---

### 🎯 Precedenza per istanza, e perché è deterministica

Un ruolo può avere più indirizzi dello stesso tipo: la stessa persona con luce, gas e acqua è un ruolo con tre
istanze. Dentro il layer del ruolo, l'indirizzo legato all'istanza del documento batte quello generico.

Il determinismo non viene da un «prendine uno» messo lì per sicurezza: due indici unici parziali garantiscono al più
due candidati, uno per l'istanza e uno generico, e la scelta avviene fra quei due. Un documento senza istanza prende
solo il generico.

> ⚠️ Prendere una riga a caso da un insieme non vincolato restituisce **una** riga, non **la** riga. Qui il vincolo
> sta nel modello.

---

### Assenza = nessuna riga

Come le due funzioni di fotografia che chiama, non solleva quando l'indirizzo non c'è. Decidere se un indirizzo
mancante sia un problema spetta al chiamante, sulla base della matrice dei tipi obbligatori per ruolo e non di un tipo
scritto nel codice: per la fattura lo fa il guard dell'uscita dalla bozza.

La fotografia non si compone mai a mano: la fanno le due funzioni di fotografia, una per layer.

---

### ⚠️ Due trappole per chi scrive fixture

* Non ogni tipo d'indirizzo si scrive su ogni ruolo: la matrice dei tipi per ruolo lo decide, e il guard degli
  indirizzi respinge un tipo che il ruolo non ammette. Un tipo che il ruolo cliente non ammette si esercita sul layer
  del soggetto.
* Un indirizzo non normalizzato deve avere la forma che il suo stato vuole: per l'Italia la coppia comune e CAP del
  catalogo, per uno stato senza catalogo la località. Nelle fixture la dà `dbops.fn_pgtap_indirizzo_libero_forma`.

---

### Codici errore

* `E_VALIDAZIONE` — ruolo assente o non positivo, istanza non positiva, tipo vuoto.
* `E_CONFIG_MANCANTE` — il tipo d'indirizzo non è nel vocabolario.

---

### Test

* `test-snapshot-indirizzi-fattura-v1.sql` — la catena nella fotografia degli indirizzi della fattura.

---

### Note di migrazione

* 2026-07-30 — nasce estraendo dalla fotografia degli indirizzi della fattura la catena di risoluzione, perché serva
  anche agli altri documenti.

---

{% include-markdown "signature-core.md" %}
