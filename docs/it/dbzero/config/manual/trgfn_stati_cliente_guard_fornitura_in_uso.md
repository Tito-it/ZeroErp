## 📘 Documentazione Concettuale – Funzione `config.trgfn_stati_cliente_guard_fornitura_in_uso`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> * [config.stati_cliente](/dbzero/config/tabelle/stati_cliente) — la tabella che protegge
> * [anagrafiche.fn_stati_cliente_fornitura](/dbzero/anagrafiche/funzioni/fn_stati_cliente_fornitura) — chi legge la colonna
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — i clienti che occupano lo stato

---

### 🎯 Scopo Principale

Guard `BEFORE UPDATE OF fornitura` (fase `a05`, solo quando il valore cambia) di `config.stati_cliente`. La
colonna `fornitura` dice se un cliente nello stato è o è stato una fornitura, e da lei dipendono la chiave del
cliente manuale e la catena delle istanze. Si corregge finché nessun cliente è nello stato; dopo, cambiarla
rifarebbe quelle regole anche per i clienti già lì, senza che nessuno le rigiudichi.

| Caso | Esito |
| --- | --- |
| lo stato non ha clienti | passa: uno stato appena creato col valore sbagliato si corregge |
| lo stato ha almeno un cliente, di qualunque azienda, acceso o no | `E_STATO_CLIENTE_FORNITURA_IN_USO`, col codice interno dello stato |
| la colonna riscritta uguale (il salvataggio del pannello) | il trigger non scatta |

Per cambiarla con clienti nello stato si spostano prima i clienti, oppure si crea uno stato nuovo col valore
giusto.

### Perché `SECURITY DEFINER`

La tabella la scrive il pannello di configurazione, e chi scrive vede solo i clienti della sua azienda: un guard
che li contasse da invocante direbbe «nessun cliente» per uno stato pieno di clienti di un'altra azienda. La
funzione gira come proprietario, col `search_path` fissato, e non è eseguibile da `PUBLIC`. La frase non dice
quanti clienti ci sono: il numero parlerebbe delle altre aziende.

### ⚠️ Due scritture insieme

Il controllo della FK di un cliente che entra nello stato tiene sulla riga dello stato un `FOR KEY SHARE`, che non
ferma l'`UPDATE` di una colonna qualsiasi. Il guard prende allora un `FOR UPDATE` sulla riga dello stato prima di
contare: aspetta chi sta scrivendo un cliente nello stato, e ferma chi ci prova dopo fino alla fine della
transazione.

### Test

* `db/pgtap/anagrafiche/test-stati-cliente-fornitura-dalla-colonna-v1.sql` — lo stato senza clienti si cambia;
  su uno stato con un cliente dell'azienda A l'operatore di B è rifiutato; la riscrittura uguale passa; la
  funzione è `SECURITY DEFINER`.
* `db/pgtap/dbops/test-immutabilita-parla-per-prima-v1.sql` — il montaggio è in `a05`, col nome intero della
  tabella.

{% include-markdown "signature-core.md" %}
