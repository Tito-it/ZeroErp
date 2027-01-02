## 📘 Documentazione Concettuale – Funzione `vendite.fn_provision_registri`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — i registri che crea
> * [vendite.tipi_doc_fiscale_registri](/dbzero/vendite/tabelle/tipi_doc_fiscale_registri) — i collegamenti che crea per la fattura
> * [vendite.famiglie_documento](/dbzero/vendite/tabelle/famiglie_documento) — da dove vengono prefisso e cifre
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — le aziende per cui li crea
>
> Approfondimento funzioni:
>
> * [vendite.fn_provision_registri_emittente](/dbzero/vendite/funzioni/fn_provision_registri_emittente) — la porta per un'azienda
> * [vendite.fn_provision_registri_famiglia](/dbzero/vendite/funzioni/fn_provision_registri_famiglia) — la porta per una famiglia di documento
> * [vendite.fn_codice_registro_provisionato](/dbzero/vendite/funzioni/fn_codice_registro_provisionato) — la regola del codice
> * [vendite.fn_coppie_fattura_scoperte](/dbzero/vendite/funzioni/fn_coppie_fattura_scoperte) — le coppie della fattura senza un registro
>
> Guide:
>
> * [Emittenti fiscali](/guide/emittenti-fiscali) — che cosa riceve un'azienda quando nasce
> * [Numerazione dei documenti e codici automatici](/guide/numerazione-documenti-e-codici) — registri, forma del numero e contatori

---

### 🎯 Scopo Principale

Crea i registri di numerazione che mancano alle aziende, e dice quanti ne ha creati.

È la sede unica di «come nasce un registro». Si può chiedere per un'azienda, per una famiglia di documento, per tutte e
due o per nessuna: un filtro vuoto vuol dire «tutti».

---

### ⛔ Una regola sola, due porte

Il provisioning parte da due lati: un'azienda che nasce vuole tutti i suoi registri, una famiglia nuova vuole il suo su
ogni azienda. Con la regola copiata nelle due porte, la prima correzione fatta a una sola darebbe due registri diversi
per la stessa coppia, e non si vedrebbe subito. Le porte cambiano **il filtro**, non la regola.

---

### Come nasce un registro

| Che cosa | Da dove viene |
| --- | --- |
| il codice | il codice intero della famiglia, un trattino e l'id dell'azienda |
| la descrizione | la famiglia e il codice dell'azienda: è la parte che si legge |
| prefisso e cifre | ⭐ i default della famiglia: sono proprietà del tipo di documento, e il registro ne tiene il valore effettivo |
| la politica di azzeramento | annuale |
| l'utility | nessuna: un registro per famiglia, valido per tutte |

⛔ Il codice non porta la sigla dell'azienda: codice della famiglia e id bastano a renderlo unico, e la parte parlante sta
nella descrizione. La regola sta in una funzione sua perché lo stesso codice serve anche a **ritrovare** il registro
standard delle fatture: due copie che divergono romperebbero il collegamento in silenzio.

La nota sull'origine, nei metadati della riga, dice quale meccanismo l'ha creata e non chi ha chiamato: le righe nate
dalle due porte sono la stessa cosa.

---

### ⭐ La fattura: un registro standard, e i suoi collegamenti

Il registro di una fattura dipende dal tipo documento e dalla natura. Per ogni azienda che ha coppie **scoperte**, cioè
senza un registro:

1. nasce un registro delle fatture **standard**, se non c'è già;
2. ogni coppia scoperta si collega a lui.

* Un'azienda configurata a mano riceve lo standard **solo per le coppie che non ha**.
* Uno standard **spento** non si rifà e non si ricollega: spegnerlo è una scelta, e la coppia resta scoperta.
* Il numero restituito conta i **registri**: i collegamenti no. Zero può quindi voler dire «lo standard c'era già, e sono
  nati solo i collegamenti».

Chi vuole sezionali separati divide poi lo standard dalla gestione dei registri.

---

### ⭐ Ripetibile senza danni

Per le famiglie diverse dalla fattura il controllo «esiste già?» guarda la coppia (azienda, famiglia), non il codice: un
registro creato a mano con un altro codice vale lo stesso, e non ne nasce un secondo. Per questo le due porte si possono
appoggiare a eventi che si ripetono.

---

### Che cosa non fa, ed è voluto

* Le famiglie **spente** non producono registri. Il filtro sta qui, e le porte non lo ripetono.
* **Non modifica** un registro esistente. Se qualcuno ne ha cambiato la serie o la politica, è una decisione.

---

### Con quali diritti gira

Gira coi diritti del proprietario: scrive sui registri leggendo le aziende, e la può far partire un trigger nel contesto
di chi ha creato l'azienda. ⚠️ L'applicazione ha il diritto di chiamarla direttamente, e la funzione non controlla il
perimetro di chi chiama. La strada prevista sono le due porte.

---

### ⚠️ Che cosa oggi non copre

* **Un'azienda spenta.** Per le famiglie diverse dalla fattura la funzione non guarda se l'azienda è accesa, e le fa
  nascere un registro acceso. Un registro acceso non può stare sotto un'azienda spenta: al termine della transazione
  arriva `E_ATTIVO_PADRE_NON_ATTIVO` e cade tutto, anche ciò che era nato per le altre aziende. Succede creando una
  famiglia di documento, e nella chiamata senza filtri, se c'è un'azienda spenta a cui manca il registro. Per la fattura
  il filtro c'è (NU-2).

---

### Test

* `db/pgtap/vendite/test-famiglie-documento-crud-v1.sql` — un registro per ogni azienda, con la forma della famiglia,
  ripetibile; una famiglia spenta non ne produce.
* `db/pgtap/vendite/test-registro-fattura-nasce-con-emittente-v1.sql` — il registro standard delle fatture, le coppie
  collegate, l'azienda configurata a mano, lo standard spento.

---

### Note di migrazione

* 2026-10-18 — anche la fattura passa di qui. Prima nessuna azienda nasceva capace di fatturare.
* 2026-10-20 — il codice porta il codice intero della famiglia. Le prime tre lettere, usate fino ad allora, si
  ripetevano fra famiglie con lo stesso inizio.

---

{% include-markdown "signature-core.md" %}
