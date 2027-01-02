## 📘 Documentazione Concettuale – Funzione `vendite.fn_provision_registri_famiglia`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.famiglie_documento](/dbzero/vendite/tabelle/famiglie_documento) — la famiglia di documento
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — i registri che nascono
>
> Approfondimento funzioni:
>
> * [vendite.fn_provision_registri](/dbzero/vendite/funzioni/fn_provision_registri) — la regola di come nasce un registro
> * [vendite.fn_provision_registri_emittente](/dbzero/vendite/funzioni/fn_provision_registri_emittente) — la gemella, dal lato dell'azienda
> * [vendite.fn_crea_famiglia_documento](/dbzero/vendite/funzioni/fn_crea_famiglia_documento) — chi la chiama creando una famiglia
> * [vendite.trgfn_coppie_fattura_provision_registri](/dbzero/vendite/funzioni/trgfn_coppie_fattura_provision_registri) — chi la chiama per la fattura
>
> Guide:
>
> * [Numerazione dei documenti e codici automatici](/guide/numerazione-documenti-e-codici) — registri e famiglie di documento

---

### 🎯 Scopo Principale

Dà a una famiglia di documento il suo registro di numerazione su tutte le aziende che non ce l'hanno, e dice quanti ne ha
creati.

Senza, una famiglia nuova nascerebbe senza registri. L'errore arriverebbe lo stesso, ma **al primo documento**: a chi sta
lavorando, e non a chi ha configurato.

---

### Chi la fa partire

* La **creazione di una famiglia** di documento, per quella famiglia.
* Un **tipo documento** o una **natura** della fattura che nasce attiva o si riaccende, con la famiglia `FATTURA`: la
  coppia nuova si collega al registro standard di ogni azienda.

---

### Che cosa dice il numero che ritorna

⭐ **Zero non è sempre lo stesso zero:**

| Situazione | Che cosa significa |
| --- | --- |
| famiglia attiva, e nessuna azienda | quel documento non nascerà comunque: da mostrare, non da ignorare |
| famiglia spenta | è per costruzione: si prepara prima, e si accende dopo |
| seconda chiamata | è già tutto a posto |
| famiglia `FATTURA` | i registri standard c'erano già, e possono essere nati solo i **collegamenti**, che non si contano |

---

### ⚠️ Una differenza con la gemella, ed è voluta

La gemella per azienda, senza azienda, risponde zero in silenzio: un trigger le passa il valore della riga. Qui una
famiglia assente **solleva**: chi chiama ne nomina sempre una precisa, e un vuoto è un chiamante rotto.

---

### ⭐ È un involucro sottile, e deve restarlo

Codice, descrizione, politica e forma del numero stanno nella primitiva. Scriverne un pezzo qui ricreerebbe le due copie
che questo impianto esiste per evitare.

---

### ⚠️ Che cosa oggi non copre

* **Un'azienda spenta.** Se ce n'è una a cui manca il registro di quella famiglia, la primitiva le crea un registro acceso,
  e al termine della transazione tutto viene rifiutato con `E_ATTIVO_PADRE_NON_ATTIVO`. Creare una famiglia fallisce così
  anche per le aziende accese. Per la famiglia `FATTURA` non succede (NU-2).

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — famiglia assente.

---

### Test

* `db/pgtap/vendite/test-famiglie-documento-crud-v1.sql` — un registro per ogni azienda, con la forma della famiglia;
  ripetibile; niente da una famiglia spenta.
* `db/pgtap/vendite/test-registro-fattura-nasce-con-emittente-v1.sql` — la natura che nasce o si riaccende, e il
  salvataggio che non riaccende niente.

---

{% include-markdown "signature-core.md" %}
