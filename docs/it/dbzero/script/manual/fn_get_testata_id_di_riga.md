## 📘 Documentazione Concettuale – Funzione `script.fn_get_testata_id_di_riga`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — i codici dei tipi di documento, e per ciascuno la tabella delle righe
> * [vendite.contratti_righe_componenti](/dbzero/vendite/tabelle/contratti_righe_componenti) — una delle tabelle nipoti che risalgono dalla riga alla testata
> * [vendite.resi_righe_rientri](/dbzero/vendite/tabelle/resi_righe_rientri) — i rientri di una riga di reso, l'altra forma di nipote
>
> Approfondimento funzioni:
>
> * [script.fn_get_stato_testata_documento](/dbzero/script/funzioni/fn_get_stato_testata_documento) — il gemello: dalla testata allo stato
> * [vendite.trgfn_doc_righe_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_righe_lock_fuori_bozza) — il lock delle righe, montato a livello riga sulle tabelle nipoti
> * [vendite.trgfn_ddt_riga_legame_guard](/dbzero/vendite/funzioni/trgfn_ddt_riga_legame_guard) — il guard del legame di una riga di DDT, che risale al DDT per leggerne lo stato
> * [script.trgfn_componenti_guard_obbligatorio](/dbzero/script/funzioni/trgfn_componenti_guard_obbligatorio) — il componente obbligatorio, che distingue la cascata dalla cancellazione diretta
> * [config.fn_sorgente_livelli](/dbzero/config/funzioni/fn_sorgente_livelli) — dove il catalogo espone righe e colonna della testata per ogni tipo

---

### 🎯 Scopo Principale

Dice di quale documento è una riga: dal tipo di documento e dall'id di una sua riga risponde l'id della testata,
leggendo la riga senza passare dalla sua row security.

Le righe si toccano solo finché il documento è in bozza. Una riga porta la sua testata e il controllo la legge
direttamente; alcune tabelle però stanno un livello più sotto (i componenti di una riga di kit, i rientri di una riga
di reso) e conoscono solo la riga. Per sapere se il documento è ancora in bozza bisogna prima risalire dalla riga alla
testata: è questo il passo che la funzione fa.

---

### Un id o NULL

* **Un id** — la testata della riga. La colonna della testata è obbligatoria su tutte le tabelle di righe.
* **NULL** — la riga non esiste: è stata cancellata (e il figlio se ne va con lei), oppure l'id è sbagliato e sarà la
  chiave esterna a dirlo. Anche un id mancante o non positivo risponde NULL. Il chiamante tratta il NULL come il
  gemello tratta la testata assente: lascia passare.

---

### I tipi ammessi li dice il catalogo

Il tipo si scrive col codice del catalogo delle sorgenti (`CONTRATTO`, `PREVENTIVO`, `ORDINE_VENDITA`…). La funzione
gestisce **ogni tipo che nel catalogo dichiara le sue righe**: legge la tabella delle righe e la colonna della testata
che il catalogo espone per quel tipo (`config.fn_sorgente_livelli`), e non ha un elenco suo. Un tipo di documento
nuovo con righe entra dichiarandole nel catalogo, senza toccare la funzione.

Conta la dichiarazione, non l'interruttore: un tipo spento resta gestito, perché le sue righe esistono ancora e il
lock deve continuare a risalire alla testata.

Un tipo che non esiste, o che non dichiara righe (un'attività, un'email), e i nomi brevi come `OFFERTA` o `DDT`, non
sono un dato sbagliato ma un chiamante rotto: `E_DOC_TIPO_NON_GESTITO`, come per il gemello.

---

### ⛔ Perché `SECURITY DEFINER`

Le tabelle di righe hanno la row security. Un controllo che leggesse la riga con i permessi di chi lavora, davanti a
una riga che quella persona non può vedere, otterrebbe «nessuna riga», la scambierebbe per «la riga non c'è più» e
lascerebbe passare proprio chi sta fuori perimetro. È la stessa ragione del gemello.

La funzione gira quindi coi diritti del proprietario, che è anche il proprietario delle tabelle di righe. Il perimetro
è stretto apposta: legge una colonna di una riga, scelta dal tipo di documento; nessun nome di tabella arriva dal
chiamante.

Il catalogo delle sorgenti però si modifica anche dal pannello di configurazione, quindi ciò che dichiara non basta.
Prima di leggere, la funzione controlla che la colonna dichiarata sia davvero la chiave esterna che lega la tabella
delle righe alla tabella del documento **dello stesso tipo**. Se qualcuno sposta la dichiarazione su un'altra colonna,
o sulle righe di un altro tipo di documento, la funzione si ferma con `E_SORG_CONF` invece di rispondere la testata di
un altro documento: il lock non si apre per un errore di configurazione.

---

### Chi la chiama

* `vendite.trgfn_doc_righe_lock_fuori_bozza`, quando è montato a livello riga sulle tabelle nipoti: i componenti delle
  righe di contratto, offerta, preventivo, ordine e DDT, e i rientri delle righe di reso.
* `script.trgfn_componenti_guard_obbligatorio`, alla cancellazione di un componente di kit: il NULL dice che la riga del
  documento non c'è più, e il componente se ne va con lei.
* `vendite.trgfn_ddt_riga_legame_guard`, che quando la porta di ritiro del legame è aperta risale al DDT della riga per
  leggerne lo stato.

---

### Codici errore

* `E_DOC_TIPO_NON_GESTITO` — il tipo di documento non esiste nel catalogo o non dichiara righe (tecnico).
* `E_SORG_CONF` — la colonna che il catalogo dichiara non è la chiave esterna dalle righe alla tabella del documento
  di quel tipo: è il catalogo a essere sbagliato.

---

### Test

* `db/pgtap/config/test-sorgenti-livelli-v1.sql` — ogni tabella di righe dichiarata ha l'`id` e la colonna della
  testata obbligatoria; un tipo di prova passa da non gestito a gestito dichiarando le righe, e resta gestito da spento;
  una dichiarazione spostata su un'altra colonna, o sulle righe di un altro tipo, è rifiutata.
* `db/pgtap/vendite/test-righe-gemelle-secondo-giro-v1.sql` — la risalita dalla riga e il lock dei componenti di
  contratto, offerta e reso.
* `db/pgtap/vendite/test-righe-e-componenti-le-altre-famiglie-v1.sql` — gli stessi casi per preventivo, ordine e DDT.
* `db/pgtap/dbops/test-security-definer-search-path-v1.sql` — il `search_path` fissato delle funzioni `SECURITY DEFINER`.

---

### Note di migrazione

* 2026-10-05 — nasce con il livello riga del lock delle righe, per contratto, offerta e reso.
* 2026-10-08 — impara preventivo, ordine e DDT, per il lock dei loro componenti.
* 2026-10-19 — i rami passano ai codici di `config.sorgenti` rinominati (`OFFERTA_COMMERCIALE`, `ORDINE_VENDITA`,
  `DDT_VENDITA`, `RESO_VENDITA`); i nomi brevi non sono più accettati.
* 2026-12-23 — i tipi gestiti vengono dal catalogo: l'elenco dei sei rami scritto nel corpo non c'è più. La colonna
  dichiarata si legge solo se è la chiave esterna verso la tabella del documento dello stesso tipo.

---

{% include-markdown "signature-core.md" %}
