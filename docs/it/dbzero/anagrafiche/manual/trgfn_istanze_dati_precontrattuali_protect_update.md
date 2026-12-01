## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_istanze_dati_precontrattuali_protect_update`

> **Ultimo aggiornamento**: 1 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.istanze_dati_precontrattuali](/dbzero/anagrafiche/tabelle/istanze_dati_precontrattuali) — la tabella protetta
> * [vendite.contratti_utilities](/dbzero/vendite/tabelle/contratti_utilities) — il contratto che nomina la riga
> * [vendite.offerte_commerciali_utilities](/dbzero/vendite/tabelle/offerte_commerciali_utilities) — l'offerta che nomina la riga
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_dati_precontrattuali_nominati_da](/dbzero/anagrafiche/funzioni/fn_dati_precontrattuali_nominati_da) — chi nomina la riga
> * [script.fn_porta_manutenzione_aperta](/dbzero/script/funzioni/fn_porta_manutenzione_aperta) — la porta di manutenzione

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_istanze_dati_precontrattuali_protect_update` impedisce di modificare o cancellare i dati
precontrattuali di una fornitura quando un contratto o un'offerta li hanno già letti.

---

### Dopo il contratto o l'offerta il dato è definitivo

Scatta prima di ogni modifica e di ogni cancellazione di una riga. Chi nomina la riga lo dice
`anagrafiche.fn_dati_precontrattuali_nominati_da`: un contratto (`vendite.contratti_utilities`), un'offerta
(`vendite.offerte_commerciali_utilities`) o nessuno. La funzione legge i documenti con i diritti del
proprietario: i documenti sono sotto RLS, e il blocco deve vederli anche quando sono di un'altra azienda.
Risponde solo il tipo di documento, mai il documento.

Se nessun documento nomina la riga, la scrittura passa. Se un documento la nomina:

* **una modifica** è rifiutata con `E_DATI_PRECONTRATTUALI_NOMINATI`. Il campo da evidenziare nel form è
  una colonna che cambia davvero (la prima in ordine di nome). Le colonne di audit e `tx_id` non contano.
  Un salvataggio che riscrive gli stessi valori passa;
* **una cancellazione** è rifiutata con `E_DATI_PRECONTRATTUALI_NOMINATI_DELETE`. Il blocco parla prima della
  chiave esterna del documento, che risponderebbe con un errore grezzo.

Il messaggio nomina l'istanza e il tipo di documento («un contratto», «un'offerta»). Il documento resta
coerente con i dati su cui è nato, e una correzione passa da una riga nuova usata in un documento nuovo.

Il blocco viene prima dello storico: una scrittura rifiutata non lascia una versione nello storico.

---

### La porta di manutenzione

Una riga nominata si corregge solo dalla porta `zeroerp.allow_dati_precontrattuali_override`, e solo dalla
sessione del migratore: la apre `script.fn_porta_manutenzione_aperta`, che lascia una riga nel diario delle
porte. Per l'applicazione la porta resta chiusa anche con la GUC accesa. La porta vale solo per la modifica: una
cancellazione la fermerebbe comunque la chiave esterna del documento, e il blocco la rifiuta sempre.

---

### Codici errore

* `E_DATI_PRECONTRATTUALI_NOMINATI` — modifica di una riga che un contratto o un'offerta nomina; il campo è
  la colonna che cambia.
* `E_DATI_PRECONTRATTUALI_NOMINATI_DELETE` — cancellazione di una riga che un contratto o un'offerta nomina.

---

### Test

* `db/pgtap/anagrafiche/test-dati-precontrattuali-nominati-v1.sql` — casi 5-9: l'offerta che nomina la riga,
  la modifica rifiutata, il salvataggio a valori uguali che passa, la cancellazione rifiutata, la riga che
  nessuno nomina e che si modifica; caso 10: la lettura dei documenti è `SECURITY DEFINER` col `search_path`
  fissato; casi 11-13: la porta aperta lascia passare la modifica solo dalla sessione del migratore, con la
  riga nel diario, e non apre mai la cancellazione.
* `db/pgtap/vendite/test-contratti-utilities-snapshot.sql` — il contratto che nomina la riga: la modifica e la
  cancellazione rifiutate, ciascuna col suo codice.

---

### Note di migrazione

* 2026-11-30 — il blocco vale anche per le offerte, ha un codice suo per la modifica (col campo) e uno per la
  cancellazione, lascia passare un salvataggio a valori uguali e ha la porta di manutenzione. Prima guardava
  solo i contratti e rispondeva `E_COLONNA_NON_MODIFICABILE`.
* 2026-12-01 — la porta di manutenzione vale solo per la modifica: sulla cancellazione apriva il blocco, ma la
  chiave esterna del documento la fermava comunque.

---

{% include-markdown "signature-core.md" %}
