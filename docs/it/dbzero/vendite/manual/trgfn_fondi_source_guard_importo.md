## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_fondi_source_guard_importo`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_fondi_fattura_source](/dbzero/vendite/tabelle/fatture_fondi_fattura_source) — la tabella sorvegliata
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la sorgente, col suo totale a pagare
> * [anagrafiche.emittenti_fiscali_utilities](/dbzero/anagrafiche/tabelle/emittenti_fiscali_utilities) — le due soglie della banda
>
> Approfondimento funzioni:
>
> * [vendite.fn_fondo_fattura_proponibile](/dbzero/vendite/funzioni/fn_fondo_fattura_proponibile) — la stessa regola, come risposta e non come rifiuto
> * [vendite.fn_ricalcola_totali_fattura](/dbzero/vendite/funzioni/fn_ricalcola_totali_fattura) — è lei che **scrive** `minimo`
> * [vendite.trgfn_fondi_source_guard_transizione](/dbzero/vendite/funzioni/trgfn_fondi_source_guard_transizione) — il guard degli stati, sulla stessa tabella
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la fattura minima e le sue soglie
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il riporto di un'eccedenza

---

### 🎯 Scopo Principale

Rifiuta un fondo automatico che non assomiglia alla fattura da cui nasce: l'importo deve avere lo **stesso segno** del totale a pagare della sorgente
e non superarlo in **valore assoluto**.

---

### ⛔ Quello che il guard non vieta: il fondo negativo

Le due soglie della fattura minima non sono «un minimo e un massimo»: sono i due capi di una **banda che di solito contiene lo zero**.

```text
                −500 €              0              +10 €
    ────────────────┼───────────────┼───────────────┼──────────────
     RIMBORSO       │      F O N D O   F A T T U R A     │  PAGAMENTO
     (credito       │  a credito  ·  a debito            │  ordinario
      troppo grande)│  si riporta sulla fattura dopo     │  del cliente
```

Metà della banda serve a riportare avanti dei **crediti**. Un limite «solo importi positivi» spegnerebbe quella metà, e in silenzio, perché il meccanismo
continuerebbe a funzionare nell'altro verso.

---

### ⭐ Il pericolo vero: un fondo che racconta un'altra fattura

```text
fattura sorgente:   +8,00
riga contabile:    +40,00   ← un incasso più grande del documento
residuo:            8 − 40 = −32,00
```

Un fondo **a credito di 32 euro** su un documento che vale **8 a debito** non è «negativo»: **non corrisponde**. È la sola cosa che il guard ferma.

⚠️ **La distinzione non è accademica**: due fondi negativi possono avere cause opposte, uno è il meccanismo che funziona e l'altro è il difetto. Un
controllo, o un test, che guarda il **segno** non li separa; a separarli è la **corrispondenza con la sorgente**.

---

### ⚠️ Come si scrive la regola, e come non si scrive

```text
✅  segno uguale  E  valore assoluto non superiore
❌  «compreso fra 0 e il totale»
```

La seconda forma sembra la stessa cosa e non lo è: su una sorgente a credito gli estremi **si invertono** e l'intervallo diventa vuoto, un guard che
rifiuta tutto presentandosi come un controllo che funziona. **Qui il caso non è di bordo: è metà della banda.**

**Un totale a pagare non calcolato vale un rifiuto**: senza una base il confronto non si può fare, e un fondo senza base non è un fondo.

Il rifiuto porta **importo e totale**, così chi legge vede subito quale dei due è stato sforato.

---

### ⭐ Solo gli atti automatici

Un atto `MANUALE` passa senza confronto, e non è un buco. La strada manuale ha per definizione il caso opposto: l'eccedenza di un incasso è un fondo **a credito
su una fattura dal totale positivo**. Un guard applicato a tutti rifiuterebbe proprio l'atto per cui quella strada esiste.

I due presidi sono **diversi, non uno più debole dell'altro**:

| `origine` | presidio |
| --- | --- |
| `AUTOMATICA` | **vincolato**: il guard legge la sorgente e rifiuta ciò che non le assomiglia |
| `MANUALE` | **governato**: il motivo è obbligatorio, e l'atto arriva dalla conferma di una sistemazione, che l'eccedenza l'ha appena misurata |

---

### Quando scatta

Alla nascita di un atto, e a una scrittura su importo o sorgente. Su un atto esistente il cambio di quelle due colonne lo ferma già il blocco delle colonne, che
parla prima: nei fatti questo guard giudica la **nascita**. Gli altri aggiornamenti (assegnazione, annullamento) non lo fanno scattare.

---

### ⚠️ Perché un trigger, e che cosa resta al vincolo

Il confronto legge la fattura, e un vincolo vede **solo la propria riga**. Il vincolo che c'è, `chk_fondi_source_importo_non_zero`, resta come rete sull'unica cosa che si
vede dalla riga sola.

I due non sono in serie come sembra. I trigger girano **prima** dei vincoli: su una sorgente con un totale diverso da zero un importo zero lo ferma **questo
guard**, perché zero non ha il segno di nessun totale non nullo. Il vincolo si raggiunge solo su una sorgente a **totale zero**, o su un atto manuale.

⚠️ È una trappola per chi scrive i test: un'asserzione «il vincolo rifiuta» collauda quasi sempre **il guard**.

---

### Codici errore

* `E_FONDO_NON_CORRISPONDE_SORGENTE` — segno diverso, importo più grande del totale, o totale non calcolato.

---

### Test

* `db/pgtap/vendite/test-fondi-fattura-governo.sql` — segno opposto e importo più grande rifiutati, il fondo negativo su una sorgente a credito ammesso, l'atto
  manuale di segno opposto ammesso, lo zero fermato dal vincolo su una sorgente a totale zero.

---

### Note di migrazione

* 2026-08-15 — nasce, e nello stesso giorno si restringe agli atti automatici (brief-db-fondo-fattura-ricalcolo-e-governo). Un tampone precedente vietava tutti i fondi
  negativi.

---

{% include-markdown "signature-core.md" %}
