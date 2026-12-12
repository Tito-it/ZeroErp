## 📘 Documentazione Concettuale – Tabella `magazzino.trasferimenti_righe`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.trasferimenti](/dbzero/magazzino/tabelle/trasferimenti) — la testata
> * [magazzino.lotti](/dbzero/magazzino/tabelle/lotti) — il lotto spostato
> * [magazzino.assets](/dbzero/magazzino/tabelle/assets) — il pezzo serializzato spostato
> * [magazzino.ubicazioni](/dbzero/magazzino/tabelle/ubicazioni) — le posizioni di partenza e di arrivo
>
> Approfondimento funzioni:
>
> * [magazzino.fn_posta_trasferimento](/dbzero/magazzino/funzioni/fn_posta_trasferimento) — l'operazione che trasforma le righe in movimenti
> * [magazzino.trgfn_documento_interno_righe_guard_testata](/dbzero/magazzino/funzioni/trgfn_documento_interno_righe_guard_testata) — le righe seguono lo stato della testata
>
> Guide:
>
> * [Linee guida SQL — sezione 10 RLS](/linee-guida-sql#10-row-level-security-rls) — il meccanismo comune del perimetro

---

### 🎯 Scopo Principale

**Le righe di [magazzino.trasferimenti](/dbzero/magazzino/tabelle/trasferimenti)**: per
ogni articolo (ed eventualmente lotto o pezzo serializzato) quanto viene spostato (`qta`,
sempre positiva) e, quando servono, l'ubicazione di partenza (`ubicazione_id_da`) e quella di
arrivo (`ubicazione_id_a`).

Ogni riga è il punto preciso da cui nasce la coppia di movimenti di uscita e di entrata: due
righe del registro con la stessa sorgente, il documento (`TRASFERIMENTO`, la testata) e, in
`sorgente_riga`, questa riga, e due causali. Una riga citata dal registro non si può cancellare.

---

### Lotto e seriale sono chiavi

`lotto_id` ([magazzino.lotti](/dbzero/magazzino/tabelle/lotti)) e `asset_id`
([magazzino.assets](/dbzero/magazzino/tabelle/assets)) sono riferimenti, non testi liberi:
senza, l'operazione non avrebbe niente da passare alla primitiva del registro. Se l'articolo
li pretende (`requires_lotto`, `requires_serial`) è l'operazione a rifiutare una riga senza;
«il lotto è di questo articolo» lo controlla lei, non un CHECK.

Con un pezzo serializzato si sposta **un** pezzo.

Lotto e pezzo devono essere della stessa azienda del trasferimento: lo controllano già i guard
della riga, alla scrittura (`trgfn_guard_riferimento_stesso_emittente`).

---

### Ogni ubicazione è del suo magazzino

L'ubicazione di partenza è del magazzino di partenza, quella di arrivo del magazzino di arrivo:
lo dice la tabella quando la riga si scrive o cambia scaffale, con
[magazzino.trgfn_documento_interno_righe_guard_ubicazione](/dbzero/magazzino/funzioni/trgfn_documento_interno_righe_guard_ubicazione)
(`E_MAG_UBICAZIONE_DI_ALTRO_MAGAZZINO`). La frase nomina lo scaffale col suo codice se è della
stessa azienda, altrimenti col solo id.

Il resto della posizione si giudica alla registrazione, con la stessa verifica di riga che usa la
primitiva del registro, prima per la partenza e poi per l'arrivo: l'ubicazione che il magazzino
pretende o vieta (`E_MAG_UBICAZIONE_OBBLIGATORIA`, `E_MAG_UBICAZIONE_NON_AMMESSA`), il lotto e il
seriale pretesi o vietati dall'articolo. Il pulsante «Registra» lo dice prima del clic.

---

### Partenza e arrivo non coincidono

Le due ubicazioni di una riga, se ci sono entrambe, sono diverse. Quando la testata sposta
merce dentro lo stesso magazzino le due ubicazioni sono obbligatorie: è la registrazione a
rifiutare una riga che ne manca, perché partenza e arrivo coinciderebbero
(`E_MAG_TRASFERIMENTO_STESSA_POSIZIONE`).

---

### Le righe seguono la testata

Le righe si scrivono solo con la testata in `DRAFT`: in `CONFIRM`, `POSTED` e `CANCEL` sono
congelate (`E_MAG_DOCUMENTO_RIGHE_CONGELATE`), anche durante la registrazione, che sulle righe del
trasferimento non scrive niente.

---

### Chi può vedere

Le righe seguono la testata: `rls_trasferimenti_righe_ef_whitelist` risale al trasferimento,
e da lì al magazzino di origine e al suo emittente. L'applicazione ha sulla tabella il solo
`SELECT`. Meccanismo comune: [Linee guida SQL — sezione 10 RLS](/linee-guida-sql#10-row-level-security-rls).

---

### Chi scrive

L'applicazione legge questa tabella e non la scrive: ogni scrittura passa da un **verbo**, che controlla il livello dell'operatore e il perimetro prima di scrivere. Una riga nasce con [fn_aggiungi_riga_trasferimento](/dbzero/magazzino/funzioni/fn_aggiungi_riga_trasferimento), si modifica con [fn_modifica_riga_documento_interno](/dbzero/magazzino/funzioni/fn_modifica_riga_documento_interno) e si toglie con [fn_togli_riga_documento_interno](/dbzero/magazzino/funzioni/fn_togli_riga_documento_interno), solo con la testata in `DRAFT`.

---

### Codici errore

* `E_MAG_DOCUMENTO_RIGHE_CONGELATE`: una riga scritta, cambiata o cancellata con la testata fuori
  da `DRAFT`.
* `E_MAG_UBICAZIONE_DI_ALTRO_MAGAZZINO`: l'ubicazione di partenza non è del magazzino di
  partenza, o quella di arrivo del magazzino di arrivo.
* `E_MAG_TRASFERIMENTO_STESSA_POSIZIONE`: alla registrazione, una riga nello stesso magazzino
  senza le due ubicazioni.

---

### Note di migrazione

* 2026-09-15 — la tabella entra nel primo lotto del magazzino
  (`brief-db-magazzino-lotto-1-terreno-vuoto`, §4.7); `lotto_id` e `asset_id` prendono il posto
  dei due testi liberi `lotto` e `seriale`.
* 2026-09-28 — con il posting del trasferimento arrivano le ubicazioni di partenza e di arrivo
  (`brief-db-magazzino-lotto-3-scarico-da-ddt`).
* 2026-11-08 — i movimenti non citano più la riga come tipo a sé (`TRASFERIMENTO_RIGA`, ritirato
  da `config.sorgenti`): citano il documento e la riga.
* 2026-11-23 — in sola lettura per l'applicazione: la scrivono i verbi (`brief-db-magazzino-tutte-le-scritture-dal-verbo`, Lotto 2).
* 2026-12-12 — `brief-db-revisione-magazzino`: le ubicazioni si giudicano alla scrittura della riga,
  e in `CONFIRM` le righe non si scrivono più nemmeno dalla registrazione.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
