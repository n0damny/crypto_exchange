import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["usdtAmount", "btcAmount", "usdtError", "btcError"]

    static values = {
        rate: Number
    }

    connect() {
        this.updateBtcAmount()
    }

    calculate() {
        this.updateBtcAmount()
    }

    updateBtcAmount() {
        const usdtValue = parseFloat(this.usdtAmountTarget.value) || 0

        if (usdtValue > 30) {
            this.usdtErrorTarget.classList.remove('hidden')
            this.btcAmountTarget.value = ''
        } else {
            this.usdtErrorTarget.classList.add('hidden')
            const btcAmount = this.calculateBtcAmount(usdtValue)
            this.btcAmountTarget.value = btcAmount.toFixed(8)

            // Validate BTC amount
            const maxBtc = this.calculateBtcAmount(30)
            if (btcAmount > maxBtc) {
                this.btcErrorTarget.textContent = `Maximum amount is ${maxBtc.toFixed(8)} sBTC`
                this.btcErrorTarget.classList.remove('hidden')
            } else {
                this.btcErrorTarget.classList.add('hidden')
            }
        }
    }

    calculateBtcAmount(usdt) {
        const exchangeFee = usdt * 0.03
        const amountAfterFee = usdt - exchangeFee
        const btcAmount = (amountAfterFee * this.rateValue) - 0.000006
        return btcAmount > 0 ? btcAmount : 0
    }
}