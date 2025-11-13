import { LightningElement, api } from 'lwc';

export default class QrScannerWrapper extends LightningElement {

    _coil;

    @api set coil(value) {
        this._coil = value;
    }

    get coil() {
        return this._coil;
    }

    closeModal(event) {
        this.dispatchEvent(
            new CustomEvent("closescanner", {
                detail: {},
                bubbles: true,
                composed: true
            })
        );
    }

    handleDoneButton(event) {
        this.dispatchEvent(
            new CustomEvent("done", {
                detail: {},
                bubbles: true,
                composed: true
            })
        );
    }
}