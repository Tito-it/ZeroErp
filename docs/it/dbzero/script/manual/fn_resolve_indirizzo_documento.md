## 📘 Documentazione Concettuale – Funzione `script.fn_resolve_indirizzo_documento`

> **Ultimo aggiornamento**: 25 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.indirizzi](/dbzero/anagrafiche/tabelle/indirizzi) — il layer del ruolo, con gli indirizzi per istanza
> * [anagrafiche.indirizzi_soggetti](/dbzero/anagrafiche/tabelle/indirizzi_soggetti) — il layer del soggetto, l'ultimo livello
> * [config.tipi_ruolo_tipi_indirizzo](/dbzero/config/tabelle/tipi_ruolo_tipi_indirizzo) — la matrice dei tipi ammessi e obbligatori per ruolo
>
> Approfondimento funzioni:
>
> * [script.fn_trova_indirizzo](/dbzero/script/funzioni/fn_trova_indirizzo) — la regola: quale indirizzo risponde
> * [script.fn_resolve_indirizzo_slot](/dbzero/script/funzioni/fn_resolve_indirizzo_slot) — lo slot di un documento, col suo ripiego
> * [script.fn_snapshot_indirizzo](/dbzero/script/funzioni/fn_snapshot_indirizzo) — compone la fotografia dal layer del ruolo
> * [script.fn_snapshot_indirizzo_soggetto](/dbzero/script/funzioni/fn_snapshot_indirizzo_soggetto) — compone la fotografia dal layer del soggetto
> * [vendite.fn_snapshot_intestazione_fattura](/dbzero/vendite/funzioni/fn_snapshot_intestazione_fattura) — l'intestazione della fattura
> * [script.fn_indirizzo_documento_fuori_cliente](/dbzero/script/funzioni/fn_indirizzo_documento_fuori_cliente) — dice se un indirizzo del documento è ancora del suo cliente, con la stessa scelta per istanza
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — i due layer e gli indirizzi dei documenti

---

### 🎯 Scopo Principale

Dice da dove prende l'indirizzo di un certo tipo un documento intestato a un soggetto, e ne restituisce la fotografia
con la sua origine.

Dove cercare lo dice `script.fn_trova_indirizzo`; questa funzione ne chiede **un tipo solo** e aggiunge la fotografia. La
usano `script.fn_resolve_indirizzo_slot`, che prova anche il ripiego dello slot, e
`vendite.fn_snapshot_intestazione_fattura`, che cerca la sede legale dell'emittente.

---

### 🪜 Due layer, non uno

```text
layer RUOLO      →  se c'è, vince
   ├─ indirizzo dell'ISTANZA del documento   ← ha la precedenza
   └─ indirizzo generico del ruolo
layer SOGGETTO   →  se il ruolo non ce l'ha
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

I parametri li controlla `script.fn_trova_indirizzo`, e nel diario degli errori compare il suo nome.

* `E_VALIDAZIONE` — ruolo assente o non positivo, istanza non positiva, tipo vuoto.
* `E_CONFIG_MANCANTE` — il tipo d'indirizzo non è nel vocabolario.

---

### Test

* `db/pgtap/vendite/test-snapshot-indirizzi-fattura-v1.sql` — la fotografia degli indirizzi della fattura, dai due layer.
* `db/pgtap/script/test-catena-indirizzo-unica-v1.sql` — la regola che sceglie l'indirizzo.

---

### Note di migrazione

* 2026-07-30 — nasce estraendo dalla fotografia degli indirizzi della fattura la catena di risoluzione, perché serva
  anche agli altri documenti.
* 2026-12-25 — la ricerca per livelli passa a `script.fn_trova_indirizzo`; firma e risposta restano.

---

{% include-markdown "signature-core.md" %}
