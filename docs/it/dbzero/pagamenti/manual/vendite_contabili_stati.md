## 📘 Documentazione Concettuale – Tabella `pagamenti.vendite_contabili_stati`

> **Ultimo aggiornamento**: 16 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la testata che porta lo stato
> * [pagamenti.transizioni_stati_contabile](/dbzero/pagamenti/tabelle/transizioni_stati_contabile) — i passaggi ammessi fra questi stati
> * [pagamenti.vendite_contabili_righe_stati](/dbzero/pagamenti/tabelle/vendite_contabili_righe_stati) — il catalogo gemello, per le righe
> * [config.tabelle_gestibili](/dbzero/config/tabelle/tabelle_gestibili) — la lista del pannello di configurazione, dove il catalogo sta
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_registra_distinta_interna](/dbzero/pagamenti/funzioni/fn_registra_distinta_interna) — legge `is_registrabile`, e chiude in `CHIUSA`
> * [pagamenti.trgfn_vendite_contabili_guard_chiusura](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_chiusura) — legge `is_registrata`: si entra in una registrata solo registrando
> * [pagamenti.trgfn_vendite_contabili_guard_nascita](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_nascita) — legge `nascita_ammessa` e `is_registrabile` alla nascita della distinta
> * [pagamenti.trgfn_vendite_contabili_guard_finale](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_finale) — legge `is_final` per fermare la distinta
> * [pagamenti.fn_modifica_distinta](/dbzero/pagamenti/funzioni/fn_modifica_distinta) — legge `is_final` e `is_registrabile` per dire se la testata si modifica
> * [pagamenti.fn_cambia_stato_distinta](/dbzero/pagamenti/funzioni/fn_cambia_stato_distinta) — cerca lo stato voluto per `codice_interno`
> * [pagamenti.trgfn_vendite_contabili_guard_validazione](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_validazione) — legge `is_final` e `is_registrata` per l'annullo
> * [pagamenti.trgfn_vendite_contabili_righe_guard_distinta_finale](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_distinta_finale) — ferma le righe sotto `righe_lavorabili = false`, e sceglie il codice con `is_registrata`
> * [script.fn_check_riga_contabile_eliminabile_su_distinta](/dbzero/script/funzioni/fn_check_riga_contabile_eliminabile_su_distinta) — legge `righe_lavorabili` e `is_registrata` per l'eliminazione di una riga
> * [pagamenti.trgfn_vendite_contabili_guard_transizione](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_transizione) — i passaggi fra questi stati, dalla matrice
> * [config.fn_pannello_scrivi](/dbzero/config/funzioni/fn_pannello_scrivi) — il verbo del pannello, che scrive anche questo catalogo
>
> Guide:
>
> * [Frontend standards](/dev/frontend/frontend-standards) — l'informazione di stato nel drawer (`infoKey`)

---

### 🎯 Scopo Principale

Il catalogo degli stati della distinta contabile: `BOZZA`, `IMPORTATA`, `VALIDATA`,
`CHIUSA`, `ANNULLATA`. Oltre al codice, ogni stato dichiara se è finale, se da lì si può
registrare, se la distinta in quello stato è registrata, se le righe sotto di lui si lavorano
ancora e se una distinta può nascere in quello stato.

---

### ⭐ Le domande si fanno al catalogo, non al nome dello stato

Quattro bandiere rispondono alle domande che il codice altrimenti scriverebbe come letterali:

* **`is_registrabile`** — «da questo stato si può registrare?». Vera **solo** su
  `VALIDATA`. La legge il nucleo della registrazione
  ([fn_registra_distinta_interna](/dbzero/pagamenti/funzioni/fn_registra_distinta_interna))
  per rifiutarla (`E_CONTABILE_NON_REGISTRABILE`), e il dettaglio della
  distinta la espone per spegnere «Registra» col motivo invece di finire in un rifiuto. Una
  bandiera e non una funzione di check: il motivo è uno e statico, lo stato.
* **`is_registrata`** — «la distinta in questo stato è registrata?». Vera **solo** su
  `CHIUSA`. Entrarci pretende la conferma e nessuna riga ancora da registrare
  ([guard della chiusura](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_chiusura)):
  si entra in una registrata solo registrando.
* **`righe_lavorabili`** — «sotto questo stato le righe della distinta si lavorano
  ancora?». Falsa sulle due finali, `CHIUSA` e `ANNULLATA`.
* **`nascita_ammessa`** — «una distinta può nascere in questo stato?». Vera su `BOZZA` (la
  distinta che l'operatore digita) e su `VALIDATA` (la distinta prodotta dal sistema, che
  nasce già completa); gli altri stati si raggiungono solo con un passaggio. La nascita ha più
  di uno stato legittimo, quindi non basta uno stato iniziale unico: è una risposta per stato.
  La legge [trgfn_vendite_contabili_guard_nascita](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_nascita),
  che rifiuta la nascita in uno stato senza la bandiera (`E_CONTABILE_NASCITA_NON_AMMESSA`).

Tutte valgono `false` per default: uno stato nuovo è fail-closed finché qualcuno non
dichiara il contrario.

`is_final` lo leggono anche il guard che ferma la distinta in uno stato finale
([trgfn_vendite_contabili_guard_finale](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_finale))
e il verbo che modifica la testata, che con `is_registrabile` riconosce la bozza.

---

### ⚠️ Le due finali: uguali per le righe, opposte per il registro

`CHIUSA` e `ANNULLATA` sono entrambe finali, e per le righe dicono la stessa cosa: sotto
nessuna delle due una riga si modifica (`righe_lavorabili` falsa). Per il registro dicono
l'opposto: la chiusa ha prodotto i movimenti, e un errore si rimedia ripensando la riga;
l'annullata non è mai successa, e quel denaro per il registro non è mai arrivato. A
distinguerle è `is_registrata`, non `is_final`.

`righe_lavorabili` la leggono:

* il guard delle righe ([trgfn_vendite_contabili_righe_guard_distinta_finale](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_distinta_finale)):
  sotto `false` ogni scrittura su una riga è rifiutata, con un codice per la registrata e uno
  per l'annullata (lo sceglie `is_registrata`);
* la check di eliminabilità della riga, che con `is_registrata` distingue i due motivi;
* la coda del riconciliatore: le righe escono dalla lista di lavoro;
* il frontend, che spegne le azioni di riga.

Il guard di validazione della testata
([trgfn_vendite_contabili_guard_validazione](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_validazione))
riconosce l'annullo come «entrare in uno stato finale non registrato» (`is_final` e non
`is_registrata`), e lo ammette solo su una distinta `MANUALE`.

---

### Il testo dello stato è un indirizzo, non una frase

Il `meta` di ogni stato porta la chiave i18n `nessuna_azione_key`
(`pagamenti.distinte.stato_info.<stato>`): è il testo che il drawer della distinta mostra
per dire *dove si è* (bozza: si digita · validata: pronta da registrare, il denaro non è
ancora registrato · registrata …). Il backend la trasporta come `stato_info_key`, il
frontend la passa alla barra delle azioni del drawer: è lo stesso meccanismo degli altri
cataloghi di stato, descritto in
[frontend-standards](/dev/frontend/frontend-standards) («L'informazione di stato»).

⚠️ Il testo **non** sta qui: qui c'è solo l'indirizzo.

---

### Da dove vengono i valori, e chi li scrive

Il seme del catalogo, id compresi, sta nel CSV `80_data/sql/pagamenti/vendite_contabili_stati.csv`.
Il caricamento si ripete a ogni modifica del file e riscrive, sulle righe del seme, tutte le
colonne che il CSV porta: bandiere e `meta` comprese.

L'id di `BOZZA` (1) è un contratto: è il default della colonna `stato_id` della testata,
perché un default di colonna non può cercare uno stato per codice. `codice_interno` è unico e
non si modifica dopo la creazione; il codice si scrive in maiuscolo.

Il seme non è l'unico scrittore. Il catalogo è nel **pannello di configurazione**, con la nascita
di righe nuove ammessa e **solo per un SUPER_ADMIN**, perché è di tutte le aziende: il verbo del pannello crea stati e ne modifica codice, descrizione,
bandiere, ordine, `attivo`, `meta` e `obsoleto_dal`. Fuori dal pannello l'applicazione la
**legge soltanto**. Una modifica sulle colonne del CSV dura fino al prossimo
caricamento del seme.

Uno stato non si spegne finché lo nomina una distinta o una transizione accesa della matrice:
il rifiuto chiede di ritirarlo con `obsoleto_dal`.

---

### ⚠️ Che cosa oggi non copre

* **Un SUPER_ADMIN cambia le bandiere dal pannello.** Nessuna colonna è riservata al
  seme, e ogni bandiera la legge il codice: `is_registrabile` acceso su `BOZZA` fa registrare una
  distinta che non è passata dalla validazione, con righe che nessuno ha guardato (la quadratura
  la rifà la registrazione); `righe_lavorabili` acceso su `CHIUSA` lascia lavorare le righe
  registrate; `is_registrata` spento su `CHIUSA` fa della chiusura un annullo, e lascia chiudere
  senza registrare; `nascita_ammessa` acceso su `CHIUSA` fa nascere una distinta già chiusa,
  senza registrazione; uno stato nuovo nato dal pannello non ha transizioni.

---

### Codici errore

* `E_CODICE_NON_MODIFICABILE`: un `UPDATE` cambia `codice_interno`.
* `E_CODICE_TROPPO_LUNGO_IN_MAIUSCOLO`: il codice portato in maiuscolo supera la lunghezza della colonna.
* `E_ATTIVO_BLOCK_SI_RITIRA`: si spegne uno stato nominato da una distinta o da una transizione accesa.

---

### Test

* `db/pgtap/pagamenti/test-vendite-contabili-stato-obbligatorio.sql` — l'id 1 è `BOZZA`,
  contratto del default della testata.
* `db/pgtap/pagamenti/test-stati-contabili-vocabolario.sql` — `is_registrabile` vero solo su
  `VALIDATA`, `codice_interno` obbligatorio.
* `db/pgtap/pagamenti/test-righe-distinta-annullata-congelate-v1.sql` — `righe_lavorabili`:
  la bandiera c'è, fail-closed; sotto un'annullata e sotto una chiusa le righe non si toccano,
  ciascuna col suo codice.
* `db/pgtap/pagamenti/test-fn-posta-contabile.sql` — una distinta non registrabile non si
  registra; la registrazione la porta a `CHIUSA`.
* `db/pgtap/pagamenti/test-registrazione-presidi-v1.sql` — una distinta portata a `CHIUSA`
  senza registrarla è rifiutata.
* `db/pgtap/pagamenti/test-distinta-giro-2a-v1.sql` — `nascita_ammessa`: nessuna distinta
  nasce `CHIUSA`, una generata nasce `VALIDATA`.

---

### Note di migrazione

* 2026-02-13 — prima revisione del catalogo.
* 2026-09-15 — il `meta` di tutti e cinque gli stati riceve `nessuna_azione_key`.
* 2026-09-18 — nasce `is_registrabile`: la registrazione smette di confrontare il
  letterale `'VALIDATA'`.
* 2026-09-30 — nasce `righe_lavorabili`.
* 2026-12-14 — l'applicazione perde la scrittura diretta. Lo stesso giorno nasce
  `nascita_ammessa`, vera su `BOZZA` e `VALIDATA`.
* 2026-12-14 — revisione pagamenti, giro 2b: nasce `is_registrata`, vera su `CHIUSA`, e
  `CHIUSA` perde `righe_lavorabili`. Prima sotto una chiusa le righe si lavoravano ancora (una
  sospesa aveva la registrazione tardiva, una scartata si riprendeva), e `righe_lavorabili`
  bastava a riconoscere l'annullata.

---

{% include-markdown "signature-core.md" %}
