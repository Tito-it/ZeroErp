## 📘 Documentazione Concettuale – Funzione `script.fn_gruppi_trascinati_da_uscita`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_esiti](/dbzero/vendite/tabelle/fatturazione_lotti_esiti) — gli esiti che l'uscita rimette in coda
>
> Approfondimento viste:
>
> * [script.vw_lotto_documento_righe](/dbzero/script/views/vw_lotto_documento_righe) — la catena fra le righe di fattura e i loro documenti, che legge
> * [vendite.vw_lotti_gruppi_azioni](/dbzero/vendite/views/vw_lotti_gruppi_azioni) — le azioni di riga dei documenti del lotto: ne espone il conteggio
>
> Approfondimento funzioni:
>
> * [vendite.fn_escludi_documento_da_giro](/dbzero/vendite/funzioni/fn_escludi_documento_da_giro) — il verbo dell'uscita, che rimette in coda i documenti trascinati
> * [script.fn_check_documento_escludibile_da_giro](/dbzero/script/funzioni/fn_check_documento_escludibile_da_giro) — i motivi per cui l'uscita è rifiutata
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — chi può uscire da un lotto, e la porta del reset

---

### 🎯 Scopo Principale

Dice quali altri documenti del lotto verrebbero via insieme a quello che si toglie dal giro: risponde con l'elenco
ordinato delle loro chiavi, vuoto quando l'uscita non trascina nessuno.

Sono i documenti che condividono una bozza di fattura con quello indicato: cancellata la bozza, tornano «da emettere».
La funzione non scrive e non solleva errori di dominio.

---

### Perché togliere un documento ne può trascinare altri

Una bozza di fattura può contenere righe di più documenti: come le attività si raggruppano in un documento fiscale lo
decide il motore della fatturazione, e niente garantisce che a ogni documento di origine corrisponda una fattura sola.

Togliere un documento dal giro cancella la sua bozza, e con essa le righe degli altri che c'erano dentro. Quegli altri
non si perdono: il loro esito torna in coda e si fatturano al giro successivo. Ma l'operatore deve saperlo prima di
confermare, non scoprirlo dopo.

Nel caso più comune la risposta è vuota: un documento caduto al pull, prima di diventare fattura, una bozza non l'ha mai
avuta.

---

### Una risposta, tre lettori

| Chi | Che cosa se ne fa |
| --- | --- |
| la lista dei documenti del lotto | mostra quanti documenti l'uscita trascinerebbe, dove l'azione è possibile |
| la conferma a video | lo dichiara prima che l'operatore prema |
| `vendite.fn_escludi_documento_da_giro` | sa a quali documenti rimettere l'esito in coda, e li restituisce al chiamante |

La lista e la conferma leggono il conteggio da `vendite.vw_lotti_gruppi_azioni`. Se le tre letture fossero scritte
separatamente, il giorno in cui una cambia l'operatore vedrebbe un numero e ne subirebbe un altro.

---

### Regole

* Guarda solo dentro il lotto indicato: una fattura di un altro lotto che contenesse lo stesso documento non è toccata
  dall'uscita.
* La catena che lega una riga di fattura al suo documento vive solo in `script.vw_lotto_documento_righe`: è facile da
  sbagliare, e la sua trappola è spiegata nella scheda di quella vista.
* ⛔ La bozza condivisa non è un motivo di rifiuto: rifiutare l'uscita lascerebbe bloccati anche i documenti dell'altra
  bozza, che non c'entrano niente.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — lotto assente o non positivo, oppure chiave del documento vuota.

---

### Test

* `test-uscita-documento-dal-giro-v1.sql` — l'uscita, i documenti trascinati e il loro ritorno in coda.

---

### Note di migrazione

* 2026-09-08 — nasce con l'uscita di un documento dal giro di fatturazione.

---

{% include-markdown "signature-core.md" %}
