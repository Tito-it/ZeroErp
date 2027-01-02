## 📘 Documentazione Concettuale – Vista `vendite.vw_recuperi_numeri`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.recuperi_numeri](/dbzero/vendite/tabelle/recuperi_numeri) — l'atto di recupero, una riga della vista
> * [vendite.recuperi_numeri_fatture](/dbzero/vendite/tabelle/recuperi_numeri_fatture) — le fatture liberate, che la vista conta
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — il registro su cui il recupero è stato chiesto
>
> Approfondimento funzioni:
>
> * [vendite.fn_recupera_numeri_fatture](/dbzero/vendite/funzioni/fn_recupera_numeri_fatture) — il verbo che scrive la traccia
> * [script.fn_credenziali](/dbzero/script/funzioni/fn_credenziali) — da dove viene il nome di chi ha fatto il recupero
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — «Recuperare i numeri di fatture non inviate»
> * [Configurazione liste](/guide/configurazione-liste) — come una vista diventa una lista

---

### 🎯 Scopo Principale

Elenca i **recuperi di numeri fatti**: una riga per atto. È la sorgente della lista configurabile
`vendite.recuperi_numeri`.

La traccia dei recuperi non scade, a differenza del giornale del lotto. Senza questo elenco un recupero di due anni
prima si ritroverebbe solo interrogando il database.

---

### Che cosa dice una riga

| Colonna | Che cos'è |
| --- | --- |
| `recupero_id`, `data_recupero` | l'atto, e quando è stato fatto |
| `emittente_soggetto_ruolo_id`, `emittente_ragione_sociale` | l'azienda del registro |
| `registro_id`, `registro_codice`, `registro_descrizione` | il registro di numerazione |
| `contatore_anno`, `serie` | il contatore chiesto. L'anno è 0 quando il registro numera senza azzerare; la serie è vuota quando il registro non ne ha |
| `numero_da`, `numero_a` | la coda liberata **su quel contatore** |
| `fatture_liberate`, `lotti_riaperti` | quante fatture hanno perso il numero e quanti lotti le contenevano, **su tutti i contatori** che il recupero ha toccato |
| `motivo` | il motivo scritto da chi ha confermato |
| `auth_user_id`, `utente` | chi ha confermato, col suo nome utente |
| `avvisi_accettati`, `plafond_movimenti_cancellati` | quanti avvisi erano mostrati alla conferma, e quanti movimenti di plafond sono stati cancellati |

---

### ⭐ La coda è di un contatore, i conti sono dell'insieme

Un recupero si chiede su un contatore, ma libera lotti interi, e un lotto numera su più registri e serie. Per questo
le fatture liberate possono essere più di quelle fra `numero_da` e `numero_a`: le altre stavano su altri contatori
dello stesso insieme. Il dettaglio, fattura per fattura, è in `vendite.recuperi_numeri_fatture`.

⚠️ Si contano solo le fatture che avevano un numero. In un lotto fermo a metà tornano in bozza anche quelle che non
l'avevano ancora preso: non hanno liberato niente, e non sono contate.

---

### Chi vede che cosa

La vista legge coi diritti di chi la interroga: valgono le due regole di visibilità della traccia. Un operatore vede
i recuperi delle aziende del suo perimetro, e nessun altro.

Il nome di chi ha fatto il recupero viene dalle credenziali. Se la credenziale non si legge, l'atto resta
nell'elenco e `utente` è vuoto.

---

### Che cosa non fa

* Non espone le tre fotografie dell'atto (contatori prima e dopo, avvisi, movimenti di plafond): di avvisi e
  movimenti dà il numero. Chi le vuole per intero legge `vendite.recuperi_numeri`.
* Si legge soltanto. La traccia la scrive il verbo del recupero, e nessuno la modifica.

---

{% include-markdown "signature-core.md" %}
