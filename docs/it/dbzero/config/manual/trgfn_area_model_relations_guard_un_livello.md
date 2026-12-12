## 📘 Documentazione Concettuale – Funzione `config.trgfn_area_model_relations_guard_un_livello`

> **Ultimo aggiornamento**: 11 dicembre 2026
>
> 👀 **Vedi anche**
>
> * [config.area_model_relations](/dbzero/config/tabelle/area_model_relations) — la tabella che protegge
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — §4.3, il catalogo degli oggetti e le sue relazioni

---

### 🎯 Scopo Principale

Guard `BEFORE INSERT OR UPDATE` (fase `a10`) di `config.area_model_relations`. Le relazioni fra oggetti
hanno due livelli soli: la matrice dei permessi mostra un figlio accanto ai suoi padri, non un albero. Un
oggetto che è figlio in una riga non può essere padre in un'altra, e viceversa.

| Caso | Esito |
| --- | --- |
| il padre della riga è già figlio altrove | `E_OGGETTO_PADRE_E_FIGLIO`, col nome del padre |
| il figlio della riga è già padre altrove | `E_OGGETTO_PADRE_E_FIGLIO`, col nome del figlio |
| una riga modificata che gira la propria relazione | passa: la riga non si confronta con se stessa |
| un oggetto padre di se stesso | non è del guard: lo ferma la CHECK |

### ⚠️ Il limite

Due sessioni che scrivono insieme non si vedono. La tabella la scrive solo il seed, sotto il lucchetto
delle migrazioni, quindi il caso non si presenta. Se un giorno la scrivesse un verbo
dell'applicazione, servirebbe un lucchetto.

Test: `db/pgtap/config/test-area-model-relations-v1.sql`.
