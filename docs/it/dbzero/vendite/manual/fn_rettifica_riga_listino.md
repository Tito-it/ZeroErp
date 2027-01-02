## 📘 Documentazione Concettuale – Funzione `vendite.fn_rettifica_riga_listino`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_righe](/dbzero/vendite/tabelle/listini_righe) — la riga che si corregge
>
> Approfondimento viste:
>
> * [vendite.vw_listini_righe_azioni](/dbzero/vendite/views/vw_listini_righe_azioni) — il pulsante, col motivo
>
> Approfondimento funzioni:
>
> * [script.fn_check_listino_riga_rettificabile](/dbzero/script/funzioni/fn_check_listino_riga_rettificabile) — la regola
> * [vendite.trgfn_listini_righe_guard_stato](/dbzero/vendite/funzioni/trgfn_listini_righe_guard_stato) — la porta
> * [vendite.fn_programma_chiusura_versione_listino](/dbzero/vendite/funzioni/fn_programma_chiusura_versione_listino) — l'altra porta, quella della fine della versione
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — la rettifica, l'eccezione alla bozza

---

### 🎯 Scopo Principale

È il verbo «Rettifica» di una riga di listino: corregge, col motivo, il prezzo di una riga del listino in uso, e ne lascia la traccia nella riga.

È l'**unica** scrittura di una riga fuori dalla bozza. In bozza la riga si modifica direttamente; per ogni altro cambiamento si clona la versione.

---

### Il percorso

1. **La riga, nel perimetro**, bloccata: un documento non può citarla fra il controllo e la scrittura. Non trovata o fuori perimetro:
   `E_VENDITE_LISTINO_RIGA_NOT_FOUND`.
2. **Ciò che vieta**, sul campo del prezzo: la versione è in bozza, è finita, non è quella in vigore oggi, o il prezzo è già stato usato da un
   documento, anche in bozza.
3. **Il motivo**: obbligatorio, al più 500 caratteri.
4. **Il prezzo e la traccia**: in `meta.rettifiche_controllate[]` si aggiunge una voce con la data, l'operatore, il prezzo di prima, quello nuovo e
   il motivo. I prezzi della traccia sono quelli salvati, con i decimali della colonna.

Il prezzo zero è un prezzo. Uno negativo lo rifiuta il vincolo della tabella.

Restituisce la riga, il prezzo di prima, quello nuovo e il motivo.

---

### ⭐ La porta: il motivo e la traccia non si saltano

Il guard delle righe rifiuta ogni scrittura in una versione non in bozza. Il verbo apre una porta per **questa** riga, con la variabile di
transazione `zeroerp.listino_riga_rettifica`, e la richiude anche in errore. Il guard la onora solo dal proprietario della tabella, e solo se
cambiano il prezzo e `meta`. Una scrittura diretta del prezzo, senza il verbo, resta rifiutata.

Per questo la funzione gira coi permessi del proprietario e controlla il perimetro da sé. Il permesso d'area lo chiede il backend.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — mancano la riga o il prezzo.
* `E_VENDITE_LISTINO_RIGA_NOT_FOUND` — la riga non c'è, o è fuori perimetro.
* `E_RIGA_LISTINO_RETTIFICA_IN_BOZZA`, `E_RIGA_LISTINO_VERSIONE_CHIUSA`, `E_RIGA_LISTINO_RETTIFICA_NON_IN_VIGORE` — la versione non è quella in
  uso.
* `E_RIGA_LISTINO_PROPAGATA` — un documento ha già usato il prezzo.
* `E_RIGA_LISTINO_RETTIFICA_MOTIVO_OBBLIGATORIO` — il motivo manca, o è troppo lungo.

---

### Test

* `db/pgtap/vendite/test-listino-rettifica-riga-v1.sql` — il verbo, la porta, il pulsante.
* `db/pgtap/vendite/test-riga-listino-propagata-dalla-commessa-v1.sql` — il prezzo già usato.

---

{% include-markdown "signature-core.md" %}
