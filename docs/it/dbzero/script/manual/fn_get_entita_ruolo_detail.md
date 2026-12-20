## 📘 Documentazione Concettuale – Funzione `script.fn_get_entita_ruolo_detail`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — il ruolo da cui si parte, e i suoi metadati quando il ruolo non ha una tabella sua
> * [config.tipi_ruoli](/dbzero/config/tabelle/tipi_ruoli) — `entita_tabella`: dove stanno i dati di ciascun ruolo
>
> Approfondimento funzioni:
>
> * [script.fn_get_search_detail](/dbzero/script/funzioni/fn_get_search_detail) — il chiamante: il dettaglio di un risultato della ricerca
> * [config.trgfn_tipi_ruoli_guard_entita_ref](/dbzero/config/funzioni/trgfn_tipi_ruoli_guard_entita_ref) — il guard che controlla `entita_tabella` quando la si scrive
> * [script.fn_colonne_audit](/dbzero/script/funzioni/fn_colonne_audit) — le colonne tecniche che non escono nel risultato
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — il catalogo dei ruoli e le specializzazioni

---

### 🎯 Scopo Principale

Dato un soggetto in un ruolo, restituisce i dati della specializzazione di quel ruolo (il cliente, il fornitore, l'emittente…), letti dalla tabella o vista che il catalogo dei ruoli indica per lui.

È il pezzo del dettaglio della ricerca universale che mostra «che cosa è» il soggetto in ciascun ruolo:
`script.fn_get_search_detail` la chiama per ogni ruolo del soggetto.

---

### Dove leggere lo dice il catalogo dei ruoli

La funzione non conosce i ruoli: legge da `config.tipi_ruoli` la colonna `entita_tabella` del tipo del
ruolo e interroga quella tabella o vista per le righe del ruolo. Un ruolo nuovo con una tabella sua si
aggiunge scrivendo il catalogo, senza toccare la funzione. Che la relazione esista e abbia la colonna del
ruolo lo controlla il guard del catalogo quando si scrive.

Il risultato porta il codice interno del ruolo e l'elenco delle righe trovate. Ogni riga ha tutte le
colonne della specializzazione, tranne l'id (che esce come `entita_id`), la colonna del ruolo, che è il
filtro, e le colonne tecniche di audit. Un ruolo senza righe dà un elenco vuoto.

Un ruolo che nel catalogo non ha una tabella restituisce una riga sola, coi metadati liberi del legame
soggetto ↔ ruolo.

---

### L'utility filtra solo dove c'è

L'utility, se indicata, restringe le righe a quella utility solo quando la specializzazione ha la colonna
dell'utility; altrimenti è ignorata senza errore.

---

### Vede quello che vede chi chiede

La funzione legge coi diritti di chi la chiama: sulle tabelle con un perimetro, la sicurezza di riga
lascia fuori le righe che chi chiede non vede, e l'elenco può tornare vuoto anche se le righe esistono.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — il ruolo non è indicato.
* `E_CODICE` — il ruolo indicato non esiste.

---

### Test

* `test-fn-get-entita-ruolo-detail.sql` — i due rifiuti, la forma del risultato per un cliente, un
  fornitore e un emittente, e il ripiego sui metadati per un ruolo senza tabella. Il filtro per utility è
  provato solo senza utility.
* `test-colonne-tecniche-e-audit-v1.sql` — le colonne escluse vengono dall'elenco unico delle colonne di
  audit.

---

{% include-markdown "signature-core.md" %}
