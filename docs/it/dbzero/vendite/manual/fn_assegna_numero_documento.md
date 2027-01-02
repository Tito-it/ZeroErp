## 📘 Documentazione Concettuale – Funzione `vendite.fn_assegna_numero_documento`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — il registro, da cui viene la forma del numero
> * [vendite.famiglie_documento](/dbzero/vendite/tabelle/famiglie_documento) — le famiglie di documento
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_registro_documento](/dbzero/vendite/funzioni/fn_get_registro_documento) — trova il registro, o si ferma
> * [vendite.fn_get_next_progressivo](/dbzero/vendite/funzioni/fn_get_next_progressivo) — il motore che dà il progressivo
> * [vendite.fn_componi_numero_documento](/dbzero/vendite/funzioni/fn_componi_numero_documento) — la composizione, pura
> * [script.fn_check_registro_forma_modificabile](/dbzero/script/funzioni/fn_check_registro_forma_modificabile) — quando si possono aumentare le cifre
>
> Guide:
>
> * [Numerazione dei documenti e codici automatici](/guide/numerazione-documenti-e-codici) — «Un solo posto che compone il numero»

---

### 🎯 Scopo Principale

Dà a un documento il suo numero: trova il registro, chiede il progressivo al motore e compone la stringa.

È la sede unica dei passi che fa ogni documento numerato su un registro, **fatture escluse**: bolla, ordine, reso,
commessa e distinta d'incasso. Restituisce registro, anno, progressivo, numero composto e serie.

---

### I passi, in ordine

1. Trova il **registro** dell'azienda per quella famiglia di documento.
2. Ricava l'**anno** dalla data del documento.
3. Risolve la **serie**: quella del documento, poi quella del registro, poi vuota.
4. Chiede il **progressivo** al motore, che lo dà sotto lucchetto.
5. Legge la **forma** dal registro, tutta dalla stessa riga: prefisso, suffisso, cifre, e se l'anno entra nel numero.
6. Se il progressivo sta nelle cifre, **compone**.

Con quattro copie di questi passi, una per documento, una correzione si potrebbe fare in tre: il quarto uscirebbe
formattato in un altro modo, e nessun controllo lo respingerebbe.

---

### ⚠️ Non decide quando

Il momento è ciò che distingue davvero i documenti: la bolla si numera all'emissione, il reso alla conferma, ordine e
commessa quando nascono. Resta scritto nel trigger o nel verbo di ciascuno. Metterlo qui vorrebbe dire centralizzare la
sola cosa che non è comune.

---

### La parte che varia: il corpo

Chi chiama può passare un **corpo**, la parte che sta fra il prefisso e il progressivo. È vuoto per bolle, ordini e resi.
Commessa e distinta d'incasso, che hanno per identità la stringa stessa, passano la sigla dell'azienda.

⭐ **L'anno non lo mette chi chiama**: lo aggiunge questa funzione in coda al corpo, quando il registro lo dichiara. Il
corpo dice chi, l'anno quando, e il progressivo chiude. Serve perché un registro che riparte ogni anno darebbe la stessa
stringa in anni diversi, e a confondersi sarebbe chi la legge.

---

### ⛔ Il progressivo che non sta nelle cifre ferma

La composizione completa il progressivo con gli zeri davanti, e una cifra in più la **taglia**: con sette cifre, dopo
`9999999` uscirebbe `1000000`, un numero già consegnato. Per questo il confronto viene prima di comporre, e l'errore porta
il codice del registro, il numero raggiunto e le cifre previste. È la stessa regola del generatore dei codici automatici.

L'errore annulla l'operazione intera, e con lei il passo del contatore: il numero non si consuma. Un registro con zero
cifre si ferma al primo numero.

⭐ La via d'uscita è aumentare le cifre del registro, ammesso anche dopo il primo numero: i numeri nuovi hanno una cifra in
più e non uguagliano quelli già dati.

---

### ⚠️ La serie esce risolta

Chi ha una colonna per la serie deve scriverci **questa**, che è la stessa entrata nella chiave del contatore.
Risolverla due volte con due formule è il modo in cui contatore e unicità cominciano a guardare due sezionali diversi.

---

### Un'azienda senza registro ferma

Il registro si chiede all'involucro che solleva, non al lettore che tace: qui si scrive, e un documento senza registro
non deve nascere.

La forma viene dal registro e da nessun altro posto. ⛔ Un valore di ripiego per le cifre sarebbe peggio di un errore:
coinciderebbe con quello giusto per quasi tutte le famiglie, e darebbe un codice più corto solo alla commessa.

---

### Codici errore

* `E_NUMERO_DOCUMENTO_CIFRE_ESAURITE` — il progressivo ha più cifre di quelle del registro.
* `E_CONFIG_MANCANTE` — l'azienda non ha un registro acceso per quella famiglia.
* `E_VENDITE_CHIAMATA_NON_VALIDA` — azienda assente, oppure famiglia `FATTURA`, che ha una strada sua.
* Dal motore: il rifiuto sulla data, per una famiglia che la presidia.

---

### Test

* `db/pgtap/vendite/test-documenti-numerazione-trasloco-v1.sql` — bolla, ordine, commessa e reso dal percorso reale.
* `db/pgtap/vendite/test-numero-documento-cifre-esaurite-v1.sql` — l'ultimo numero che ci sta, e quello dopo.
* `db/pgtap/vendite/test-anno-nel-numero-v1.sql` — l'anno dentro la stringa, e la stringa senza.

---

### Note di migrazione

* 2026-08-31 — prende il posto di quattro funzioni uguali, una per documento. Le cifre vengono dal registro: per una
  giornata si sono lette dal catalogo dei formati già svuotato, e la commessa usciva con sette cifre invece di nove.
* 2026-09-08 — l'anno entra da qui. Prima lo passava la commessa, dentro il suo corpo; la stringa che esce è la stessa.

---

{% include-markdown "signature-core.md" %}
