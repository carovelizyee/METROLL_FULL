import { LightningElement, api } from 'lwc';

export default class ObjectEditModal extends LightningElement {

    _sObject
    @api set sObject(value) {
        this._sObject = value;
    }

    get sObject() {
        return this._sObject;
    }

    closeModal(event) {
        this.dispatchEvent(
            new CustomEvent("close", {
                detail: {
                    value: false
                },
                bubbles: true,
                composed: true
            })
        );
    }

    handleFormSuccess(event) {
        this.dispatchEvent(
            new CustomEvent("success", {
                detail: {
                    value: true
                },
                bubbles: true,
                composed: true
            })
        );
    }

}