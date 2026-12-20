## 📘 Documentazione Concettuale – Funzione `script.fn_get_soggetto_dati_by_ruolo`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — il punto d'ingresso: il soggetto in un ruolo
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — i dati anagrafici
> * [anagrafiche.dati_societari](/dbzero/anagrafiche/tabelle/dati_societari) — i dati societari, quando ci sono
> * [anagrafiche.contatti](/dbzero/anagrafiche/tabelle/contatti) — da dove si legge il contatto predefinito
>
> Approfondimento viste:
>
> * [anagrafiche.vw_soggetti_ruoli_dettaglio](/dbzero/anagrafiche/views/vw_soggetti_ruoli_dettaglio) — il dettaglio del ruolo per le liste, con la stessa lettura del predefinito
>
> Approfondimento funzioni:
>
> * [script.fn_get_user_profile](/dbzero/script/funzioni/fn_get_user_profile) — il chiamante: i blocchi soggetto ed emittente del profilo
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — soggetto, natura, dati societari
> * [Gestione dei contatti](/guide/gestione-dei-contatti) — il contatto predefinito per contesto

---

### 🎯 Scopo Principale

Dato un soggetto in un ruolo, restituisce in una riga i suoi dati anagrafici, il ruolo, la natura, il titolo di cortesia e, se ci sono, i dati societari, con gli id delle righe collegate.

Serve a chi deve mostrare la fotografia di un soggetto partendo dal ruolo con cui lo conosce: oggi
`script.fn_get_user_profile`, per il soggetto dell'utente e per quello dell'azienda di lavoro.

---

### Una riga, o nessuna

Un ruolo che non esiste non è un errore: la funzione restituisce zero righe. Il ruolo, il soggetto e il
tipo di ruolo devono esserci; natura, titolo di cortesia e dati societari sono facoltativi, e quando
mancano le loro colonne sono vuote. `has_dati_societari` dice se il soggetto ha la riga dei dati
societari, così chi legge non deve dedurlo dalle colonne vuote.

Accanto a ogni descrizione risolta (tipo di ruolo, natura, titolo, forma giuridica, provincia del REA) la
riga porta anche l'id della riga di catalogo, per chi deve aprirla o modificarla.

---

### Il contatto predefinito si legge dai contatti

`default_contatto_id` non è una colonna del soggetto: è il contatto che in `anagrafiche.contatti` è
segnato come predefinito nel contesto del soggetto, cioè senza ruolo e senza istanza. Se il soggetto non
ha un predefinito in quel contesto, la colonna è vuota. I predefiniti dei contesti di ruolo o di istanza
non entrano qui.

La stessa lettura sta anche in due viste di `anagrafiche`, `vw_soggetti_ruoli_dettaglio` e
`vw_risorse_umane_dettaglio`: le tre copie oggi coincidono, ma ognuna è scritta a mano.

---

### ⚠️ Che cosa oggi non copre

* Un ruolo non indicato o non positivo viene rifiutato con un errore grezzo, senza un codice del catalogo
  degli errori e senza passare dal canale che li registra: il backend lo riceve come errore generico di
  parametro.
* Il commento in testa al corpo dice che la funzione segue le viste del dettaglio del ruolo e dei dati
  societari, ma il corpo legge le tabelle e non usa nessuna delle due.

---

### Codici errore

Nessun codice del catalogo: l'unico errore è il rifiuto grezzo del ruolo mancante descritto sopra.

---

### Test

* `test-fn-get-soggetto-dati-and-user-profile.sql` — la riga di una persona fisica e quella di un
  emittente con i dati societari, zero righe per un ruolo che non esiste, il rifiuto grezzo di un ruolo
  vuoto o zero (il test ne fissa il testo), e il suo uso nel profilo;
* `test-character-n-v1.sql` — la elenca fra le funzioni che espongono un campo a lunghezza fissa (il
  sesso).

---

{% include-markdown "signature-core.md" %}
