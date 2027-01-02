## 📘 Documentazione Concettuale – Funzione `vendite.fn_resolve_iva_riga_it`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_titoli_iva](/dbzero/anagrafiche/tabelle/soggetti_titoli_iva) — i titoli del cliente
> * [anagrafiche.soggetti_titoli_iva_ambiti](/dbzero/anagrafiche/tabelle/soggetti_titoli_iva_ambiti) — su quali merci vale un titolo
> * [config.tipi_utenze](/dbzero/config/tabelle/tipi_utenze) — l'IVA dell'uso della fornitura
>
> Approfondimento funzioni:
>
> * [vendite.fn_resolve_iva_riga](/dbzero/vendite/funzioni/fn_resolve_iva_riga) — **il guscio: si chiama quello**
> * [vendite.fn_get_tipo_utenza_fornitura](/dbzero/vendite/funzioni/fn_get_tipo_utenza_fornitura) — l'uso della fornitura
> * [script.fn_esigibilita_iva](/dbzero/script/funzioni/fn_esigibilita_iva) — la regola di esigibilità e scissione
> * [anagrafiche.fn_consuma_plafond_titolo_iva_righe](/dbzero/anagrafiche/funzioni/fn_consuma_plafond_titolo_iva_righe) — chi consuma il plafond
>
> Guide:
>
> * [Il risolutore IVA di riga](/guide/iva-risolutore-di-riga)

---

### 🎯 Scopo Principale

È la **regola italiana** del risolutore IVA, e solo quella: dice quale trattamento IVA si applica a una riga di documento.

⛔ **Non si chiama direttamente.** Si passa dal guscio `vendite.fn_resolve_iva_riga`, che smista per paese. Scavalcarlo significa scrivere
«Italia» dentro il chiamante, che è proprio ciò che il guscio esiste per evitare.

---

### Due stadi, e vanno letti in ordine

**Primo stadio: quale aliquota compete alla merce.**

1. l'**articolo**, se ha un codice IVA suo;
2. altrimenti l'**uso della fornitura**, attraverso il tipo di utenza di quella attiva alla data;
3. altrimenti nessuna, e lo dice: `origine` è `ASSENTE`.

⚠️ **L'ordine non è invertibile.** L'articolo può dire «non ho un'opinione»: la sua colonna può essere vuota, e il vuoto significa qualcosa. Il
tipo di utenza **non sa dirlo**: applicato per primo si prenderebbe anche cauzioni, spese e servizi, che con l'uso della fornitura non c'entrano
niente.

**Secondo stadio: un titolo del cliente che la sostituisce.**

Un titolo è un documento registrato che dà diritto a un trattamento diverso: una dichiarazione d'intento, un uso industriale, un'agevolazione.
Se ne esiste uno attivo e valido a quella data, per quel cliente e quell'azienda, **su questa riga**, il suo codice sostituisce quello del primo
stadio.

⭐ **«Su questa riga», non «su questo cliente».** Un titolo può essere ristretto a un articolo, a un gruppo o a un tipo di voce:
un'agevolazione limitata a due articoli non agevola le altre righe della stessa fattura.

---

### Quando i titoli sono più di uno

Vince **il più specifico**: prima quello sul singolo articolo, poi quello su un gruppo o un tipo di voce (che valgono uguale), infine quello che
vale per tutto.

⛔ **A parità la funzione solleva.** Se due titoli hanno lo stesso diritto di applicarsi alla stessa riga non c'è niente da scegliere: è un
difetto della registrazione, e lo corregge chi l'ha fatta. Un'ambiguità risolta sull'ordine degli id nasconderebbe che c'era una scelta da
fare.

---

### Il plafond: due domande

Alcuni titoli, come la dichiarazione d'intento, hanno un **tetto di importo**.

* **Anteprima**: **una riga**, il trattamento del **primo euro**. È il titolo se ha ancora capienza, l'ordinario se è esaurito. È ciò che serve a
  un form quando l'operatore ha appena scelto l'articolo; la spezzatura non si inventa. Un titolo già superato da una forzatura ha capienza zero.
* **Consumo** (`p_consumo`, il giro del plafond in fattura): **due righe sempre**, prima il titolo e poi l'ordinario, **senza guardare il
  residuo**.

⭐ **Perché il consumo non guarda il residuo.** Il plafond si consuma sul **netto** della fattura, e una riga negativa restituisce capienza alle
righe prima: una risposta riga per riga non può saperlo. Lo sa `anagrafiche.fn_consuma_plafond_titolo_iva_righe`, che prende il lucchetto e decide
la spezzatura. Per la stessa ragione, a residuo zero, il titolo resta nella risposta.

⚠️ **La parte ordinaria può non avere un codice, ed è corretto**: il titolo copre una parte, e sul resto nessuno sa dire l'aliquota. La ferma il
cancello all'emissione.

⛔ **Nessuna delle due domande prende un importo.** Il parametro resta nella firma, che non si riordina, e un valore qualunque solleva: ignorarlo
farebbe credere al chiamante di aver avuto una spezzatura.

---

### Che cosa non fa, e non è una mancanza

* **Non consuma il plafond**: è sola lettura.
* **Non tocca i kit**: sui componenti l'aliquota è una scelta di composizione già presa, e questa funzione lavora sulla riga.
* **Non controlla il congelamento** del documento: è compito di chi chiama.
* **Non decide esigibilità e scissione**: le chiede alla regola unica, la stessa del trigger di riga della fattura, **per ogni riga della
  risposta**. Le due parti di una riga spezzata dal plafond hanno codici, e quindi nature, diversi. ⚠️ Senza chi emette il regime non è noto, e
  fuori dalla scissione l'esigibilità esce vuota.

---

### Il riferimento normativo è la descrizione del codice IVA

Non c'è una colonna sua, perché il catalogo dei codici IVA è già più fine della natura: più codici condividono la stessa natura e differiscono solo
per l'articolo di legge citato.

---

### Codici errore

* `E_IVA_RESOLVE_NON_INVOCABILE` — articolo o data mancanti, articolo inesistente, domanda non detta (`p_consumo` nullo), oppure un importo passato:
  è un **chiamante rotto**, non un errore dell'operatore. Il messaggio nomina il parametro.
* `E_IVA_TITOLI_AMBIGUI` — più titoli con la stessa specificità sulla stessa riga.

---

### Test

* `db/pgtap/vendite/test-fn-resolve-iva-riga.sql` — i due stadi, la specificità, le due domande, i rifiuti.
* `db/pgtap/vendite/test-esigibilita-iva-per-cassa-v1.sql` — esigibilità e scissione per parte.

---

### Note di migrazione

* 2026-10-01 — esigibilità e scissione passano alla regola unica; prima erano una copia che guardava il solo cliente
  (brief-db-esigibilita-iva-per-cassa-emittente).
* 2026-10-04 — arriva la domanda di consumo e si ritira la proiezione di un importo sul residuo, rimasta senza chiamanti
  (brief-db-bom-flag-quantita-e-kit-in-fattura).

---

{% include-markdown "signature-core.md" %}
