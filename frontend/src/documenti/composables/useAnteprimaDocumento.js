// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: «Vedi com'e' la stampa» di un documento: l'anteprima temporanea del
//        motore documentale (nessun record, nessun file) mostrata a video in
//        `AnteprimaFileDialog`. Estratto alla terza copia (regola del 2, ok Tid
//        2026-12-21): `EntityPdfButton`, `FatturaDrawer`, `LottoDrawer`.
//
// Uso:
//   const { fileDaVedere, vediAnteprima } = useAnteprimaDocumento()
//   vediAnteprima(SORGENTE_CODES.FATTURA, row.fattura_id)
//   <AnteprimaFileDialog v-model:file="fileDaVedere" />
//
// ⚠️ Sorgente e id si fissano al clic, e `setSorgente` si chiama subito prima
//    della lettura: lo store e' condiviso, e nel frattempo un altro pezzo della
//    pagina puo' averci scritto la sua sorgente.
// ⛔ Non e' il file CONSERVATO di una stampa: quello lo leggono la lista delle
//    stampe e il suo dettaglio, e registra `SCARICATO`.
// ------------------------------------------------------------
import { ref } from 'vue'
import { useI18n } from 'vue-i18n'
import { useDocumentiPerSorgenteStore } from '../stores/documentiPerSorgente'

export function useAnteprimaDocumento() {
  const { t } = useI18n()
  const store = useDocumentiPerSorgenteStore()

  // `null` = dialog chiuso.
  const fileDaVedere = ref(null)

  // Scopo: apre l'anteprima del documento. `nome` e' il titolo finche' il
  //        backend non risponde col nome del file. Senza id non fa niente.
  function vediAnteprima(sorgenteCode, sorgenteId, { nome } = {}) {
    if (sorgenteId == null) return
    fileDaVedere.value = {
      nome: nome || t('core.anteprima_file.titolo'),
      carica: () => {
        store.setSorgente(sorgenteCode, sorgenteId)
        return store.anteprima({})
      },
    }
  }

  return { fileDaVedere, vediAnteprima }
}
