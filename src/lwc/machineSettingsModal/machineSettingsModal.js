import { LightningElement,api } from 'lwc';

export default class MachineSettingsModal extends LightningElement {
    
    _orderDetails;
    @api set orderDetails(value) { 
        this._orderDetails = value;
    }
    get orderDetails() {
        return this._orderDetails;
    }

    columns =  [
        { label: 'Name', fieldName: 'name' },
        { label: 'Description', fieldName: 'description' },
        { label: 'Special Note ', fieldName: 'specialNote' },
        { label: 'Total Length', fieldName: 'totalLength'}
    ];

    closeModal(event) {
        this.dispatchEvent(
            new CustomEvent("closevalidationmodal", {
                detail: {},
                bubbles: true,
                composed: true
            })
        );
    }

    handleDone(event) {
        this.dispatchEvent(
            new CustomEvent("validate", {
                detail: {},
                bubbles: true,
                composed: true
            })
        );
    }
}