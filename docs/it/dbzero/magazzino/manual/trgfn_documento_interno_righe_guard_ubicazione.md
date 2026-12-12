## 📘 Documentazione Concettuale – Trigger function `magazzino.trgfn_documento_interno_righe_guard_ubicazione`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.inventari_righe](/dbzero/magazzino/tabelle/inventari_righe) — dove è montato, sul magazzino dell'inventario
> * [magazzino.rettifiche_righe](/dbzero/magazzino/tabelle/rettifiche_righe) — dove è montato, sul magazzino della rettifica
> * [magazzino.trasferimenti_righe](/dbzero/magazzino/tabelle/trasferimenti_righe) — dove è montato, con due coppie: partenza e arrivo
> * [magazzino.ubicazioni](/dbzero/magazzino/tabelle/ubicazioni) — lo scaffale e il suo magazzino
>
> Approfondimento funzioni:
>
> * [magazzino.trgfn_documento_interno_righe_guard_testata](/dbzero/magazzino/funzioni/trgfn_documento_interno_righe_guard_testata) — il gemello: le righe seguono lo stato della testata
> * [script.fn_check_riga_magazzino](/dbzero/script/funzioni/fn_check_riga_magazzino) — la stessa domanda, posta dalla primitiva alla registrazione

---

### 🎯 Scopo Principale

**Lo scaffale di una riga di un documento interno è del magazzino del documento**, e lo si
dice quando la riga si scrive, non quando si registra. Una funzione per le tre famiglie: ogni
tabella di righe le passa il nome della testata, la colonna che la collega e una o più coppie
*(colonna del magazzino sulla testata, colonna dell'ubicazione sulla riga)*:

| Righe di… | Coppie |
| --- | --- |
| inventario | il magazzino dell'inventario e l'ubicazione |
| rettifica | il magazzino della rettifica e l'ubicazione |
| trasferimento | la partenza e l'ubicazione di partenza; l'arrivo e l'ubicazione di arrivo |

È montata prima dell'inserimento e dell'aggiornamento della colonna che collega la testata o di
una colonna di ubicazione: una riga che cambia documento, o scaffale, si giudica di nuovo.

---

### Che cosa giudica, e che cosa lascia agli altri

* Una riga **senza scaffale** passa: se il magazzino lo pretende lo dice la registrazione
  (`E_MAG_UBICAZIONE_OBBLIGATORIA`).
* Uno scaffale **non cambiato**, sulla stessa testata, passa: una modifica che tocca la
  quantità non rilegge niente.
* Una **testata assente** o uno **scaffale assente** passano: li giudicano il guard della
  testata e la chiave esterna.

Il resto della posizione (lotto e seriale, l'ubicazione che il magazzino pretende o vieta)
resta alla registrazione, che il pulsante «Registra» anticipa.

---

### ⚠️ Legge la testata e lo scaffale da proprietario

La funzione è `SECURITY DEFINER`: la testata e lo scaffale si leggono come sono, non sotto la
sicurezza di riga di chi scrive. Un guard che leggesse una riga collegata sotto la policy
dell'operatore la troverebbe assente quando è fuori perimetro, e la lascerebbe passare. Non è
eseguibile dall'applicazione: la chiama solo il trigger.

---

### La frase

`E_MAG_UBICAZIONE_DI_ALTRO_MAGAZZINO` nomina lo scaffale e il magazzino del documento. Lo
scaffale col suo **codice** se è della stessa azienda del magazzino; se è di un'altra azienda,
col solo **id**: il codice di un'altra azienda non si mostra. Il contesto porta la colonna
(il `campo` da accendere nel form), la tabella, la testata, lo scaffale e il magazzino.

---

### Codici errore

* `E_MAG_UBICAZIONE_DI_ALTRO_MAGAZZINO` — lo scaffale della riga non è del magazzino del
  documento (della partenza o dell'arrivo, nel trasferimento).

---

### Test

`db/pgtap/magazzino/test-documenti-interni-merce-e-identita-v1.sql` (test 16-22): rettifica e
inventario con lo scaffale di un altro magazzino, lo scaffale di un'altra azienda, il
trasferimento con partenza e arrivo scambiati, e una riga che cambia scaffale.

---

### Note di migrazione

* 2026-12-12 — nasce con `brief-db-revisione-magazzino` (Q26 (b)): prima lo scaffale di un altro
  magazzino lo rifiutava solo la registrazione.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
