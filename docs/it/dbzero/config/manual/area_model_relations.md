## 📘 Documentazione Concettuale – Tabella `config.area_model_relations`

> **Ultimo aggiornamento**: 11 dicembre 2026
>
> 👀 **Vedi anche**
>
> Architettura di riferimento:
>
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — §4.3, il catalogo degli oggetti e le sue relazioni
>
> Tabelle correlate:
>
> * [config.area_model_overrides](/dbzero/config/tabelle/area_model_overrides) — il catalogo: ogni padre e ogni figlio è una sua riga
> * [config.aree_funzionali](/dbzero/config/tabelle/aree_funzionali) — l'area comune ai due oggetti
>
> Funzioni:
>
> * [config.trgfn_area_model_relations_guard_un_livello](/dbzero/config/funzioni/trgfn_area_model_relations_guard_un_livello) — i due livelli soli

---

### 🎯 Scopo Principale

Dice quali oggetti del catalogo dei permessi sono **pezzi di altri**: gli indirizzi di un cliente, i
contatti di un soggetto. Serve a chi assegna i permessi, che nella matrice trova il figlio accanto ai
suoi padri.

⭐ **Una relazione non cambia nessun permesso.** Il figlio segue il proprio override e il tetto della
sua area, come ogni altro oggetto. Un padre `BLOCCATO` non blocca il figlio, e un figlio `BLOCCATO` lo è
da qualunque scheda lo si apra.

---

### Le regole che la tabella regge

| Regola | Chi la tiene |
| --- | --- |
| Padre e figlio sono a catalogo e non riservati | le due FK verso il catalogo |
| Padre e figlio sono della **stessa area** | le stesse FK: `area_id` è una colonna sola, comune ai due |
| Un oggetto non è padre di se stesso | una CHECK |
| La stessa coppia sta una volta sola | la UNIQUE |
| I livelli sono **due**: chi è figlio non è padre | il guard, `E_OGGETTO_PADRE_E_FIGLIO` |

Un figlio può avere più padri, e un padre più figli.

---

### Che cosa c'è

I tre sotto-oggetti di Anagrafiche, `indirizzo`, `contatto` e `conto_bancario`, ognuno sotto `soggetto`,
`cliente`, `fornitore` e `vettore`. Il padre è l'oggetto a cui il figlio **appartiene** (il soggetto o un
suo ruolo), non ogni scheda da cui lo si apre. Il PSP è un ruolo, ma sta nell'area Pagamenti e quindi non è
fra i padri. Un ruolo nuovo che entra a catalogo in Anagrafiche porta con sé le sue tre righe.

---

### Finché ha relazioni

Un oggetto con relazioni **non esce dal catalogo, non diventa riservato e non cambia area**: si
ferma sulla FK. Prima si tolgono le relazioni, poi si ripensa il raggruppamento.

---

### Dove si cambia

Solo dal seed, `db/changelog/migrations_v2/80_data/sql/config/area_model_relations.csv`: per
l'applicazione la tabella è in sola lettura. La chiave è quella naturale, padre e
figlio; l'`id` è tecnico e nel seed non compare. Il mirror non cancella: una relazione tolta dal CSV esce
con un `DELETE` a parte. Vale anche per un oggetto che passa da figlio a padre: la riga vecchia va tolta
prima, altrimenti il guard ferma il caricamento.

Test: `db/pgtap/config/test-area-model-relations-v1.sql`; la sola lettura in
`db/pgtap/config/test-porta-override-permessi-v1.sql`.
