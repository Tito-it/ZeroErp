## 📘 Documentazione Concettuale – Tabella `pagamenti.vendite_contabili_righe_stati`

> **Ultimo aggiornamento**: 17 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — le righe che portano questi stati
> * [pagamenti.transizioni_stati_contabile_riga](/dbzero/pagamenti/tabelle/transizioni_stati_contabile_riga) — come si passa da uno stato all'altro
> * [pagamenti.vendite_contabili_stati](/dbzero/pagamenti/tabelle/vendite_contabili_stati) — il catalogo gemello della distinta
> * [pagamenti.vendite_movimenti](/dbzero/pagamenti/tabelle/vendite_movimenti) — il movimento che nasce quando la riga è registrata
> * [config.tabelle_gestibili](/dbzero/config/tabelle/tabelle_gestibili) — la lista del pannello di configurazione, dove il catalogo sta
>
> Approfondimento funzioni:
>
> * [pagamenti.trgfn_vendite_contabili_righe_guard_stato_dati](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_stato_dati) — legge `richiede_abbinamento`
> * [pagamenti.trgfn_vendite_contabili_righe_guard_nascita](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_nascita) — legge `nascita_ammessa`
> * [pagamenti.trgfn_vendite_contabili_righe_guard_rata](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_rata) — legge `is_postabile` per la capienza
> * [pagamenti.fn_registra_distinta_interna](/dbzero/pagamenti/funzioni/fn_registra_distinta_interna) — porta ogni riga nel suo stato alla registrazione
> * [pagamenti.trgfn_vendite_contabili_righe_guard_movimento](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_movimento) — legge `ha_movimento`
> * [pagamenti.trgfn_vendite_contabili_guard_chiusura](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_chiusura) — non chiude una distinta con righe che la registrazione porta altrove
> * [pagamenti.trgfn_vendite_contabili_righe_guard_distinta_finale](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_distinta_finale) — rifiuta una riga che diventa `is_postabile` sotto una distinta finale
> * [pagamenti.fn_get_saldi_rate](/dbzero/pagamenti/funzioni/fn_get_saldi_rate) — conta le righe `is_postabile` di distinte non finali come denaro in arrivo
> * [pagamenti.fn_get_saldo_fattura_contabili](/dbzero/pagamenti/funzioni/fn_get_saldo_fattura_contabili) — la stessa somma, per fattura
> * [vendite.fn_saldo_sorgente_fondo](/dbzero/vendite/funzioni/fn_saldo_sorgente_fondo) — la stessa somma, per la fattura sorgente di un fondo
> * [script.fn_check_contabile_validabile](/dbzero/script/funzioni/fn_check_contabile_validabile) — legge `lavorata` alla validazione
> * [script.fn_check_riga_ripensabile](/dbzero/script/funzioni/fn_check_riga_ripensabile) e [script.fn_check_scarto_chiudibile](/dbzero/script/funzioni/fn_check_scarto_chiudibile) — con `lavorata` e `ha_movimento` riconoscono una riga scartata
> * [pagamenti.trgfn_vendite_contabili_guard_validazione](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_validazione) — chiama la check di validazione entrando in `VALIDATA`
> * [config.fn_pannello_scrivi](/dbzero/config/funzioni/fn_pannello_scrivi) — il verbo del pannello, che scrive anche questo catalogo
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — gli stati di riga nel modello degli incassi

---

### 🎯 Scopo Principale

La tabella **`pagamenti.vendite_contabili_righe_stati`** è il catalogo degli stati di
lavorazione di una **riga contabile**, con le bandiere che dicono che cosa ogni stato pretende e
permette.

Gli stati a catalogo sono `IMPORTATA`, `DA_ABBINARE`, `ABBINATA`, `SOSPESA`, `SCARTATA`,
`POSTATA`, `DA_ATTRIBUIRE` e il ritirato `STORNATA`; `ordine` dà la sequenza di avanzamento.

---

### Le bandiere, e perché sono tante

| Bandiera | Risponde a |
| --- | --- |
| `is_postabile` | «questa riga è **pronta** da registrare?» (vera solo su `ABBINATA`) |
| `is_final` | «da questo stato si va ancora da qualche parte?» (vera su `POSTATA`, `DA_ATTRIBUIRE` e sul ritirato `STORNATA`) |
| `richiede_abbinamento` | «questo stato pretende di sapere **a chi** appartiene la riga?» (vera su `ABBINATA` e `POSTATA`) |
| `lavorata` | «qualcuno ha **guardato** questa riga?» (falsa su `IMPORTATA` e `DA_ABBINARE`, vera sugli altri) |
| `ha_movimento` | «una riga in questo stato ha il suo **movimento**?» (vera su `POSTATA` e `DA_ATTRIBUIRE`) |
| `nascita_ammessa` | «una riga può **nascere** qui?» (vera su `DA_ABBINARE` e `ABBINATA`; il default è falso) |
| `codice_interno_alla_registrazione` | «in quale stato la **registrazione** porta una riga che sta qui?» (`ABBINATA` → `POSTATA`, `SOSPESA` → `DA_ATTRIBUIRE`; vuoto vuol dire che la registrazione la lascia com'è, come la `SCARTATA`) |

⭐ Le regole stanno nel catalogo e non dentro i guard che le applicano per la stessa ragione per
cui le transizioni stanno in una tabella: una regola in una tabella si legge e si cambia senza
toccare il codice.

---

### ⚠️ `richiede_abbinamento` non si ricava dalle altre

`ABBINATA` pretende fattura e cliente e **non è finale**: una regola costruita su `is_final`
l'avrebbe mancata del tutto. È la ragione per cui la bandiera esiste.

⚠️ **La rata resta fuori di proposito.** Su `ABBINATA` è facoltativa, perché la riga del fondo
fattura ha fattura sì e rata no: è un saldo per **trasferimento**. La colonna della rata c'è, e
questa bandiera non la comprende.

---

### ⭐ `lavorata` è la bandiera della validazione

`VALIDATA` vuol dire «ho finito di inserire»: entrando in `VALIDATA` una distinta non può avere
righe attive in uno stato non lavorato, perché dopo la registrazione nessuno le guarderebbe più.
La legge [script.fn_check_contabile_validabile](/dbzero/script/funzioni/fn_check_contabile_validabile),
chiamata dal guard di validazione, esposta dal dettaglio e ripetuta dalla registrazione.

La **sospesa è stata guardata** (ha un motivo), e la registrazione la porta a `DA_ATTRIBUIRE`.
Il default è `false`: uno stato nuovo non classificato è fail-closed.

---

### ⭐ Dove va una riga alla registrazione lo dice il catalogo

La registrazione ([fn_registra_distinta_interna](/dbzero/pagamenti/funzioni/fn_registra_distinta_interna))
non nomina stati: per ogni riga attiva legge `codice_interno_alla_registrazione`, e dello stato
d'arrivo `richiede_abbinamento` (movimento sulla fattura o senza) e `ha_movimento`.

* `ABBINATA` → `POSTATA`: il movimento sulla fattura.
* `SOSPESA` → `DA_ATTRIBUIRE`: il movimento senza fattura né cliente. `DA_ATTRIBUIRE` è denaro
  nostro, registrato, di un cliente ancora da capire: è finale, e si risolve ripensando la riga.
* `SCARTATA` resta com'è, senza movimento.

`ha_movimento` è una promessa che la tabella fa rispettare: una riga entra in uno stato con
movimento solo se il suo movimento c'è ed è coerente
([trgfn_vendite_contabili_righe_guard_movimento](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_movimento)),
e non nasce in quello stato. Il guard della chiusura legge `codice_interno_alla_registrazione`
per dire che non resta niente da registrare; il ripensamento la legge al contrario, per far
nascere lo storno nello stato che alla registrazione torna a quello dell'originale.

`codice_interno_alla_registrazione` riferisce `codice_interno` e non l'id (il catalogo si carica
per codice), col vincolo rinviato a fine transazione: il caricamento è riga per riga, e
`SOSPESA` nomina `DA_ATTRIBUIRE`. Default `false` e vuoto: uno stato nuovo non registra niente
finché il catalogo non lo dice.

---

### `SCARTATA` non è finale, `STORNATA` è ritirata

* **`SCARTATA` non è finale**: da lì si torna a `SOSPESA` per riprendere in mano una riga
  scartata per errore, finché la distinta non è registrata. Un catalogo che la dichiarasse
  finale mentre la matrice ammette il ritorno insegnerebbe il falso. Dopo la registrazione la
  scartata si chiude con un esito o si ripensa.
* **`STORNATA` è ritirata** (`obsoleto_dal` valorizzata). Non esiste il gesto che ce la
  porterebbe: lo storno non è un tipo di documento, è una contabile a **importi negativi**.
  ⚠️ Ritirata, **non spenta**: `attivo` resta vero, perché spegnerla romperebbe le righe che la
  referenziassero. Chi costruisce una lista di stati filtra `obsoleto_dal`; chi legge uno stato
  già scritto **non** filtra.

---

### ⛔ Gli id di questo catalogo non sono un contratto

Il CSV di seed **non porta la colonna `id`**, e il suo caricamento, ripetuto a ogni modifica del
file, usa il `codice` come chiave. Le funzioni e il seme della matrice risolvono questi stati per
`codice_interno`, mai incidendo un id; a differenza del catalogo gemello della distinta, dove gli
id sono nel CSV e sono un contratto. `codice_interno` è obbligatorio, unico e non si modifica
dopo la creazione. Il codice si scrive in maiuscolo.

---

### Chi scrive il catalogo

Oltre al seme, il catalogo è nel **pannello di configurazione**, con la nascita di righe nuove
ammessa e **solo per un SUPER_ADMIN**, perché è di tutte le aziende: il verbo del pannello crea stati e ne modifica codice, descrizione, bandiere, ordine,
`attivo`, `meta` e `obsoleto_dal`. Fuori dal pannello l'applicazione la **legge soltanto**.
Una modifica sulle colonne del CSV dura fino al prossimo caricamento del seme, che riconosce le
righe dal codice interno: un `codice` cambiato torna quello del seme.

Uno stato non si spegne finché lo nomina una riga o una transizione accesa della matrice: il
rifiuto chiede di ritirarlo con `obsoleto_dal`.

---

### ⚠️ Che cosa oggi non copre

* **Un SUPER_ADMIN cambia le bandiere dal pannello.** Nessuna colonna è riservata al
  seme, e ogni bandiera la legge il codice: `lavorata` accesa su `DA_ABBINARE` lascia validare una
  distinta con righe che nessuno ha guardato; `is_postabile` o `richiede_abbinamento` spostati
  cambiano che cosa si registra e che cosa si pretende da una riga; così `ha_movimento` e
  `codice_interno_alla_registrazione`, che decidono dove la registrazione porta il denaro, e
  `nascita_ammessa`, che apre le nascite in uno stato.

---

### Codici errore

* `E_CODICE_NON_MODIFICABILE`: un `UPDATE` cambia `codice_interno`.
* `E_CODICE_TROPPO_LUNGO_IN_MAIUSCOLO`: il codice portato in maiuscolo supera la lunghezza della colonna.
* `E_ATTIVO_BLOCK_SI_RITIRA`: si spegne uno stato nominato da una riga o da una transizione accesa.

---

### Test

* `db/pgtap/pagamenti/test-stati-contabili-vocabolario.sql` — `STORNATA` ritirata e accesa,
  `SCARTATA` non finale, `richiede_abbinamento` solo su `ABBINATA` e `POSTATA` e non derivabile
  da `is_final`, `lavorata` falsa solo su `IMPORTATA` e `DA_ABBINARE`, `codice_interno`
  obbligatorio.
* `db/pgtap/pagamenti/test-transizioni-stati-contabili.sql` — il grafo seminato, `STORNATA`
  fuori da ogni transizione, `POSTATA` senza uscite nella matrice.
* `db/pgtap/pagamenti/test-righe-contabili-guard-dati.sql` — `richiede_abbinamento` su
  `ABBINATA`, e la rata che non serve.
* `db/pgtap/config/test-costanti-catalogo-citate-dal-codice-v1.sql` — i codici di stato citati
  dal codice esistono a catalogo.
* `db/pgtap/pagamenti/test-fn-posta-contabile.sql` — la registrazione porta le abbinate a
  `POSTATA` e le sospese a `DA_ATTRIBUIRE`, e lascia le scartate.
* `db/pgtap/pagamenti/test-registrazione-presidi-v1.sql` — una riga non entra e non nasce in uno
  stato con movimento senza il suo movimento.

---

### Note di migrazione

* 2026-08-21 — arriva `richiede_abbinamento`; `SCARTATA` smette di essere finale (il catalogo
  dichiarava il contrario della matrice); `STORNATA` viene ritirata con `obsoleto_dal`.
* 2026-09-18 — arriva `lavorata`, che il controllo di validazione legge.
* 2026-12-14 — l'applicazione perde la scrittura diretta.
* 2026-12-14 — revisione pagamenti, giro 2b: nasce lo stato `DA_ATTRIBUIRE`, con la transizione
  `SOSPESA → DA_ATTRIBUIRE`; arrivano `ha_movimento` e `codice_interno_alla_registrazione`, e
  `codice_interno` diventa unico (lo pretende il riferimento della nuova colonna).
* 2026-12-15 — revisione pagamenti, giro 3: arriva `nascita_ammessa`. Fino ad allora una riga
  nasceva in qualunque stato senza movimento, anche in quello ritirato.

---

{% include-markdown "signature-core.md" %}
