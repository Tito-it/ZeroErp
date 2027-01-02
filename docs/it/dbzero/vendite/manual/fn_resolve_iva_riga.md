## 📘 Documentazione Concettuale – Funzione `vendite.fn_resolve_iva_riga`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_titoli_iva](/dbzero/anagrafiche/tabelle/soggetti_titoli_iva) — i titoli del cliente
> * [config.iva](/dbzero/config/tabelle/iva) — il codice IVA
>
> Approfondimento funzioni:
>
> * [vendite.fn_resolve_iva_riga_it](/dbzero/vendite/funzioni/fn_resolve_iva_riga_it) — la regola italiana
> * [vendite.fn_get_tipo_utenza_fornitura](/dbzero/vendite/funzioni/fn_get_tipo_utenza_fornitura) — l'uso della fornitura
> * [config.fn_get_aliquota_iva](/dbzero/config/funzioni/fn_get_aliquota_iva) — l'aliquota, con l'eccezione per stato
> * [anagrafiche.fn_consuma_plafond_titolo_iva_righe](/dbzero/anagrafiche/funzioni/fn_consuma_plafond_titolo_iva_righe) — chi consuma il plafond, e decide quanto copre
>
> Guide:
>
> * [Il risolutore IVA di riga](/guide/iva-risolutore-di-riga)

---

### 🎯 Scopo Principale

È la sede unica della domanda «**quale IVA porta questa riga**», per i documenti e per la fattura.

È un **guscio**: non contiene la regola fiscale. Guarda il paese di chi emette e passa la domanda all'implementazione di quel paese. Oggi
esiste solo quella italiana, `vendite.fn_resolve_iva_riga_it`.

⭐ **Perché una sede sola.** Due risposte indipendenti, una per la riga di documento e una per quella di fattura, coincidono finché leggono la
stessa cosa: il giorno che una delle due impara qualcosa che l'altra non sa, divergono su documenti già emessi.

---

### ⭐ Perché un guscio, se il paese è uno solo

Perché il costo di aggiungerne un secondo lo decide **la firma**, non la logica. Una firma con soli articolo e data funziona benissimo in
Italia, e obbliga a toccare **ogni chiamante** il giorno che si aggiunge un paese. Col paese dentro la firma, quel giorno nasce
un'implementazione accanto e nessun chiamante cambia.

Lo smistamento guarda il **paese di chi emette**: è il suo regime a dire quale legge si applica. Il paese del cliente e la natura
dell'operazione (beni o servizi) entrano nella regola, non nella scelta. ⚠️ Oggi la regola italiana non li usa: sono un punto di estensione
dichiarato, e compaiono solo nel contesto dell'errore.

Questi tre valori sono **facoltativi**: se non passati, la funzione li ricava da emittente, cliente e articolo.

⛔ **Un paese non implementato solleva, non tace.** Il silenzio sarebbe un'imposta sbagliata senza errore.

⚠️ **Senza emittente si assume l'Italia**: rifiutare spegnerebbe le anteprime dei documenti che non lo passano.

---

### Le due domande

| Domanda | Chi la fa | Che cosa risponde |
| --- | --- | --- |
| **anteprima** | i documenti, i form | **una riga**: il trattamento del primo euro. È il titolo del cliente se ha ancora capienza, l'ordinario se è esaurito |
| **consumo** (`p_consumo`) | il giro del plafond in fattura | con un titolo **a tetto**, **due righe sempre**: prima il titolo, poi l'ordinario. Senza titolo, o con un titolo senza tetto, una riga |

⚠️ **Nel consumo il residuo non si legge.** Il plafond si consuma sul **netto** della fattura: una riga negativa restituisce capienza alle righe
prima, e una risposta riga per riga non può saperlo. Per questo, anche a residuo zero, il titolo resta nella risposta: è chi consuma a dire che
non copre più niente.

⛔ **Chi consuma legge tutte le righe**, non solo la prima, e **l'ordine è parte del contratto**.

⛔ **Un importo solleva, con qualunque domanda.** `p_imponibile` è rimasto nella firma, che non si riordina, ma un importo accettato e ignorato
farebbe credere al chiamante di aver avuto una spezzatura.

---

### ⭐ La risposta è un composito, non un numero

Chi costruisce una riga fiscale ha bisogno insieme di codice IVA, aliquota, natura, inversione contabile, esigibilità, scissione e riferimento
normativo. Se la funzione tornasse la sola percentuale, il chiamante andrebbe a riprendere il resto per conto suo, cioè **ricostruirebbe la
decisione fuori dalla sua sede**.

Il significato delle parti che non si capisce dal nome:

* **`origine`** è **chi ha deciso**: `ARTICOLO`, `TIPO_UTENZA`, `TITOLO`, `ASSENTE`. È la parte che si legge per prima, da chi vuole sapere
  **perché** una riga porta quel codice. `ASSENTE` non è un errore: in bozza una riga senza IVA è legittima, e la ferma il cancello
  all'emissione.
* **`titolo_iva_id`** è il titolo che ha sostituito l'aliquota, se ce n'è uno.
* **`riferimento_normativo`** è la frase da stampare in fattura.
* **`quota`** è sempre vuota. Quanto copre il titolo lo dice chi consuma il plafond.

⚠️ **Esigibilità e scissione sono trasportate, non usate.** La scissione dei pagamenti non cambia l'aliquota: cambia **chi versa** l'imposta.

⚠️ **Senza il cliente escono vuote tutte e due.** Il regime di scissione **non è stato determinato**, e rispondere «immediata, non scissa» sarebbe
un'**affermazione** su un documento che potrebbe andare a una Pubblica Amministrazione. «Non lo so» si dice, non si tace.

---

### Che cosa è compito di chi chiama

* **La data.** È un parametro obbligatorio, mai la data di oggi: è quella di effettuazione dell'operazione, e su un documento vecchio resta quella
  di allora.
* **Il congelamento.** La funzione non controlla se il documento è congelato: è una proprietà del documento.
* **Un contesto che veda i titoli.** La funzione legge col perimetro di chi chiama: chi non vede i titoli del cliente ottiene l'aliquota
  ordinaria, in silenzio.

⛔ **È sola lettura**: non consuma il plafond e non scrive niente.

---

### Codici errore

* `E_IVA_PAESE_NON_IMPLEMENTATO` — il paese di chi emette non ha un'implementazione.
* Quelli dell'implementazione del paese, che passano di qui.

---

### Test

* `db/pgtap/vendite/test-fn-resolve-iva-riga.sql` — le due domande, i titoli, i rifiuti.
* `db/pgtap/vendite/test-esigibilita-iva-per-cassa-v1.sql` — esigibilità e scissione nella risposta.

---

### Note di migrazione

* 2026-10-04 — arriva la domanda di consumo, in coda alla firma; si ritira la terza, la proiezione di un importo sul residuo, che non aveva più
  chiamanti (brief-db-bom-flag-quantita-e-kit-in-fattura).

---

{% include-markdown "signature-core.md" %}
