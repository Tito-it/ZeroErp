## 📘 Documentazione Concettuale – Vista `vendite.vw_documento_lineage_sintesi_colonne`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [ui.lista_colonna](/dbzero/ui/tabelle/lista_colonna) — le colonne delle liste, e da dove legge ognuna
>
> Approfondimento viste:
>
> * [dbops.vw_liste_colonne_campo_orfano](/dbzero/dbops/views/vw_liste_colonne_campo_orfano) — il presidio che la legge
>
> Approfondimento funzioni:
>
> * [vendite.fn_documento_lineage_sintesi](/dbzero/vendite/funzioni/fn_documento_lineage_sintesi) — la funzione di cui elenca le colonne

---

### 🎯 Scopo Principale

L'elenco delle colonne che restituisce `vendite.fn_documento_lineage_sintesi`, una riga per colonna con la sua posizione.

Si legge dal catalogo di sistema, quindi segue da sola la forma della funzione: non c'è un elenco da tenere allineato.

---

### A che cosa serve: nessuna colonna di lista resta orfana

Una colonna di lista dichiara da dove legge. Se dichiara la lineage, e la lista dichiara di leggerla, il valore viene dalla sintesi per i
documenti della pagina, dell'esportazione o del drawer. È il caso della colonna «Transito».

Che il nome dichiarato esista davvero fra le colonne della sintesi lo verificano un presidio del database e i test delle liste, leggendo
questa vista. ⚠️ Non lo verifica il controllo che scatta quando si scrive una colonna di lista: un nome sbagliato si scopre al presidio, non
al salvataggio.

---

### Test

* `db/pgtap/ui/test-lista-colonna-campo-sorgente-in-vista-v1.sql` e i test `db/pgtap/ui/test-lista-*-seed.sql` — le colonne dichiarate
  esistono nella sintesi.

---

{% include-markdown "signature-core.md" %}
