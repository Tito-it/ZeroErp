## 📘 Documentazione Concettuale – Funzione `script.fn_tabelle_che_trattengono`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_check_credenziale_eliminabile](/dbzero/script/funzioni/fn_check_credenziale_eliminabile) — la usa per il motivo «ha una storia»
> * [script.fn_check_versione_listino_eliminabile](/dbzero/script/funzioni/fn_check_versione_listino_eliminabile) — la usa per il motivo «citata da un documento»

---

### 🎯 Scopo Principale

Date una tabella e alcune sue righe, dice quali tabelle le trattengono con un legame che ne rifiuta la cancellazione.

Risponde coi nomi delle tabelle, nella forma schema e nome, in ordine, una volta ciascuna; un elenco vuoto vuol dire che
nessuna le trattiene. È il building block comune di chi deve dire «non si elimina perché è già usato»: la credenziale e
la versione di listino.

---

### ⭐ L'elenco non è scritto: lo dicono i legami del database

Le tabelle si leggono dalle chiavi esterne del catalogo di PostgreSQL. Una tabella nuova che punta alla stessa entra nel
controllo da sola.

* Contano solo le chiavi esterne a una colonna verso la chiave primaria, con cancellazione rifiutata (`RESTRICT` o
  `NO ACTION`). Quelle in `CASCADE` o `SET NULL` non trattengono.
* Chi chiama può indicare tabelle da escludere: quelle che cancella prima lui, o che giudica con un altro motivo.
* Una riga che punta alle righe date anche con un'altra colonna in `CASCADE` se ne va con loro: non trattiene.
* Una tabella con due colonne che trattengono si nomina una volta.
* Una tabella o un elenco di righe mancanti danno un elenco vuoto.

---

### ⚠️ Risponde allo stesso modo a chiunque la chieda

Gira coi privilegi del proprietario: cerca anche dove chi chiama non vedrebbe le righe per la RLS, perché il motivo è
uno stato del dato, non una visibilità. In cambio restituisce solo nomi di tabelle, mai righe, e la può eseguire solo
l'applicazione.

---

### ⛔ Un nipote non si vede

La ricerca guarda un livello solo. Se una tabella segue le righe in `CASCADE` e a lei punta un'altra tabella con un
legame che rifiuta, la cancellazione fallirà, ma la funzione non lo dice.

---

### Note di migrazione

* 2026-10-28 — nasce dalla ricerca che stava scritta dentro la check della credenziale, per servire anche la versione
  di listino.

---

{% include-markdown "signature-core.md" %}
