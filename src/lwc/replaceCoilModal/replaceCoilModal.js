import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import insertCoilUsage from "@salesforce/apex/ProductionScheduleController.insertCoilUsage";
import deleteCoilUsage from "@salesforce/apex/ProductionScheduleController.deleteCoilUsage";
import checkCoilAvailabilityToReplace from "@salesforce/apex/ProductionScheduleController.checkCoilAvailabilityToReplace";
import checkCoilAvailabilityToAdd from "@salesforce/apex/ProductionScheduleController.checkCoilAvailabilityToAdd";


export default class ReplaceCoilModal extends LightningElement {

    _coil;
    _coilValidationData;
    _action;
    _validationData;
    newCoilName;
    @track errorMessage;
    @track displayError = false;
    @api loading = false;

    @api set coil(value) {
        this._coil = value;
        console.log('this.coil: ' + JSON.stringify(this.coil));
    }

    get coil() {
        return this._coil;
    }

    @api set action(value) {
        this._action = value;
    }

    get action() {
        return this._action;
    }

    _validationData;
    @api set validationData(value) {
        this._validationData = value;
    }

    get validationData() {
        return this._validationData;
    }

    @track isReplaceCoil = false;
    
    connectedCallback() {
        if (this.action == 'replace') {
            this.isReplaceCoil = true;
        }
    }
    handleNewCoilChange(event) {
        this.newCoilName = event.target.value;
    }

    closeModal(event) {
        this.dispatchEvent(
            new CustomEvent("closemodal", {
                detail: {},
                bubbles: true,
                composed: true
            })
        );
    }

    async handleDoneButton(event) {
        this.errorMessage = '';
        this.displayError = false;
        let valid = false;
        this.loading = true;
        
        if(this.isReplaceCoil){
            console.log('this.coil: ' + JSON.stringify(this.coil));
            console.log('this.coil.woId: ' + this.coil.woId);

            await checkCoilAvailabilityToReplace({newCoilName: this.newCoilName, woId: this.coil.woId, coilName: this.coil.name})
            .then(result => {
                if(result == 'success'){
                    valid = true;
                    console.log('Coil is available to replace');
                } else {
                    this.errorMessage = result;
                    this.displayError = true;
                    this.loading = false;
                }
            })
            .catch(error => {
                console.log('Error: ' + JSON.stringify(error));
                this.errorMessage = JSON.stringify(error);
                this.displayError = true;
                this.loading = false;
            });

            if(valid){

                await deleteCoilUsage({coilName: this.coil.name, woId: this.coil.woId})
                .then(result => {
                    console.log(result);
                })
                .catch(error => {
                    console.log('Error deleting Coil Usage: ' + error);
                    this.loading = false;
                });

                await insertCoilUsage({newCoilName: this.newCoilName, woId: this.coil.woId})
                .then(result => {
                    console.log(result);
                })
                .catch(error => {
                    console.log('Error inserting Coil Usage: ' + error);
                    this.loading = false;
                });

                this.loading = false;
                this.dispatchEvent(
                    new CustomEvent("done", {
                        detail: {
                            coilId: this.coil.id
                        },
                        bubbles: true,
                        composed: true
                    })
                );
            }


        } else {

            await checkCoilAvailabilityToAdd({newCoilName: this.newCoilName, woId: this.validationData.woId})
            .then(result => {
                console.log('result: ' + result);
                if(result == 'success'){
                    valid = true;
                    console.log('Coil is available to add');
                } else {
                    this.errorMessage = result;
                    this.displayError = true;
                    this.loading = false;
                }
            })
            .catch(error => {
                console.log('Error: ' + JSON.stringify(error));
                this.errorMessage = JSON.stringify(error);
                this.displayError = true;
                this.loading = false;
            });
        
            if(valid){

                await insertCoilUsage({newCoilName: this.newCoilName, woId: this.validationData.woId})
                .then(result => {
                    console.log(result);
                })
                .catch(error => {
                    console.log('Error inserting Coil Usage: ' + error);
                    this.loading = false;
                });

                this.loading = false;
                this.dispatchEvent(
                    new CustomEvent("done", {
                        detail: {
                            woId: this.validationData.woId
                        },
                        bubbles: true,
                        composed: true
                    })
                );
            }
        }
    }
}