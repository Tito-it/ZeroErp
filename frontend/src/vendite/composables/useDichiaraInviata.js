// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: «DICHIARA INVIATA» per la barra del `FatturaDrawer`: l'operatore dice
//        che la fattura e' uscita dall'azienda per una strada che il programma
//        non vede (brief-area-clienti-fatture-e-saldi §8 punto 11). Da li' il
//        numero non si libera piu', il PDF esce e il cliente la legge.
//
// ⛔ QUI NON SI DECIDE CHE COSA SI PUO' DICHIARARE: il dettaglio porta
//    `dichiara_inviata.motivi`, dalla stessa funzione con cui il verbo rifiuta
//    (`script.fn_check_fattura_dichiarabile_inviata`). Lo stato spegne il
//    pulsante col motivo; il permesso lo nasconde (`action`, lo applica la
//    barra).
// ⛔ NON SI TORNA INDIETRO: per questo chiede conferma, in rosso.
// ------------------------------------------------------------
import { computed } from 'vue'
import { useI18n } from 'vue-i18n'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useChiaveGesto } from '../../core/composables/useChiaveGesto'
import { useConfirmAction } from '../../core/composables/useConfirmAction'
import { MANAGE_ICONS } from '../../core/constants'
import { labelOrCode } from '../../core/utils/i18nLabel'
import { dichiaraFatturaInviata } from '../api/fatture'
import { AZIONE_DICHIARA_INVIATE } from '../constants'

// `dettaglio`: ref del dettaglio fattura. `getId`: l'id a video, come funzione.
// `onCambiata`: la fattura e' un'altra cosa, chi la mostra rilegge.
export function useDichiaraInviata({ dettaglio, getId, onCambiata }) {
  const { t, te } = useI18n()
  const { confirmAction } = useConfirmAction()
  const { execute, loading } = useApiHandler()
  const gesto = useChiaveGesto()

  // Il motivo che la ferma: e' quello che il verbo solleverebbe.
  const blocco = computed(() => {
    const m = dettaglio.value?.dichiara_inviata?.motivi?.[0]
    return m ? labelOrCode(t, te, m.reason_key, m.reason ?? m.codice, m.valori ?? []) : null
  })

  const azioni = computed(() => {
    if (!dettaglio.value?.dichiara_inviata) return []
    return [{
      key: 'dichiara_inviata',
      kind: 'state',
      action: AZIONE_DICHIARA_INVIATE,
      hideWhenReadonly: true,
      label: t('vendite.fatture.dichiara_inviata.azione'),
      icon: MANAGE_ICONS.SEND,
      severity: 'warn',
      disabled: Boolean(blocco.value) || loading.value,
      tooltip: blocco.value ?? undefined,
      command: chiediConferma,
    }]
  })

  function chiediConferma() {
    gesto.azzera()
    confirmAction({
      header: t('vendite.fatture.dichiara_inviata.azione'),
      message: t('vendite.fatture.dichiara_inviata.conferma'),
      acceptLabel: t('vendite.fatture.dichiara_inviata.azione'),
      acceptIcon: MANAGE_ICONS.SEND,
      danger: true,
      onAccept: dichiara,
    })
  }

  // Scopo: dichiara. ⚠️ Si rilegge anche a un rifiuto: la situazione puo'
  //        averla cambiata un altro, o questa stessa chiamata se si e' persa
  //        solo la risposta.
  async function dichiara() {
    const id = getId()
    await execute(
      () => gesto.invia({ id }, (config) => dichiaraFatturaInviata(id, config)),
      { successMessage: t('vendite.fatture.dichiara_inviata.fatto') },
    )
    onCambiata(id)
  }

  return { azioni, loading }
}
