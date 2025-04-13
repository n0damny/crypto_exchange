import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["btcAmount", "usdtAmount", "submitButton"]
    static values = {
        exchangeRate: Number,
        exchangeFee: { type: Number, default: 0.03 },
        networkFee: { type: Number, default: 0.000006 }
    }

    connect() {
        console.log("Exchange controller connected")
        this.calculate()
    }

    reconnect() {
        console.log("Reconnecting exchange controller")
        this.calculate()
    }

    calculate() {
        const usdtValue = parseFloat(this.usdtAmountTarget.value) || 0
        const maxUsdt = 30
        const btcAmount = this.calculateBtcAmount(usdtValue)

        this.validateUsdt(usdtValue, maxUsdt)
        this.updateBtcField(btcAmount)
        this.validateForm()
    }

    calculateBtcAmount(usdt) {
        const exchangeRate = document.getElementById('transaction_exchange_rate').value
        const amountAfterFee = usdt * (1 - this.exchangeFeeValue)
        return (amountAfterFee * exchangeRate - this.networkFeeValue).toFixed(8)
    }

    validateUsdt(usdtValue, maxUsdt) {
        const errorElement = document.getElementById('usdt-error')
        if (usdtValue > maxUsdt) {
            errorElement.textContent = `Maximum amount is ${maxUsdt} USDT`
            errorElement.classList.remove('hidden')
        } else {
            errorElement.classList.add('hidden')
        }
    }

    updateBtcField(btcAmount) {
        console.log(btcAmount)
        this.btcAmountTarget.value = btcAmount > 0 ? btcAmount : '0'
    }

    validate() {
        this.validateForm()
    }

    validateForm() {
        // const termsChecked = document.querySelector('input[name="transaction[terms_accepted]"]').checked
        const termsChecked = document.getElementById('transaction_terms_accepted').checked
        const usdtValid = parseFloat(this.usdtAmountTarget.value) > 0 &&
            parseFloat(this.usdtAmountTarget.value) <= 30
        const submitButton = this.submitButtonTarget

        console.log(termsChecked)

        submitButton.disabled = !(termsChecked && usdtValid)
    }
}