## 📘 Documentazione Concettuale – Tabella `pagamenti.centri_riscossione`

> **Ultimo aggiornamento**: 17 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_movimenti](/dbzero/pagamenti/tabelle/vendite_movimenti) — ogni movimento dice da quale centro è arrivato il denaro
> * [pagamenti.enti_incasso](/dbzero/pagamenti/tabelle/enti_incasso) — i canali, ciascuno appoggiato a un centro
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta porta il centro di riscossione
> * [config.tabelle_gestibili](/dbzero/config/tabelle/tabelle_gestibili) — la lista del pannello di configurazione, dove la tabella sta
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_get_saldo_fattura](/dbzero/pagamenti/funzioni/fn_get_saldo_fattura) — usa i due flag per separare `incassato` da `saldo`
> * [pagamenti.fn_get_saldi_rate](/dbzero/pagamenti/funzioni/fn_get_saldi_rate) — la stessa separazione, rata per rata
> * [pagamenti.fn_posta_contabile](/dbzero/pagamenti/funzioni/fn_posta_contabile) — riporta il centro della distinta sui movimenti che scrive
> * [pagamenti.fn_conferma_sistemazione](/dbzero/pagamenti/funzioni/fn_conferma_sistemazione) — cerca il centro di compensazione per la distinta della compensazione
> * [pagamenti.trgfn_sistemazioni_guard_dati](/dbzero/pagamenti/funzioni/trgfn_sistemazioni_guard_dati) — pretende che la distinta di una compensazione stia sul centro di compensazione
> * [vendite.fn_sync_contabili_fondo_fattura](/dbzero/vendite/funzioni/fn_sync_contabili_fondo_fattura) — sceglie il centro dei fondi fattura
> * [config.fn_pannello_scrivi](/dbzero/config/funzioni/fn_pannello_scrivi) — il verbo del pannello, che scrive anche questa tabella
> * [pagamenti.trgfn_centri_riscossione_guard_interno](/dbzero/pagamenti/funzioni/trgfn_centri_riscossione_guard_interno) — un centro con dei canali non diventa interno
> * [dbops.trgfn_prevent_deactivate_if_children](/dbzero/dbops/funzioni/trgfn_prevent_deactivate_if_children) — il blocco dello spegnimento
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — i centri nel modello degli incassi
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — il pannello di configurazione

---

### 🎯 Scopo Principale

La tabella **`pagamenti.centri_riscossione`** è il catalogo delle **origini di incasso** dei
movimenti di vendita: i canali di cassa (banca, posta, cassa) e i due centri interni, fondo
fattura e compensazione.

È condivisa per costruzione: non ha una colonna di emittente, e quindi nemmeno una row
security. Un proprietario andrebbe prima inventato, e il modello non ce l'ha.

---

### ⚠️ I due flag marcano i centri **non di cassa**

`is_fondo_fattura` e `is_compensazione` identificano i due centri interni. Un movimento su
uno di questi centri registra denaro **spostato** da un documento a un altro, non incassato
da un canale.

| Domanda | Che cosa si somma |
| --- | --- |
| «questa fattura è ancora da pagare?» | **tutti** i movimenti: il trasferimento la salda davvero |
| «quanto è **entrato**?» | solo i centri di cassa: questi due vanno **esclusi** |

🔴 La distinzione va messa nella **prima** misura che si scrive, non aggiunta dopo: un
cruscotto di incassato che somma tutto conta come denaro arrivato qualcosa che è stato solo
spostato, e l'errore non si vede, perché il numero è plausibile e cresce nel verso
giusto. **I due flag esistono anche per questo.** Le funzioni dei saldi
([fn_get_saldo_fattura](/dbzero/pagamenti/funzioni/fn_get_saldo_fattura),
[fn_get_saldi_rate](/dbzero/pagamenti/funzioni/fn_get_saldi_rate)) li usano così: la colonna
`incassato` somma solo i movimenti su un centro di cassa.

I flag li leggono anche le sistemazioni: la distinta di una compensazione nasce sul centro di
compensazione, e il guard dei dati dell'atto rifiuta una distinta su un altro centro. Il giro dei
fondi fattura scrive le sue distinte sul centro dei fondi.

---

### ⭐ Un solo centro per ruolo, e mai tutti e due i ruoli

| Vincolo | Dice |
| --- | --- |
| `uq_centri_riscossione_compensazione` *(parziale)* | **un solo** centro di compensazione |
| `uq_centri_riscossione_fondo_fattura` *(parziale)* | **un solo** centro per i fondi fattura |
| `chk_centri_riscossione_ruolo_esclusivo` | un centro è di compensazione **oppure** di fondo fattura, mai tutti e due |
| `uq_centri_riscossione_codice` | il `codice` è univoco |

I due indici unici sono **parziali**: valgono solo sulle righe col flag acceso, quindi i
centri di cassa possono essere quanti servono. Chi cerca il centro dei fondi fattura legge
una riga che il database garantisce unica.

⭐ **Un vincolo saturo e un vincolo rispettato hanno lo stesso aspetto finché non si prova ad
aggiungere.** Per questo il test di questa tabella prova il comportamento (un terzo centro
neutro entra, un secondo centro di compensazione no) e non l'esistenza dei vincoli.

⭐ **Un centro con dei canali d'incasso, anche ritirati, non diventa interno**
(`E_CENTRO_RISCOSSIONE_CON_CANALI`), e un canale non si appoggia a un centro interno.
Nemmeno una distinta compilata a mano ci nasce (`E_CONTABILE_CENTRO_INTERNO`).

Il `codice` si scrive in maiuscolo, e `codice_interno` non si modifica dopo la creazione.

---

### Da dove vengono le righe, e chi le scrive

Il seme sta nel CSV `80_data/sql/pagamenti/centri_riscossione.csv`: i due centri interni
(`FONDI_FATTURA`, `COMPENSAZIONI`) e i tre centri reali (`BANCA`, `POSTE`, `CASSA`), senza i
quali una contabile di incasso vero non è creabile. Su un database ricostruito da zero ci sono
tutti. Il caricamento si ripete a ogni modifica del file e riscrive, sulle righe del seme, tutte
le colonne che il CSV porta.

La tabella però non ha solo il seme come scrittore:

* è nel **pannello di configurazione** ([config.tabelle_gestibili](/dbzero/config/tabelle/tabelle_gestibili)),
  con la nascita di righe nuove ammessa, **solo per un SUPER_ADMIN**: il catalogo è di tutte le
  aziende. Il verbo del pannello crea centri e ne modifica
  `codice`, `descrizione`, `attivo`, `meta` e i due flag; `codice_interno` lo scrive alla
  nascita;
* l'applicazione la **legge soltanto**: niente inserimento, modifica o cancellazione diretti.

Una modifica fatta dal pannello sulle colonne che il CSV porta dura fino al prossimo
caricamento del seme.

---

### Spegnere un centro

Un centro si spegne con `attivo`, e il database lo rifiuta finché lo nominano un canale acceso,
un movimento attivo o **una distinta qualsiasi**: le distinte non hanno una colonna `attivo`, e il
blocco le conta tutte, anche quelle chiuse o annullate. La tabella non ha `obsoleto_dal`: un
centro non si ritira.

---

### ⚠️ Che cosa oggi non copre

* **Un SUPER_ADMIN può ancora spostare un flag** su un centro senza canali, e cambia all'indietro
  l'`incassato` di ogni fattura e il centro che sistemazioni e fondi cercano.
* **Un centro usato da una distinta non si spegne più.** Il blocco conta ogni distinta, e il
  centro non ha un ritiro: resta acceso per sempre.

---

### Codici errore

* `E_CENTRO_RISCOSSIONE_CON_CANALI`: un centro con dei canali diventa interno.
* `E_PERMESSO_NEGATO`: dal pannello scrive chi non è SUPER_ADMIN.
* `E_CODICE_NON_MODIFICABILE`: un `UPDATE` cambia `codice_interno`.
* `E_CODICE_TROPPO_LUNGO_IN_MAIUSCOLO`: il `codice` portato in maiuscolo supera la lunghezza della colonna.
* `E_ATTIVO_BLOCK_CHILDREN_ACTIVE`: si spegne un centro nominato da un canale acceso o da un movimento attivo.
* `E_ATTIVO_BLOCK_CHILDREN_EXIST`: si spegne un centro nominato da una distinta.

---

### Test

* `db/pgtap/pagamenti/test-centri-riscossione-vincoli-ruolo.sql` — i cinque centri del seed ci
  sono dopo il solo giro delle migrazioni; un solo centro per ruolo, nessuno con entrambi; un
  terzo centro neutro entra, un secondo centro di compensazione o di fondo fattura no, un centro
  con entrambi i ruoli no.
* `db/pgtap/pagamenti/test-enti-incasso-verbi-e-ritiro-v1.sql` — il centro con dei canali che non
  diventa interno e non si spegne; il pannello, per un operatore e per un SUPER_ADMIN.

---

### Note di migrazione

* 2026-02-17 — le due righe interne (`FONDI_FATTURA`, `COMPENSAZIONI`) vengono inserite a
  mano: su un database ricostruito da zero la tabella restava vuota, e non funzionavano né i
  fondi fattura né le compensazioni.
* 2026-08-21 — si scopre che due vincoli dichiarati nelle migrazioni non esistevano.
  `uq_centri_riscossione_compensazione` era un `UNIQUE` **totale** sul booleano (il `where:`
  era stato scritto su un `addUniqueConstraint`, che quell'attributo non ha, ed era stato
  ignorato in silenzio): la tabella non poteva contenere più di due righe, e nessuno se ne era
  accorto perché ne aveva esattamente due. Il `CHECK` di esclusività, dichiarato in un changeSet
  del 2026-02-11, non era mai stato eseguito: il blocco SQL era annidato nell'elenco delle
  colonne. Entrambi vengono rimessi in piedi, e nasce l'unicità del centro fondo fattura, mai
  dichiarata prima: fino ad allora chi sceglieva quel centro prendeva il primo per id.
* 2026-08-21 — la sede delle righe diventa il CSV, che porta anche `BANCA`, `POSTE` e `CASSA`.
* 2026-12-14 — l'applicazione perde la scrittura diretta: restano il seme e il pannello.
* 2026-12-16 — dal pannello la scrive solo un SUPER_ADMIN.

---

{% include-markdown "signature-core.md" %}
